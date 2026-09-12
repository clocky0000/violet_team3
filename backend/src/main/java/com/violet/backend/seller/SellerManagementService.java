package com.violet.backend.seller;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.reservation.AvailabilityService;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.ProductQuestion;
import com.violet.backend.reservation.domain.ProductTopic;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductQuestionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ProductTopicRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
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
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class SellerManagementService {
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
    private final ProfileImageStorageService profileImages;
    private final AvailabilityService availability;
    private final ReservationRepository reservations;

    public SellerManagementService(SellerRepository sellers, SellerTagRepository tags, ChannelRepository channels,
                                   NoticeRepository notices, ProductRepository products, ProductOptionRepository options,
                                   ProductQuestionRepository questions, ProductTopicRepository topics,
                                    WeeklyScheduleRepository schedules, HolidayRepository holidays,
                                    RecurringHolidayRepository recurringHolidays,
                                    ProfileImageStorageService profileImages,
                                    AvailabilityService availability,
                                    ReservationRepository reservations) {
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
        this.profileImages = profileImages;
        this.availability = availability;
        this.reservations = reservations;
    }

    @Transactional(readOnly = true)
    public ProfileImageDtos.UploadResponse uploadProfileImage(Long id, MultipartFile file) {
        seller(id);
        return profileImages.store(id, file);
    }

    @Transactional(readOnly = true)
    public Seller seller(Long id) { return sellers.findById(id).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다.")); }

    @Transactional(readOnly = true)
    public SellerManagementDtos.MeResponse me(Long id) {
        Seller seller = seller(id);
        List<String> labels = tags.findBySellerIdOrderByDisplayOrderAsc(id).stream()
                .map(SellerTag::getLabel).toList();
        return new SellerManagementDtos.MeResponse(
                seller.getSellerId(), seller.getPhoneNumber(), seller.getDisplayName(),
                seller.getProfileIntro(), seller.getProfileImageUrl(), seller.getCancelDeadlineMin(),
                seller.getBookingNotice(), seller.getCancelPolicy(), seller.getTimezone(),
                seller.getKakaoChannelUrl(), seller.getPublicSlug(), labels);
    }

    @Transactional
    public Seller profile(Long id, SellerManagementDtos.ProfileRequest request) {
        Seller seller = seller(id);
        seller.updateProfile(request.displayName(), request.profileIntro(), request.profileImageUrl(), request.publicSlug());
        tags.deleteBySellerId(id);
        // seller_tag에는 (seller_id, label) 유니크 제약이 있으므로
        // 기존 태그 삭제를 먼저 DB에 반영한 뒤 같은 태그를 다시 저장해야 한다.
        tags.flush();
        if (request.tags() != null) {
            short order = 0;
            for (String tag : request.tags()) if (tag != null && !tag.isBlank()) tags.save(SellerTag.create(id, tag.trim(), order++));
        }
        return seller;
    }

    @Transactional
    public Seller policy(Long id, SellerManagementDtos.PolicyRequest request) {
        Seller seller = seller(id);
        seller.updatePolicy(request.bookingNotice(), request.cancelPolicy(), request.cancelDeadlineMin());
        return seller;
    }

    @Transactional(readOnly = true)
    public List<Channel> channels(Long id) { return channels.findBySellerIdOrderByDisplayOrderAsc(id); }

    @Transactional
    public Channel addChannel(Long id, SellerManagementDtos.ChannelRequest request) {
        List<Channel> sellerChannels = channelsForUpdate(id);
        if (sellerChannels.size() >= 5) throw new BadRequestException("문의 채널은 최대 5개까지 등록할 수 있습니다.");

        boolean active = request.active() == null || request.active();
        boolean representative = Boolean.TRUE.equals(request.representative());
        if (representative && !active) throw new BadRequestException("활성화된 채널만 대표 문의 채널로 설정할 수 있습니다.");
        if (representative && representativeCount(sellerChannels) >= 2) {
            throw new BadRequestException("대표 문의 채널은 최대 2개까지 설정할 수 있습니다.");
        }
        if (active && representativeCount(sellerChannels) == 0) representative = true;

        return channels.save(Channel.create(id, request.channelType(), request.channelUrl(), request.channelLabel(),
                request.displayOrder() == null ? 0 : request.displayOrder(), active, representative));
    }

    @Transactional
    public Channel updateChannel(Long id, Long channelId, SellerManagementDtos.ChannelRequest request) {
        List<Channel> sellerChannels = channelsForUpdate(id);
        Channel channel = channels.findById(channelId).orElseThrow(() -> new NotFoundException("채널을 찾을 수 없습니다."));
        if (!channel.getSellerId().equals(id)) throw new BadRequestException("본인 채널만 수정할 수 있습니다.");

        boolean active = request.active() == null ? channel.isActive() : request.active();
        boolean representative = request.representative() == null
                ? channel.isRepresentative() : request.representative();
        if (Boolean.TRUE.equals(request.representative()) && !active) {
            throw new BadRequestException("활성화된 채널만 대표 문의 채널로 설정할 수 있습니다.");
        }
        if (!active) representative = false;
        if (representative && !channel.isRepresentative() && representativeCount(sellerChannels) >= 2) {
            throw new BadRequestException("대표 문의 채널은 최대 2개까지 설정할 수 있습니다.");
        }

        channel.update(request.channelType(), request.channelUrl(), request.channelLabel(), request.displayOrder(),
                active, representative);
        ensureRepresentative(sellerChannels);
        return channel;
    }

    @Transactional
    public void deleteChannel(Long id, Long channelId) {
        List<Channel> sellerChannels = channelsForUpdate(id);
        Channel channel = channels.findById(channelId).orElseThrow(() -> new NotFoundException("채널을 찾을 수 없습니다."));
        if (!channel.getSellerId().equals(id)) throw new BadRequestException("본인 채널만 삭제할 수 있습니다.");
        channels.delete(channel);
        sellerChannels.removeIf(item -> item.getChannelId().equals(channelId));
        ensureRepresentative(sellerChannels);
    }

    private List<Channel> channelsForUpdate(Long sellerId) {
        sellers.findByIdForUpdate(sellerId)
                .orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."));
        return channels.findBySellerIdOrderByChannelIdAsc(sellerId);
    }

    private long representativeCount(List<Channel> sellerChannels) {
        return sellerChannels.stream().filter(Channel::isActive).filter(Channel::isRepresentative).count();
    }

    private void ensureRepresentative(List<Channel> sellerChannels) {
        if (representativeCount(sellerChannels) > 0) return;
        sellerChannels.stream().filter(Channel::isActive).findFirst()
                .ifPresent(channel -> channel.setRepresentative(true));
    }

    @Transactional(readOnly = true)
    public List<Notice> notices(Long id) { return notices.findBySellerIdOrderByUpdatedAtDesc(id); }

    @Transactional
    public Notice addNotice(Long id, SellerManagementDtos.NoticeRequest request) { return notices.save(Notice.create(id, request.title(), request.content())); }

    @Transactional
    public Notice updateNotice(Long id, Long noticeId, SellerManagementDtos.NoticeRequest request) {
        Notice notice = notices.findById(noticeId).orElseThrow(() -> new NotFoundException("공지를 찾을 수 없습니다."));
        if (!notice.getSellerId().equals(id)) throw new BadRequestException("본인 공지만 수정할 수 있습니다.");
        notice.update(request.title(), request.content());
        return notice;
    }

    @Transactional
    public void deleteNotice(Long id, Long noticeId) {
        Notice notice = notices.findById(noticeId).orElseThrow(() -> new NotFoundException("공지를 찾을 수 없습니다."));
        if (!notice.getSellerId().equals(id)) throw new BadRequestException("본인 공지만 삭제할 수 있습니다.");
        notices.delete(notice);
    }

    @Transactional(readOnly = true)
    public List<SellerManagementDtos.ProductView> products(Long id) { return products.findBySellerIdOrderByDisplayOrderAsc(id).stream().map(this::productView).toList(); }

    @Transactional
    public SellerManagementDtos.ProductView saveProduct(Long id, Long productId, SellerManagementDtos.ProductRequest request) {
        availability.lockSeller(id);
        if (!List.of("시간제", "질문제").contains(request.productType())) throw new BadRequestException("상품 유형은 시간제 또는 질문제입니다.");
        if ("시간제".equals(request.productType()) && (request.options() == null || request.options().isEmpty())) {
            throw new BadRequestException("시간제 상품은 하나 이상의 상담 시간을 선택해야 합니다.");
        }
        if ("질문제".equals(request.productType()) && (request.maxQuestionCount() == null || request.maxQuestionCount() < 1)) {
            throw new BadRequestException("질문제 상품은 최대 질문 개수를 입력해야 합니다.");
        }
        if ("질문제".equals(request.productType()) && request.options() != null && !request.options().isEmpty()) {
            throw new BadRequestException("질문제 상품에는 상담 시간 옵션을 등록할 수 없습니다.");
        }
        if (request.options() != null && request.options().stream().map(SellerManagementDtos.OptionRequest::durationMin).distinct().count() != request.options().size()) {
            throw new BadRequestException("같은 상담 시간 옵션을 중복 등록할 수 없습니다.");
        }
        if (request.durationMin() != null && request.durationMin() % 5 != 0) {
            throw new BadRequestException("상담 시간은 5분 단위로 입력해 주세요.");
        }
        if (request.options() != null && request.options().stream().anyMatch(option -> option.durationMin() % 5 != 0)) {
            throw new BadRequestException("상담 시간 옵션은 5분 단위로 입력해 주세요.");
        }
        if (request.topics() != null && request.topics().size() > 3) {
            throw new BadRequestException("상담 주제는 최대 3개까지 등록할 수 있습니다.");
        }
        if (request.topics() != null && request.topics().stream().map(SellerManagementDtos.TopicRequest::topicCode).distinct().count() != request.topics().size()) {
            throw new BadRequestException("같은 상담 주제를 중복 등록할 수 없습니다.");
        }
        if (Boolean.TRUE.equals(request.subjectEnabled()) && (request.topics() == null || request.topics().isEmpty())) {
            throw new BadRequestException("상담 주제를 활성화하려면 하나 이상의 주제를 등록해야 합니다.");
        }
        Product product = productId == null ? Product.create(id, request.productType(), request.name(), request.unitPrice(), request.durationMin(), request.description(), request.maxQuestionCount()) : products.findById(productId).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다."));
        if (!product.getSellerId().equals(id)) throw new BadRequestException("본인 상품만 수정할 수 있습니다.");
        if (productId == null && request.active() != null) product.update(null, null, null, null, null, null, request.active());
        if (productId != null) product.update(request.productType(), request.name(), request.unitPrice(), request.durationMin(), request.description(), request.maxQuestionCount(), request.active());
        product.updatePreQuestionSettings(request.subjectEnabled(), request.currentSituationEnabled());
        product = products.save(product);
        List<ProductOption> existingOptions = options.findByProductIdOrderByDisplayOrderAsc(product.getProductId());
        Map<Long, ProductOption> optionsById = new HashMap<>();
        Map<Short, ProductOption> optionsByDuration = new HashMap<>();
        existingOptions.forEach(option -> {
            optionsById.put(option.getId(), option);
            optionsByDuration.put(option.getDurationMin(), option);
        });
        Set<Long> retainedOptionIds = new HashSet<>();

        if (request.options() != null) {
            List<SellerManagementDtos.OptionRequest> orderedOptionRequests = new ArrayList<>(request.options());
            orderedOptionRequests.sort(java.util.Comparator.comparing(option -> option.id() == null));
            for (SellerManagementDtos.OptionRequest optionRequest : orderedOptionRequests) {
                ProductOption option;
                boolean durationChanged = false;
                if (optionRequest.id() != null) {
                    option = optionsById.get(optionRequest.id());
                    if (option == null) throw new BadRequestException("현재 상품에 속하지 않은 상담 시간 옵션입니다.");
                    ProductOption durationOwner = optionsByDuration.get(optionRequest.durationMin());
                    if (durationOwner != null && !durationOwner.getId().equals(option.getId())) {
                        throw new BadRequestException("해당 상담 시간으로 이미 등록된 옵션이 있습니다.");
                    }
                    if (!option.getDurationMin().equals(optionRequest.durationMin())) {
                        optionsByDuration.remove(option.getDurationMin());
                        optionsByDuration.put(optionRequest.durationMin(), option);
                        durationChanged = true;
                    }
                } else {
                    option = optionsByDuration.get(optionRequest.durationMin());
                    if (option == null) {
                        option = options.save(ProductOption.create(product.getProductId(), optionRequest.durationMin(),
                                optionRequest.unitPrice(), optionRequest.description(),
                                optionRequest.displayOrder() == null ? 0 : optionRequest.displayOrder(),
                                optionRequest.active() == null || optionRequest.active()));
                        optionsByDuration.put(optionRequest.durationMin(), option);
                    }
                }
                option.update(optionRequest.durationMin(), optionRequest.unitPrice(), optionRequest.description(),
                        optionRequest.displayOrder() == null ? 0 : optionRequest.displayOrder(),
                        optionRequest.active() == null || optionRequest.active());
                if (durationChanged) options.flush();
                if (option.getId() != null) retainedOptionIds.add(option.getId());
            }
        }
        existingOptions.stream()
                .filter(option -> !retainedOptionIds.contains(option.getId()))
                .forEach(ProductOption::deactivate);

        questions.findByProductIdOrderByDisplayOrderAsc(product.getProductId()).forEach(questions::delete);
        topics.findByProductIdOrderByDisplayOrderAsc(product.getProductId()).forEach(topics::delete);
        questions.flush();
        topics.flush();
        if (request.questions() != null) for (SellerManagementDtos.QuestionRequest question : request.questions()) questions.save(ProductQuestion.create(product.getProductId(), question.questionText(), question.required() == null || question.required(), question.displayOrder() == null ? 0 : question.displayOrder(), question.active() == null || question.active()));
        if (request.topics() != null) for (SellerManagementDtos.TopicRequest topic : request.topics()) topics.save(ProductTopic.create(product.getProductId(), topic.topicCode(), topic.label(), topic.displayOrder() == null ? 0 : topic.displayOrder(), topic.active() == null || topic.active()));
        return productView(product);
    }

    private SellerManagementDtos.ProductView productView(Product product) {
        List<SellerManagementDtos.OptionView> optionViews = options.findByProductIdOrderByDisplayOrderAsc(product.getProductId()).stream()
                .map(option -> new SellerManagementDtos.OptionView(option.getId(), option.getDurationMin(), option.getUnitPrice(), option.getDescription(), option.getDisplayOrder(), option.isActive())).toList();
        List<SellerManagementDtos.QuestionView> questionViews = questions.findByProductIdOrderByDisplayOrderAsc(product.getProductId()).stream()
                .map(question -> new SellerManagementDtos.QuestionView(question.getId(), question.getQuestionText(), question.isRequired(), question.getDisplayOrder(), question.isActive())).toList();
        List<SellerManagementDtos.TopicView> topicViews = topics.findByProductIdOrderByDisplayOrderAsc(product.getProductId()).stream()
                .map(topic -> new SellerManagementDtos.TopicView(topic.getId(), topic.getTopicCode(), topic.getLabel(), topic.getDisplayOrder(), topic.isActive())).toList();
        return new SellerManagementDtos.ProductView(product.getProductId(), product.getProductType(), product.getName(), product.getDurationMin(), product.getUnitPrice(), product.getDescription(), product.getDisplayOrder(), product.getMaxQuestionCount(), product.isActive(), product.isSubjectEnabled(), product.isCurrentSituationEnabled(), optionViews, questionViews, topicViews);
    }

    @Transactional
    public SellerManagementDtos.ProductView setProductActive(Long id, Long productId, boolean active) {
        availability.lockSeller(id);
        Product product = products.findById(productId).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다."));
        if (!product.getSellerId().equals(id)) throw new BadRequestException("본인 상품만 수정할 수 있습니다.");
        product.update(null, null, null, null, null, null, active);
        return productView(product);
    }

    @Transactional
    public void deleteProduct(Long id, Long productId) {
        availability.lockSeller(id);
        Product product = products.findById(productId).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다."));
        if (!product.getSellerId().equals(id)) throw new BadRequestException("본인 상품만 삭제할 수 있습니다.");
        List<Reservation> productReservations = reservations.findByProductIdForUpdate(productId);
        LocalDateTime now = LocalDateTime.now();
        boolean hasActiveReservation = productReservations.stream().anyMatch(reservation ->
                List.of("승인대기", "예약확정").contains(reservation.getStatus())
                        || ("결제대기".equals(reservation.getStatus()) && !reservation.isPaymentExpired(now)));
        if (hasActiveReservation) {
            throw new BadRequestException("진행 중인 예약이 있어 상품을 삭제할 수 없습니다. 예약이 종료되거나 결제 시간이 만료된 후 다시 시도해 주세요.");
        }
        boolean missingSnapshot = productReservations.stream().anyMatch(reservation ->
                reservation.getProductTypeSnapshot() == null
                        || reservation.getProductNameSnapshot() == null
                        || reservation.getPriceSnapshot() == null);
        if (missingSnapshot) {
            throw new BadRequestException("과거 예약의 상품 정보 보존이 완료되지 않아 삭제할 수 없습니다.");
        }
        productReservations.forEach(Reservation::detachProduct);
        reservations.flush();
        products.delete(product);
        products.flush();
    }

    @Transactional
    public List<WeeklySchedule> replaceSchedules(Long id, List<SellerManagementDtos.ScheduleRequest> requests) {
        availability.lockSeller(id);
        if (requests == null) throw new BadRequestException("예약 가능 시간 목록이 필요합니다.");
        if (requests.stream().map(SellerManagementDtos.ScheduleRequest::dayOfWeek).distinct().count() != requests.size()) {
            throw new BadRequestException("요일별 예약 시간은 하나만 등록할 수 있습니다.");
        }
        validateScheduleOverlaps(requests);
        availability.ensureSchedulesKeepExistingBookings(id, requests.stream()
                .map(request -> new AvailabilityService.ScheduleSpec(request.dayOfWeek(), request.startTime(),
                        request.endTime(), request.endsNextDay()))
                .toList());
        schedules.deleteBySellerId(id);
        schedules.flush();
        List<WeeklySchedule> result = new ArrayList<>();
        for (SellerManagementDtos.ScheduleRequest request : requests) {
            if (request.endsNextDay()) {
                if (!request.startTime().isAfter(request.endTime())) {
                    throw new BadRequestException("익일 종료 시간은 시작 시간보다 이른 시각이어야 합니다.");
                }
            } else if (!request.startTime().isBefore(request.endTime())) {
                throw new BadRequestException("예약 가능 시간의 시작은 종료보다 빨라야 합니다.");
            }
            result.add(schedules.save(WeeklySchedule.create(id, request.dayOfWeek(), request.startTime(),
                    request.endTime(), request.endsNextDay())));
        }
        return result;
    }

    private void validateScheduleOverlaps(List<SellerManagementDtos.ScheduleRequest> requests) {
        Map<Integer, SellerManagementDtos.ScheduleRequest> byDay = new HashMap<>();
        requests.forEach(request -> byDay.put((int) request.dayOfWeek(), request));
        for (SellerManagementDtos.ScheduleRequest request : requests) {
            if (!request.endsNextDay()) continue;
            int nextDay = request.dayOfWeek() == 7 ? 1 : request.dayOfWeek() + 1;
            SellerManagementDtos.ScheduleRequest following = byDay.get(nextDay);
            if (following != null && request.endTime().isAfter(following.startTime())) {
                throw new BadRequestException("익일 종료 시간과 다음 요일의 시작 시간이 겹칩니다.");
            }
        }
    }

    @Transactional(readOnly = true)
    public List<WeeklySchedule> schedules(Long id) { return schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(id); }

    @Transactional(readOnly = true)
    public AvailabilityDtos.SettingsResponse availabilitySettings(Long id, LocalDate from, LocalDate to) {
        if (from == null || to == null || to.isBefore(from) || to.isAfter(from.plusYears(1))) {
            throw new BadRequestException("휴무일 조회 기간은 1년 이내로 입력해 주세요.");
        }
        return new AvailabilityDtos.SettingsResponse(schedules(id), recurringHolidays(id), holidays(id, from, to),
                availability.slotIntervalMinutes(id));
    }

    @Transactional(readOnly = true)
    public AvailabilityDtos.SlotIntervalResponse slotInterval(Long id) {
        return new AvailabilityDtos.SlotIntervalResponse(availability.slotIntervalMinutes(id));
    }

    @Transactional
    public Holiday addHoliday(Long id, SellerManagementDtos.HolidayRequest request) {
        availability.lockSeller(id);
        if (holidays.existsBySellerIdAndHolidayDate(id, request.holidayDate())) throw new BadRequestException("이미 등록된 휴무일입니다.");
        if (request.recurring()) throw new BadRequestException("정기휴무는 요일 기준 API로 등록해야 합니다.");
        boolean active = request.active() == null || request.active();
        if (active) availability.ensureDateHasNoExistingBookings(id, request.holidayDate());
        return holidays.save(Holiday.create(id, request.holidayDate(), request.reason(), false, active));
    }

    @Transactional(readOnly = true)
    public List<Holiday> holidays(Long id, LocalDate from, LocalDate to) { return holidays.findBySellerIdAndHolidayDateBetweenOrderByHolidayDateAsc(id, from, to); }

    @Transactional
    public void deleteHoliday(Long id, Long holidayId) {
        Holiday holiday = holidays.findById(holidayId).orElseThrow(() -> new NotFoundException("휴무일을 찾을 수 없습니다."));
        if (!holiday.getSellerId().equals(id)) throw new BadRequestException("본인 휴무일만 삭제할 수 있습니다.");
        holidays.delete(holiday);
    }

    @Transactional
    public Holiday setHolidayActive(Long id, Long holidayId, boolean active) {
        availability.lockSeller(id);
        Holiday holiday = holidays.findById(holidayId).orElseThrow(() -> new NotFoundException("휴무일을 찾을 수 없습니다."));
        if (!holiday.getSellerId().equals(id)) throw new BadRequestException("본인 휴무일만 수정할 수 있습니다.");
        if (active && !holiday.isActive()) availability.ensureDateHasNoExistingBookings(id, holiday.getHolidayDate());
        holiday.update(null, active);
        return holiday;
    }

    @Transactional(readOnly = true)
    public List<RecurringHoliday> recurringHolidays(Long id) {
        return recurringHolidays.findBySellerIdOrderByDayOfWeekAsc(id);
    }

    @Transactional
    public RecurringHoliday saveRecurringHoliday(Long id, SellerManagementDtos.RegularHolidayRequest request) {
        availability.lockSeller(id);
        RecurringHoliday holiday = recurringHolidays.findBySellerIdAndDayOfWeek(id, (short) request.dayOfWeek()).orElse(null);
        boolean activates = holiday == null
                ? request.active() == null || request.active()
                : Boolean.TRUE.equals(request.active()) && !holiday.isActive();
        if (activates) availability.ensureWeekdaysHaveNoExistingBookings(id, Set.of((short) request.dayOfWeek()));
        if (holiday == null) {
            holiday = RecurringHoliday.create(id, (short) request.dayOfWeek(), request.reason(), request.active() == null || request.active());
        } else {
            holiday.update(request.reason(), request.active());
        }
        return recurringHolidays.save(holiday);
    }

    @Transactional
    public List<RecurringHoliday> replaceRecurringHolidays(Long id, AvailabilityDtos.RegularHolidaysBulkRequest request) {
        availability.lockSeller(id);
        Set<Short> desired = request.daysOfWeek().stream().map(Integer::shortValue).collect(java.util.stream.Collectors.toSet());
        List<RecurringHoliday> existing = recurringHolidays.findBySellerIdOrderByDayOfWeekAsc(id);
        Set<Short> newlyActivated = new HashSet<>(desired);
        existing.stream().filter(RecurringHoliday::isActive).map(RecurringHoliday::getDayOfWeek)
                .forEach(newlyActivated::remove);
        availability.ensureWeekdaysHaveNoExistingBookings(id, newlyActivated);
        for (RecurringHoliday holiday : existing) {
            if (desired.remove(holiday.getDayOfWeek())) {
                holiday.update(holiday.getReason(), true);
            } else {
                recurringHolidays.delete(holiday);
            }
        }
        for (Short day : desired) {
            recurringHolidays.save(RecurringHoliday.create(id, day, "정기 휴무", true));
        }
        return recurringHolidays.findBySellerIdOrderByDayOfWeekAsc(id);
    }

    @Transactional
    public void deleteRecurringHoliday(Long id, short dayOfWeek) {
        availability.lockSeller(id);
        RecurringHoliday holiday = recurringHolidays.findBySellerIdAndDayOfWeek(id, dayOfWeek)
                .orElseThrow(() -> new NotFoundException("정기휴무를 찾을 수 없습니다."));
        recurringHolidays.delete(holiday);
    }
}
