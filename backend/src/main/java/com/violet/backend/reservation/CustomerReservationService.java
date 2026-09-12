package com.violet.backend.reservation;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.JsonNodeFactory;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.customer.domain.Customer;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.dto.PaymentDtos;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.payment.service.PaymentService;
import com.violet.backend.publicapi.PublicDtos;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.ProductQuestion;
import com.violet.backend.reservation.domain.ProductTopic;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.domain.ReservationChangeRequest;
import com.violet.backend.reservation.repository.*;
import com.violet.backend.seller.domain.RecurringHoliday;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.beans.factory.annotation.Value;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.*;
import java.util.regex.Pattern;

@Service
public class CustomerReservationService {
    private static final Pattern MOBILE_PHONE = Pattern.compile("^01[0-9]-[0-9]{3,4}-[0-9]{4}$");
    private final SellerRepository sellers;
    private final CustomerRepository customers;
    private final ProductRepository products;
    private final ProductOptionRepository options;
    private final ProductQuestionRepository productQuestions;
    private final ProductTopicRepository topics;
    private final ReservationRepository reservations;
    private final ReservationChangeRequestRepository changes;
    private final HolidayRepository holidays;
    private final WeeklyScheduleRepository schedules;
    private final RecurringHolidayRepository recurringHolidays;
    private final ReservationLinkService links;
    private final ReservationAccessService access;
    private final PaymentRepository payments;
    private final PaymentService paymentService;
    private final AvailabilityService availability;
    @Value("${reservation.payment-hold-minutes:15}")
    private long paymentHoldMinutes = 15;

    public CustomerReservationService(SellerRepository sellers, CustomerRepository customers, ProductRepository products,
                                      ProductOptionRepository options, ProductQuestionRepository productQuestions,
                                      ProductTopicRepository topics, ReservationRepository reservations,
                                      ReservationChangeRequestRepository changes, HolidayRepository holidays,
                                      WeeklyScheduleRepository schedules, RecurringHolidayRepository recurringHolidays,
                                      ReservationLinkService links, ReservationAccessService access, PaymentRepository payments,
                                      PaymentService paymentService) {
        this.sellers = sellers;
        this.customers = customers;
        this.products = products;
        this.options = options;
        this.productQuestions = productQuestions;
        this.topics = topics;
        this.reservations = reservations;
        this.changes = changes;
        this.holidays = holidays;
        this.schedules = schedules;
        this.recurringHolidays = recurringHolidays;
        this.links = links;
        this.access = access;
        this.payments = payments;
        this.paymentService = paymentService;
        this.availability = new AvailabilityService(sellers, products, options, schedules, holidays,
                recurringHolidays, reservations);
    }

    @Transactional
    public PublicDtos.CreateReservationResponse create(String key, ReservationDtos.CreateRequest req) {
        Seller seller = resolve(key);
        seller = availability.lockSeller(seller.getSellerId());
        Product product = product(req.productId());
        verifyProductSeller(product, seller);
        if (!product.isActive()) throw new BadRequestException("현재 판매 중지된 상품입니다.");
        validate(product, req);
        validatePhone(req.notifyPhone(), "알림 받을 연락처");
        if ("전화".equals(req.contactMethod())) validatePhone(req.contactValue(), "답변 받을 연락처");
        if ("시간제".equals(product.getProductType())) validateSlot(seller, req, null);
        else availability.requireBookableDate(seller.getSellerId(), req.reservedDate());

        String notifyPhone = digits(req.notifyPhone());
        Customer customer = customers.findByPhoneNumber(notifyPhone).orElseGet(() -> customers.save(Customer.create(notifyPhone)));
        String order = orderCode();
        String token = links.token(order);
        Reservation reservation = Reservation.create(customer.getCustomerId(), seller.getSellerId(), product.getProductId(),
                req.productOptionId(), order, req.customerName(), req.contactMethod(), req.contactValue(), notifyPhone,
                req.reservedDate(), req.reservedTime(), req.durationMin(), req.questionCount(), sqlNull(req.questionContents()),
                req.topicCode(), req.topicOther(), req.currentSituation(), snapshotPreAnswers(product, sqlNull(req.preQuestionAnswers())), req.customerMemo());
        int amount = estimate(product, req);
        reservation.applySnapshot(product.getProductType(), product.getName(), optionDescription(req.productOptionId()),
                amount, LocalDateTime.now().plusMinutes(paymentHoldMinutes));
        reservation.setAccessTokenHash(access.hash(token));
        reservation = reservations.save(reservation);
        return new PublicDtos.CreateReservationResponse(reservation.getReservationId(), order, token, links.publicUrl(reservation),
                reservation.getStatus(), amount, reservation.getPaymentExpiresAt(), access.expiresAt(reservation));
    }

    @Transactional
    public PublicDtos.ReservationView update(String order, String token, ReservationDtos.UpdateRequest req) {
        Reservation current = byTokenForUpdate(order, token);
        if (!"결제대기".equals(current.getStatus())) throw new BadRequestException("결제 대기 상태에서만 예약을 수정할 수 있습니다.");
        Payment payment = paymentService.findPaymentForReservationForUpdate(current.getReservationId());
        if (payment != null && !"결제실패".equals(payment.getStatus())) throw new BadRequestException("이미 결제가 시작된 예약은 수정할 수 없습니다.");

        Seller seller = sellers.findById(current.getSellerId()).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."));
        seller = availability.lockSeller(seller.getSellerId());
        Product product = product(req.productId());
        verifyProductSeller(product, seller);
        if (!product.isActive()) throw new BadRequestException("현재 판매 중지된 상품입니다.");
        validate(product, req);
        validatePhone(req.notifyPhone(), "알림 받을 연락처");
        if ("전화".equals(req.contactMethod())) validatePhone(req.contactValue(), "답변 받을 연락처");
        if ("시간제".equals(product.getProductType())) validateSlot(seller, req, current.getReservationId());
        else availability.requireBookableDate(seller.getSellerId(), req.reservedDate());

        String notifyPhone = digits(req.notifyPhone());
        Customer customer = customers.findByPhoneNumber(notifyPhone).orElseGet(() -> customers.save(Customer.create(notifyPhone)));
        current.updateDetails(product.getProductId(), req.productOptionId(), req.customerName(), req.contactMethod(), req.contactValue(), notifyPhone,
                req.reservedDate(), req.reservedTime(), req.durationMin(), req.questionCount(), sqlNull(req.questionContents()),
                req.topicCode(), req.topicOther(), req.currentSituation(), snapshotPreAnswers(product, sqlNull(req.preQuestionAnswers())), req.customerMemo());
        current.applySnapshot(product.getProductType(), product.getName(), optionDescription(req.productOptionId()),
                estimate(product, req), LocalDateTime.now().plusMinutes(paymentHoldMinutes));
        current = reservations.save(current);
        return toView(current);
    }

    @Transactional
    public PublicDtos.ReservationView changeSchedule(String order, String token, ReservationDtos.ScheduleChangeRequest req) {
        Reservation reservation = byTokenForUpdate(order, token);
        if (!"승인대기".equals(reservation.getStatus())) {
            throw new BadRequestException("결제 완료 후 승인 대기 상태의 예약만 일정을 변경할 수 있습니다.");
        }

        Payment payment = paymentService.findPaymentForReservationForUpdate(reservation.getReservationId());
        if (payment == null || !"결제완료".equals(payment.getStatus())) {
            throw new BadRequestException("결제 완료 상태의 예약만 일정을 변경할 수 있습니다.");
        }

        Product product = product(reservation.getProductId());
        Seller seller = sellers.findById(reservation.getSellerId())
                .orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."));
        seller = availability.lockSeller(seller.getSellerId());
        if ("시간제".equals(product.getProductType())) {
            if (req.reservedTime() == null || reservation.getDurationMin() == null) {
                throw new BadRequestException("시간제 예약은 변경할 시간을 입력해야 합니다.");
            }
            validateSlotInternal(seller, req.reservedDate(), req.reservedTime(), reservation.getDurationMin(), reservation.getReservationId());
        } else if (req.reservedTime() != null) {
            throw new BadRequestException("질문제 예약은 변경할 시간을 입력할 수 없습니다.");
        } else {
            availability.requireBookableDate(seller.getSellerId(), req.reservedDate());
        }

        reservation.changeSchedule(req.reservedDate(), req.reservedTime());
        return toView(reservation);
    }

    @Transactional(readOnly = true)
    public PublicDtos.ReservationView view(String order, String token) { return toView(byToken(order, token)); }

    @Transactional
    public PublicDtos.ReservationView cancel(String order, String token, ReservationDtos.CancelRequest req) {
        Reservation r = byTokenForUpdate(order, token);
        if (!List.of("결제대기", "승인대기", "예약확정").contains(r.getStatus())) throw new BadRequestException("현재 상태에서는 취소할 수 없습니다.");
        String reason = req.reason() == null || req.reason().isBlank() ? "고객 취소" : req.reason();
        if (List.of("결제대기", "승인대기").contains(r.getStatus())) {
            Payment payment = paymentService.findPaymentForReservation(r.getReservationId());
            if (payment != null && "처리중".equals(payment.getStatus())) {
                throw new BadRequestException("결제 결과를 확인한 후 취소를 요청할 수 있습니다.");
            }
            if (payment != null && "결제완료".equals(payment.getStatus())) {
                PaymentDtos.RefundResponse refund = paymentService.refundFull(payment.getPaymentId(), "고객 취소: " + reason);
                if (!"완료".equals(refund.status())) {
                    throw new BadRequestException("자동 환불이 완료되지 않아 예약을 취소할 수 없습니다.");
                }
                r.cancel(reason);
            } else {
                r.cancel(reason);
            }
        } else {
            if (changes.existsByReservationIdAndRequestTypeAndStatus(r.getReservationId(), "취소", "요청")) {
                throw new BadRequestException("이미 처리 대기 중인 취소 요청이 있습니다.");
            }
            changes.save(ReservationChangeRequest.create(r.getReservationId(), "취소", null, null, reason));
        }
        return toView(r);
    }

    @Transactional
    public PublicDtos.ReservationView requestChange(String order, String token, ReservationDtos.ChangeRequest req) {
        Reservation r = byTokenForUpdate(order, token);
        if (!"예약확정".equals(r.getStatus())) throw new BadRequestException("예약확정 상태에서만 변경 요청할 수 있습니다.");
        if (!"시간변경".equals(req.type())) throw new BadRequestException("변경 요청 유형은 시간변경이어야 합니다.");
        if (req.requestedDate() == null || req.requestedTime() == null) throw new BadRequestException("변경할 날짜와 시간을 입력해야 합니다.");
        if (changes.existsByReservationIdAndRequestTypeAndStatus(r.getReservationId(), "시간변경", "요청")) {
            throw new BadRequestException("이미 처리 대기 중인 시간 변경 요청이 있습니다.");
        }
        changes.save(ReservationChangeRequest.create(r.getReservationId(), "시간변경", req.requestedDate(), req.requestedTime(), req.reason()));
        return toView(r);
    }

    public Reservation byToken(String order, String token) {
        return access.require(order, token);
    }

    private Reservation byTokenForUpdate(String order, String token) {
        Long reservationId = access.requireId(order, token);
        return reservations.findByIdForUpdate(reservationId)
                .orElseThrow(() -> new NotFoundException("예약을 찾을 수 없습니다."));
    }

    public PublicDtos.ReservationView toView(Reservation r) {
        Product p = r.getProductId() == null ? null : products.findById(r.getProductId()).orElse(null);
        List<PublicDtos.ChangeRequest> requests = changes.findByReservationIdOrderByRequestedAtDesc(r.getReservationId()).stream()
                .map(x -> new PublicDtos.ChangeRequest(x.getId(), x.getRequestType(), x.getStatus(), x.getRequestedDate(), x.getRequestedTime(), x.getReason(), x.getResponseReason(), x.getRequestedAt())).toList();
        return new PublicDtos.ReservationView(r.getReservationId(), r.getOrderCode(), r.getStatus(), label(r.getStatus()), r.getCustomerName(),
                r.getProductTypeSnapshot() != null ? r.getProductTypeSnapshot() : p == null ? null : p.getProductType(),
                r.getProductNameSnapshot() != null ? r.getProductNameSnapshot() : p == null ? null : p.getName(),
                r.getReservedDate(), r.getReservedTime(), r.getDurationMin(),
                r.getQuestionCount(), r.getQuestionContents(), preAnswersForView(r, p), r.getTopicCode(), r.getTopicOther(), r.getCurrentSituation(),
                r.getCustomerMemo(), r.getContactMethod(), r.getContactValue(), r.getNotifyPhone(), r.getRejectedReason(),
                r.getRejectionReasonCode(), r.getRejectionMessage(), r.getRejectedAt(), r.getCancelReason(),
                r.getRequestedAt(), r.getApprovedAt(), r.getPriceSnapshot(), r.getPaymentExpiresAt(), access.expiresAt(r), requests);
    }

    private void validate(Product product, ReservationDtos.CreateRequest q) { validateCommon(product, q.contactMethod(), q.contactValue(), q.reservedTime(), q.durationMin(), q.questionCount(), q.questionContents(), q.topicCode(), q.topicOther(), q.currentSituation(), q.preQuestionAnswers(), q.productOptionId()); }
    private void validate(Product product, ReservationDtos.UpdateRequest q) { validateCommon(product, q.contactMethod(), q.contactValue(), q.reservedTime(), q.durationMin(), q.questionCount(), q.questionContents(), q.topicCode(), q.topicOther(), q.currentSituation(), q.preQuestionAnswers(), q.productOptionId()); }

    private void validateCommon(Product product, String contactMethod, String contactValue, LocalTime time, Short duration, Short questionCount,
                                JsonNode contents, String topicCode, String topicOther, String situation, JsonNode preAnswers, Long optionId) {
        if (!List.of("전화", "카톡").contains(contactMethod)) throw new BadRequestException("상담 방식은 전화 또는 카톡이어야 합니다.");
        if ("시간제".equals(product.getProductType())) {
            if (time == null || duration == null || questionCount != null) throw new BadRequestException("시간제 예약 정보를 확인해 주세요.");
            if (optionId == null) throw new BadRequestException("시간 옵션을 선택해 주세요.");
            ProductOption option = options.findById(optionId).filter(x -> x.getProductId().equals(product.getProductId()) && x.isActive()).orElseThrow(() -> new BadRequestException("판매 중인 시간 옵션을 찾을 수 없습니다."));
            if (!option.getDurationMin().equals(duration)) throw new BadRequestException("시간 옵션과 예약 시간이 일치하지 않습니다.");
        } else {
            if (time != null || duration != null || questionCount == null || questionCount < 1) throw new BadRequestException("질문제 예약 정보를 확인해 주세요.");
            if (product.getMaxQuestionCount() != null && questionCount > product.getMaxQuestionCount()) throw new BadRequestException("최대 질문 수를 초과했습니다.");
            if (contents == null || !contents.isArray() || contents.size() != questionCount) throw new BadRequestException("질문 내용 개수가 질문 수와 일치하지 않습니다.");
            Set<Integer> questionNumbers = new HashSet<>();
            for (JsonNode item : contents) {
                if (!item.isObject() || !item.path("no").canConvertToInt()) throw new BadRequestException("질문 번호를 확인해 주세요.");
                int number = item.path("no").asInt();
                if (number < 1 || number > questionCount || !questionNumbers.add(number)) throw new BadRequestException("질문 번호가 중복되었거나 올바르지 않습니다.");
                String content = item.path("content").asText("").trim();
                if (content.isEmpty()) throw new BadRequestException("질문 내용을 모두 입력해 주세요.");
                if (content.length() > 2000) throw new BadRequestException("질문 내용은 항목당 2000자 이내로 입력해 주세요.");
            }
        }
        validatePreQuestionSettings(product, topicCode, topicOther, situation);
        validatePreAnswers(product, preAnswers);
    }

    private void validatePreQuestionSettings(Product product, String topicCode, String topicOther, String situation) {
        if (product.isSubjectEnabled()) {
            if (topicCode == null || topicCode.isBlank()) throw new BadRequestException("상담 주제를 선택해 주세요.");
            if ("기타".equals(topicCode)) {
                if (topicOther == null || topicOther.isBlank()) throw new BadRequestException("기타 상담 주제를 입력해 주세요.");
            } else if (topics.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId()).stream().noneMatch(t -> t.getTopicCode().equals(topicCode))) {
                throw new BadRequestException("선택할 수 없는 상담 주제입니다.");
            }
        } else if ((topicCode != null && !topicCode.isBlank()) || (topicOther != null && !topicOther.isBlank())) {
            throw new BadRequestException("상담 주제가 비활성화된 상품입니다.");
        }
        if (!product.isCurrentSituationEnabled() && situation != null && !situation.isBlank()) throw new BadRequestException("현재 상황 입력이 비활성화된 상품입니다.");
    }

    private void validatePreAnswers(Product product, JsonNode answers) {
        List<ProductQuestion> questions = productQuestions.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId());
        if (questions.isEmpty()) {
            if (answers != null && answers.isArray() && !answers.isEmpty()) throw new BadRequestException("사전 질문이 없는 상품입니다.");
            return;
        }
        if (answers == null || !answers.isArray()) {
            if (questions.stream().anyMatch(ProductQuestion::isRequired)) throw new BadRequestException("필수 사전 질문에 답변해 주세요.");
            return;
        }
        Set<Integer> answerNumbers = new HashSet<>();
        for (JsonNode answer : answers) {
            if (!answer.has("no") || !answer.path("no").canConvertToInt()) {
                throw new BadRequestException("사전 질문 답변 번호를 확인해 주세요.");
            }
            int number = answer.path("no").asInt();
            if (number < 1 || number > questions.size() || !answerNumbers.add(number)) {
                throw new BadRequestException("사전 질문 답변 번호가 중복되었거나 올바르지 않습니다.");
            }
        }
        for (int i = 0; i < questions.size(); i++) {
            ProductQuestion question = questions.get(i);
            if (!question.isRequired()) continue;
            JsonNode answer = null;
            for (JsonNode node : answers) if (node.path("no").asInt() == i + 1) { answer = node; break; }
            String value = answer == null ? "" : answer.path("answer").asText(answer.path("content").asText(""));
            if (value.isBlank()) throw new BadRequestException("필수 사전 질문에 답변해 주세요.");
        }
    }

    private void validateSlot(Seller seller, ReservationDtos.CreateRequest q, Long ignoredReservationId) { validateSlotInternal(seller, q.reservedDate(), q.reservedTime(), q.durationMin(), ignoredReservationId); }
    private void validateSlot(Seller seller, ReservationDtos.UpdateRequest q, Long ignoredReservationId) { validateSlotInternal(seller, q.reservedDate(), q.reservedTime(), q.durationMin(), ignoredReservationId); }
    private void validateSlotInternal(Seller seller, LocalDate date, LocalTime time, Short duration, Long ignoredReservationId) {
        availability.requireBookable(seller.getSellerId(), date, time, duration, ignoredReservationId);
    }

    private JsonNode snapshotPreAnswers(Product product, JsonNode answers) {
        if (answers == null || !answers.isArray()) return answers;
        List<ProductQuestion> questions = productQuestions
                .findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId());
        ArrayNode snapshot = JsonNodeFactory.instance.arrayNode();
        for (JsonNode answer : answers) {
            int number = answer.path("no").asInt();
            if (number < 1 || number > questions.size()) continue;
            ProductQuestion question = questions.get(number - 1);
            String value = answer.path("answer").asText(answer.path("content").asText(""));
            ObjectNode item = JsonNodeFactory.instance.objectNode();
            item.put("no", number);
            item.put("questionId", question.getId());
            item.put("questionText", question.getQuestionText());
            item.put("answer", value);
            snapshot.add(item);
        }
        return snapshot;
    }

    private JsonNode preAnswersForView(Reservation reservation, Product product) {
        JsonNode answers = reservation.getPreQuestionAnswers();
        if (answers == null || !answers.isArray() || answers.isEmpty()
                || answers.get(0).hasNonNull("questionText") || product == null) return answers;
        return snapshotPreAnswers(product, answers);
    }

    JsonNode preAnswersForView(Reservation reservation) {
        return preAnswersForView(reservation, reservation.getProductId() == null
                ? null : products.findById(reservation.getProductId()).orElse(null));
    }

    private Product product(Long productId) { return products.findById(productId).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다.")); }
    private void verifyProductSeller(Product product, Seller seller) { if (!product.getSellerId().equals(seller.getSellerId())) throw new BadRequestException("상품과 셀러가 일치하지 않습니다."); }
    private int estimate(Product product, ReservationDtos.CreateRequest q) { int unit = q.productOptionId() == null ? product.getUnitPrice() : options.findById(q.productOptionId()).map(ProductOption::getUnitPrice).orElse(product.getUnitPrice()); return "질문제".equals(product.getProductType()) ? Math.multiplyExact(unit, q.questionCount()) : unit; }
    private int estimate(Product product, ReservationDtos.UpdateRequest q) { int unit = q.productOptionId() == null ? product.getUnitPrice() : options.findById(q.productOptionId()).map(ProductOption::getUnitPrice).orElse(product.getUnitPrice()); return "질문제".equals(product.getProductType()) ? Math.multiplyExact(unit, q.questionCount()) : unit; }
    private String optionDescription(Long optionId) { return optionId == null ? null : options.findById(optionId).map(ProductOption::getDescription).orElse(null); }
    private JsonNode sqlNull(JsonNode value) { return value == null || value.isNull() ? null : value; }
    private Seller resolve(String key) { return key.matches("\\d+") ? sellers.findById(Long.valueOf(key)).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다.")) : sellers.findByPublicSlug(key).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다.")); }
    private void validatePhone(String value, String label) { if (value == null || !MOBILE_PHONE.matcher(value).matches()) throw new BadRequestException(label + "는 010-0000-0000 형식으로 입력해주세요."); }
    private String digits(String value) { return value.replaceAll("[^0-9]", ""); }
    private String orderCode() { return "VLT-" + Base64.getUrlEncoder().withoutPadding().encodeToString(UUID.randomUUID().toString().getBytes(StandardCharsets.UTF_8)).substring(0, 14).toUpperCase(); }
    private String label(String status) { return switch (status) { case "결제대기" -> "결제 대기"; case "승인대기" -> "결제 완료 · 승인 대기"; case "예약확정" -> "예약 확정"; case "거절" -> "예약 거절"; case "고객취소" -> "고객 취소"; case "진행완료" -> "진행 완료"; default -> status; }; }
}
