package com.violet.backend.seed;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.violet.backend.reservation.ReservationLinkService;
import com.violet.backend.reservation.ReservationAccessService;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.ProductQuestion;
import com.violet.backend.reservation.domain.ProductTopic;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.domain.ReservationChangeRequest;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductQuestionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ProductTopicRepository;
import com.violet.backend.reservation.repository.ReservationChangeRequestRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.customer.domain.Customer;
import com.violet.backend.customer.repository.CustomerRepository;
import com.violet.backend.payment.domain.Payment;
import com.violet.backend.payment.gateway.PaymentProvider;
import com.violet.backend.payment.repository.PaymentRepository;
import com.violet.backend.seller.domain.Channel;
import com.violet.backend.seller.domain.Holiday;
import com.violet.backend.seller.domain.Notice;
import com.violet.backend.seller.domain.RecurringHoliday;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.domain.SellerTag;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.ChannelRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.NoticeRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.SellerTagRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Profile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Component
@Profile("dev")
@ConditionalOnProperty(prefix = "app.seed", name = "enabled", havingValue = "true")
public class DevSeedData implements ApplicationRunner {
    private static final Logger log = LoggerFactory.getLogger(DevSeedData.class);
    private static final String SEED_PHONE = "01099990000";
    private static final String SEED_PASSWORD = "Password123!";
    private static final String PUBLIC_SLUG = "dev-seller";

    private final SellerRepository sellers;
    private final SellerTagRepository tags;
    private final ChannelRepository channels;
    private final NoticeRepository notices;
    private final ProductRepository products;
    private final ProductOptionRepository options;
    private final ProductQuestionRepository questions;
    private final ProductTopicRepository topics;
    private final WeeklyScheduleRepository schedules;
    private final HolidayRepository holidays;
    private final RecurringHolidayRepository recurringHolidays;
    private final CustomerRepository customers;
    private final ReservationRepository reservations;
    private final ReservationChangeRequestRepository changes;
    private final PaymentRepository payments;
    private final PasswordEncoder passwordEncoder;
    private final ReservationLinkService links;
    private final ReservationAccessService access;
    private final ObjectMapper mapper;

    public DevSeedData(SellerRepository sellers, SellerTagRepository tags, ChannelRepository channels,
                       NoticeRepository notices, ProductRepository products, ProductOptionRepository options,
                       ProductQuestionRepository questions, ProductTopicRepository topics,
                       WeeklyScheduleRepository schedules, HolidayRepository holidays,
                       RecurringHolidayRepository recurringHolidays, CustomerRepository customers,
                       ReservationRepository reservations, ReservationChangeRequestRepository changes,
                       PaymentRepository payments,
                       PasswordEncoder passwordEncoder,
                       ReservationLinkService links, ReservationAccessService access, ObjectMapper mapper) {
        this.sellers = sellers;
        this.tags = tags;
        this.channels = channels;
        this.notices = notices;
        this.products = products;
        this.options = options;
        this.questions = questions;
        this.topics = topics;
        this.schedules = schedules;
        this.holidays = holidays;
        this.recurringHolidays = recurringHolidays;
        this.customers = customers;
        this.reservations = reservations;
        this.changes = changes;
        this.payments = payments;
        this.passwordEncoder = passwordEncoder;
        this.links = links;
        this.access = access;
        this.mapper = mapper;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        Seller existingSeller = sellers.findByPhoneNumber(SEED_PHONE).orElse(null);
        if (existingSeller != null) {
            upgradeExistingSeed(existingSeller);
            seedPayments(existingSeller.getSellerId());
            log.info("개발용 seed를 최신 시나리오로 보강했습니다. phone={}", SEED_PHONE);
            return;
        }

        Seller seller = Seller.create(SEED_PHONE, passwordEncoder.encode(SEED_PASSWORD), "별빛타로");
        seller.updateProfile("별빛타로", "재회·속마음·연애 전문 타로 상담", null, PUBLIC_SLUG);
        seller.updatePolicy(
                "예약 가능 시간과 상담 방식을 확인한 뒤 예약해 주세요. 상담 전 필요한 내용을 미리 작성해 주세요.",
                "예약 확정 전에는 취소할 수 있으며, 결제 금액은 전액 환불됩니다. 예약 확정 후 취소는 취소·환불 정책에 따라 처리됩니다.",
                (short) 60);
        seller = sellers.saveAndFlush(seller);
        seller.setCreatedAtForSeed(LocalDateTime.of(2026, 8, 25, 9, 0));
        sellers.saveAndFlush(seller);

        seedProfile(seller.getSellerId());
        seedAvailability(seller.getSellerId());
        Product timeProduct = seedTimeProduct(seller.getSellerId());
        Product questionProduct = seedQuestionProduct(seller.getSellerId());
        seedReservations(seller.getSellerId(), timeProduct, questionProduct);
        seedPayments(seller.getSellerId());

        log.info("개발용 seed 생성 완료: sellerId={}, phone={}, password={}, publicSlug={}",
                seller.getSellerId(), SEED_PHONE, SEED_PASSWORD, PUBLIC_SLUG);
    }

    private void seedProfile(Long sellerId) {
        tags.save(SellerTag.create(sellerId, "상담 경력 3년", (short) 0));
        tags.save(SellerTag.create(sellerId, "누적 상담 1,200+", (short) 1));
        channels.save(Channel.create(sellerId, "인스타그램", "https://www.instagram.com/starlight_tarot/", "인스타그램 @Starlight_Tarot", (short) 0, true, true));
        channels.save(Channel.create(sellerId, "카카오채널", "https://pf.kakao.com/", "별빛타로 카카오채널", (short) 1, true, false));
        notices.save(Notice.create(sellerId, "8월 상담 일정 안내", "8월 상담 일정을 안내드립니다. 예약 가능 시간과 상담 방식을 확인해 주세요."));
        notices.save(Notice.create(sellerId, "상담 예약 시 주의사항", "예약 전 상담 시간과 연락처를 정확히 확인해 주세요. 상담 방식에 따라 연락 방법이 달라질 수 있습니다."));
        notices.save(Notice.create(sellerId, "환불 규정 안내", "예약 확정 전 취소는 전액 환불되며, 예약 확정 후 취소는 환불 정책에 따라 처리됩니다."));
    }

    private void seedAvailability(Long sellerId) {
        for (short day = 1; day <= 4; day++) {
            schedules.save(WeeklySchedule.create(sellerId, day, LocalTime.of(10, 0), LocalTime.of(22, 0)));
        }
        schedules.save(WeeklySchedule.create(sellerId, (short) 5, LocalTime.of(20, 0), LocalTime.of(1, 0), true));
        schedules.save(WeeklySchedule.create(sellerId, (short) 6, LocalTime.of(10, 0), LocalTime.of(22, 0)));
        recurringHolidays.save(RecurringHoliday.create(sellerId, (short) 7, "매주 일요일 정기 휴무", true));
        holidays.save(Holiday.create(sellerId, LocalDate.now().plusDays(14), "개발용 임시 휴무", false, true));
    }

    private Product seedTimeProduct(Long sellerId) {
        Product product = products.saveAndFlush(Product.create(sellerId, "시간제", "시간제 타로", 15000, (short) 15,
                "15분·30분·60분 중 원하는 시간으로 상담받을 수 있습니다.", null));
        product.updatePreQuestionSettings(true, true);
        products.saveAndFlush(product);
        options.save(ProductOption.create(product.getProductId(), (short) 15, 15000, "15분 상담", (short) 0, true));
        options.save(ProductOption.create(product.getProductId(), (short) 30, 30000, "30분 상담", (short) 1, true));
        options.save(ProductOption.create(product.getProductId(), (short) 60, 60000, "60분 상담", (short) 2, true));
        options.save(ProductOption.create(product.getProductId(), (short) 20, 20000, "20분 유연 상담", (short) 3, true));
        seedQuestionsAndTopics(product.getProductId());
        return product;
    }

    private Product seedQuestionProduct(Long sellerId) {
        Product product = products.saveAndFlush(Product.create(sellerId, "질문제", "질문제 타로", 7000, null,
                "궁금한 질문을 작성하면 질문 개수에 맞춰 답변받을 수 있습니다.", (short) 3));
        product.updatePreQuestionSettings(true, true);
        products.saveAndFlush(product);
        seedQuestionsAndTopics(product.getProductId());
        return product;
    }

    private void seedQuestionsAndTopics(Long productId) {
        questions.save(ProductQuestion.create(productId, "상담 전에 궁금한 점이 있다면 자유롭게 작성해 주세요.", true, (short) 0, true));
        questions.save(ProductQuestion.create(productId, "현재 상황을 간단히 알려주세요.", false, (short) 1, true));
        topics.save(ProductTopic.create(productId, "연애운", "연애운", (short) 0, true));
        topics.save(ProductTopic.create(productId, "재회운", "재회운", (short) 1, true));
        topics.save(ProductTopic.create(productId, "합격운", "합격운", (short) 2, true));
    }

    private void seedReservations(Long sellerId, Product timeProduct, Product questionProduct) {
        LocalDate today = LocalDate.now();
        LocalDate monday = nextDate(today, 1, 1);
        LocalDate tuesday = nextDate(today, 2, 1);
        LocalDate wednesday = nextDate(today, 3, 1);
        LocalDate thursday = nextDate(today, 4, 1);
        LocalDate friday = nextDate(today, 5, 1);
        LocalDate saturday = nextDate(today, 6, 1);

        Reservation timePending = createReservation(sellerId, timeProduct, "VLT-DEV-TIME-PEND", "김하늘", "전화", "010-9000-0001", monday, LocalTime.of(11, 0), (short) 15, null, null, "연애운", "", "새로운 만남이 궁금합니다.", 15000, "시간제 승인 대기 예약");
        Reservation timeConfirmed = createReservation(sellerId, timeProduct, "VLT-DEV-TIME-CONF", "이서윤", "카톡", "별빛타로_서윤", tuesday, LocalTime.of(14, 0), (short) 30, null, null, "재회운", "", "연락을 다시 시작해도 될지 궁금합니다.", 30000, "시간제 예약 확정");
        approve(timeConfirmed);
        Reservation timeCompleted = createReservation(sellerId, timeProduct, "VLT-DEV-TIME-DONE", "박지훈", "전화", "010-9000-0003", today.minusDays(2), LocalTime.of(16, 0), (short) 60, null, null, "합격운", "", "시험 결과가 궁금합니다.", 60000, "시간제 진행 완료");
        approveAndComplete(timeCompleted);

        ArrayNode questionContents2 = questionContents("헤어진 사람과 다시 만날 수 있을까요?", "제가 먼저 연락해도 될까요?");
        Reservation questionPending = createReservation(sellerId, questionProduct, "VLT-DEV-Q-PEND", "최민지", "카톡", "별빛타로_민지", wednesday, null, null, (short) 2, questionContents2, "재회운", "", "최근에 헤어진 사람과의 관계가 고민입니다.", 14000, "질문제 승인 대기 예약");
        Reservation questionConfirmed = createReservation(sellerId, questionProduct, "VLT-DEV-Q-CONF", "정수아", "전화", "010-9000-0005", thursday, null, null, (short) 1, questionContents("올해 이직해도 괜찮을까요?"), "합격운", "", "새로운 일을 준비하고 있습니다.", 7000, "질문제 예약 확정");
        approve(questionConfirmed);
        Reservation questionCompleted = createReservation(sellerId, questionProduct, "VLT-DEV-Q-DONE", "한예린", "카톡", "별빛타로_예린", today.minusDays(3), null, null, (short) 3, questionContents("상대방의 현재 마음이 궁금해요.", "연락이 다시 올까요?", "제가 할 수 있는 행동은 무엇인가요?"), "연애운", "", "관계의 방향을 알고 싶습니다.", 21000, "질문제 진행 완료");
        approveAndComplete(questionCompleted);
        Reservation cancellationReservation = createReservation(sellerId, questionProduct, "VLT-DEV-Q-CANCEL", "오지민", "전화", "010-9000-0007", friday, null, null, (short) 2, questionContents("다시 연락을 해도 될까요?", "상대방의 마음이 궁금합니다."), "재회운", "", "개인 사정으로 상담 일정을 다시 확인하고 싶습니다.", 14000, "취소 요청이 접수된 예약");
        approve(cancellationReservation);
        changes.save(ReservationChangeRequest.create(cancellationReservation.getReservationId(), "취소", null, null, "개인 사정으로 취소 요청"));

        logReservation(timePending);
        logReservation(timeConfirmed);
        logReservation(timeCompleted);
        logReservation(questionPending);
        logReservation(questionConfirmed);
        logReservation(questionCompleted);
        logReservation(cancellationReservation);

        Reservation rejected = createReservation(sellerId, questionProduct, "VLT-DEV-Q-REJECT", "윤라임", "카톡", "lime123", saturday, null, null, (short) 1, questionContents("현재 관계의 흐름을 알고 싶어요."), "연애운", "", "거절 사유 표시 테스트 예약입니다.", 7000, "구조화된 거절 사유 예시");
        rejected.paymentCompleted();
        rejected.reject("TIME_UNAVAILABLE", "해당 시간은 어렵지만, 21시 이후에는 상담 가능합니다.", "해당 시간에 상담이 어려워요: 해당 시간은 어렵지만, 21시 이후에는 상담 가능합니다.");
        reservations.save(rejected);
        logReservation(rejected);
    }

    private void seedPayments(Long sellerId) {
        Map<String, Integer> amounts = Map.of(
                "VLT-DEV-TIME-PEND", 15000,
                "VLT-DEV-Q-PEND", 14000,
                "VLT-DEV-Q-CANCEL", 14000);

        reservations.findBySellerIdOrderByRequestedAtDesc(sellerId).stream()
                .filter(reservation -> amounts.containsKey(reservation.getOrderCode()))
                .filter(reservation -> reservation.getProductId() != null)
                .filter(reservation -> !List.of("거절", "고객취소", "진행완료").contains(reservation.getStatus()))
                .filter(reservation -> payments.findTopByReservationIdOrderByCreatedAtDesc(
                        reservation.getReservationId()).isEmpty())
                .forEach(reservation -> seedCapturedMockPayment(reservation, amounts.get(reservation.getOrderCode())));
    }

    private void seedCapturedMockPayment(Reservation reservation, int amount) {
        Product product = products.findById(reservation.getProductId()).orElseThrow();
        int vat = (amount + 5) / 11;
        Payment payment = Payment.created(
                reservation.getReservationId(), PaymentProvider.MOCK,
                "mock-session-dev-" + reservation.getOrderCode().toLowerCase(),
                "violet-mock", product.getName(), amount);
        payment.applySession("violet-mock", amount - vat, vat, 0, "TAXABLE", "GENERAL");
        payment.captured("MOCK_PAYMENT_CAPTURED", "개발용 모의 결제가 완료되었습니다.");
        payments.save(payment);
        reservation.paymentCompleted();
        reservations.save(reservation);
    }

    private Reservation createReservation(Long sellerId, Product product, String orderCode, String customerName,
                                          String contactMethod, String contactValue, LocalDate date, LocalTime time,
                                          Short duration, Short questionCount, JsonNode questionContents,
                                          String topicCode, String topicOther, String situation, int amount, String memo) {
        String phone = contactMethod.equals("전화") ? contactValue.replaceAll("[^0-9]", "") : "010-9000-9999";
        Customer customer = customers.findByPhoneNumber(phone).orElseGet(() -> customers.save(Customer.create(phone)));
        JsonNode answers = preQuestionAnswers(product);
        Reservation reservation = Reservation.create(customer.getCustomerId(), sellerId, product.getProductId(),
                optionId(product, duration), orderCode, customerName, contactMethod, contactValue, "01090009999",
                date, time, duration, questionCount, questionContents, topicCode, topicOther, situation, answers, memo);
        ProductOption option = optionId(product, duration) == null ? null : options.findById(optionId(product, duration)).orElse(null);
        reservation.applySnapshot(product.getProductType(), product.getName(), option == null ? null : option.getDescription(),
                amount, LocalDateTime.now().plusMinutes(15));
        reservation.setAccessTokenHash(access.hash(links.token(orderCode)));
        Reservation saved = reservations.saveAndFlush(reservation);
        return saved;
    }

    private Long optionId(Product product, Short duration) {
        if (!"시간제".equals(product.getProductType())) return null;
        return options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId()).stream()
                .filter(option -> option.getDurationMin().equals(duration))
                .findFirst()
                .map(ProductOption::getId)
                .orElseThrow();
    }

    private void approve(Reservation reservation) {
        reservation.paymentCompleted();
        reservation.approve();
        reservations.save(reservation);
    }

    private void approveAndComplete(Reservation reservation) {
        reservation.paymentCompleted();
        reservation.approve();
        reservation.complete();
        reservations.save(reservation);
    }

    private ArrayNode questionContents(String... values) {
        ArrayNode result = mapper.createArrayNode();
        for (int i = 0; i < values.length; i++) {
            result.add(object("no", i + 1, "content", values[i]));
        }
        return result;
    }

    private ArrayNode preQuestionAnswers(Product product) {
        ArrayNode result = mapper.createArrayNode();
        List<ProductQuestion> productQuestions = questions.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId());
        if (!productQuestions.isEmpty()) result.add(preAnswer(1, productQuestions.get(0), "상담 전에 미리 작성한 답변입니다."));
        if (productQuestions.size() > 1) result.add(preAnswer(2, productQuestions.get(1), "현재 상황과 고민을 자세히 적었습니다."));
        return result;
    }

    private ObjectNode preAnswer(int no, ProductQuestion question, String answer) {
        return mapper.createObjectNode().put("no", no).put("questionId", question.getId())
                .put("questionText", question.getQuestionText()).put("answer", answer);
    }

    private void upgradeExistingSeed(Seller seller) {
        Long sellerId = seller.getSellerId();
        Product timeProduct = products.findBySellerIdOrderByDisplayOrderAsc(sellerId).stream()
                .filter(product -> "시간제".equals(product.getProductType())).findFirst().orElse(null);
        Product questionProduct = products.findBySellerIdOrderByDisplayOrderAsc(sellerId).stream()
                .filter(product -> "질문제".equals(product.getProductType())).findFirst().orElse(null);
        if (timeProduct != null && options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(timeProduct.getProductId()).stream()
                .noneMatch(option -> option.getDurationMin() == 20)) {
            options.save(ProductOption.create(timeProduct.getProductId(), (short) 20, 20000, "20분 유연 상담", (short) 3, true));
        }
        schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(sellerId).stream()
                .filter(schedule -> schedule.getDayOfWeek() == 5).findFirst()
                .ifPresent(schedule -> schedule.update(LocalTime.of(20, 0), LocalTime.of(1, 0), true));
        if (questionProduct != null && reservations.findByOrderCode("VLT-DEV-Q-REJECT").isEmpty()) {
            Reservation rejected = createReservation(sellerId, questionProduct, "VLT-DEV-Q-REJECT", "윤라임", "카톡", "lime123",
                    nextDate(LocalDate.now(), 6, 1), null, null, (short) 1,
                    questionContents("현재 관계의 흐름을 알고 싶어요."), "연애운", "", "거절 사유 표시 테스트 예약입니다.", 7000, "구조화된 거절 사유 예시");
            rejected.paymentCompleted();
            rejected.reject("TIME_UNAVAILABLE", "해당 시간은 어렵지만, 21시 이후에는 상담 가능합니다.", "해당 시간에 상담이 어려워요: 해당 시간은 어렵지만, 21시 이후에는 상담 가능합니다.");
        }
        reservations.findBySellerIdOrderByRequestedAtDesc(sellerId).stream()
                .filter(reservation -> reservation.getOrderCode().startsWith("VLT-DEV-"))
                .forEach(reservation -> reservation.setAccessTokenHash(access.hash(links.token(reservation.getOrderCode()))));
    }

    private ObjectNode object(String key1, int value1, String key2, String value2) {
        return mapper.createObjectNode().put(key1, value1).put(key2, value2);
    }

    private void logReservation(Reservation reservation) {
        log.info("개발용 seed 예약: orderCode={}, status={}, accessToken={}, publicUrl={}",
                reservation.getOrderCode(), reservation.getStatus(), links.token(reservation.getOrderCode()), links.publicUrl(reservation));
    }

    private LocalDate nextDate(LocalDate base, int dayOfWeek, int weeksAhead) {
        int delta = (dayOfWeek - base.getDayOfWeek().getValue() + 7) % 7;
        if (delta == 0) delta = 7;
        return base.plusDays(delta + (long) weeksAhead * 7);
    }
}
