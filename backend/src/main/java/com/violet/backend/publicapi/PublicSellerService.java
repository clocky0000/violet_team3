package com.violet.backend.publicapi;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.common.NotFoundException;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.ProductOption;
import com.violet.backend.reservation.domain.ProductTopic;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductQuestionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ProductTopicRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.domain.Holiday;
import com.violet.backend.seller.domain.RecurringHoliday;
import com.violet.backend.seller.domain.Seller;
import com.violet.backend.seller.domain.SellerTag;
import com.violet.backend.seller.domain.WeeklySchedule;
import com.violet.backend.seller.repository.ChannelRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.NoticeRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.SellerTagRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
public class PublicSellerService {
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
    private final ReservationRepository reservations;

    public PublicSellerService(SellerRepository sellers, SellerTagRepository tags, ChannelRepository channels,
                               NoticeRepository notices, ProductRepository products, ProductOptionRepository options,
                               ProductQuestionRepository questions, ProductTopicRepository topics, WeeklyScheduleRepository schedules,
                               HolidayRepository holidays, RecurringHolidayRepository recurringHolidays, ReservationRepository reservations) {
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
        this.reservations = reservations;
    }

    @Transactional(readOnly = true)
    public PublicDtos.SellerPage page(String key) {
        Seller seller = resolve(key);
        List<PublicDtos.Product> productViews = products.findBySellerIdOrderByDisplayOrderAsc(seller.getSellerId()).stream()
                .filter(Product::isActive)
                .map(product -> {
                    List<PublicDtos.Topic> topicViews = new ArrayList<>(topics.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId()).stream()
                            .map(topic -> new PublicDtos.Topic(topic.getId(), topic.getTopicCode(), topic.getLabel(), topic.getDisplayOrder())).toList());
                    if (product.isSubjectEnabled() && topicViews.stream().noneMatch(topic -> "기타".equals(topic.code()))) {
                        topicViews.add(new PublicDtos.Topic(null, "기타", "기타", (short) topicViews.size()));
                    }
                    return new PublicDtos.Product(
                            product.getProductId(), product.getProductType(), product.getName(), product.getUnitPrice(),
                            product.getDurationMin(), product.getDescription(), product.getMaxQuestionCount(), product.isSubjectEnabled(), product.isCurrentSituationEnabled(),
                            options.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId()).stream()
                                    .map(option -> new PublicDtos.TimeOption(option.getId(), option.getDurationMin(), option.getUnitPrice(), option.getDescription())).toList(),
                            questions.findByProductIdAndActiveTrueOrderByDisplayOrderAsc(product.getProductId()).stream()
                                    .map(question -> new PublicDtos.Question(question.getId(), question.getQuestionText(), question.isRequired(), question.getDisplayOrder())).toList(),
                            topicViews);
                })
                .toList();
        return new PublicDtos.SellerPage(
                seller.getSellerId(), seller.getPublicSlug(), seller.getDisplayName(), seller.getProfileIntro(), seller.getProfileImageUrl(),
                seller.getBookingNotice(), seller.getCancelPolicy(), seller.getKakaoChannelUrl(),
                tags.findBySellerIdOrderByDisplayOrderAsc(seller.getSellerId()).stream().map(SellerTag::getLabel).toList(),
                channels.findBySellerIdAndActiveTrueOrderByDisplayOrderAsc(seller.getSellerId()).stream().map(channel -> new PublicDtos.Channel(channel.getChannelType(), channel.getChannelLabel(), channel.getChannelUrl(), channel.isRepresentative())).toList(),
                notices.findBySellerIdOrderByUpdatedAtDesc(seller.getSellerId()).stream().map(notice -> new PublicDtos.Notice(notice.getNoticeId(), notice.getNoticeType(), notice.getTitle(), notice.getContent())).toList(),
                productViews);
    }

    @Transactional(readOnly = true)
    public List<PublicDtos.Slot> slots(String key, Long productId, Long optionId, LocalDate date) {
        Seller seller = resolve(key);
        Product product = products.findById(productId).orElseThrow(() -> new NotFoundException("상품을 찾을 수 없습니다."));
        if (!product.getSellerId().equals(seller.getSellerId())) throw new BadRequestException("상품과 셀러가 일치하지 않습니다.");
        if (!product.isActive()) throw new BadRequestException("현재 판매 중지된 상품입니다.");
        if (holidays.existsBySellerIdAndHolidayDateAndActiveTrue(seller.getSellerId(), date)
                || recurringHolidays.findBySellerIdAndActiveTrueOrderByDayOfWeekAsc(seller.getSellerId()).stream()
                .anyMatch(holiday -> holiday.getDayOfWeek() == (short) date.getDayOfWeek().getValue())) return List.of();
        short duration = optionId == null
                ? (product.getDurationMin() == null ? 30 : product.getDurationMin())
                : options.findById(optionId).filter(option -> option.getProductId().equals(productId) && option.isActive())
                    .map(ProductOption::getDurationMin).orElseThrow(() -> new BadRequestException("시간 옵션을 찾을 수 없습니다."));
        List<WeeklySchedule> weekly = schedules.findBySellerIdAndActiveTrueOrderByDayOfWeekAscStartTimeAsc(seller.getSellerId()).stream()
                .filter(schedule -> schedule.getDayOfWeek() == (short) date.getDayOfWeek().getValue()).toList();
        List<Reservation> booked = reservations.findBySellerIdAndReservedDateBetweenOrderByReservedDateAscReservedTimeAsc(seller.getSellerId(), date, date).stream()
                .filter(reservation -> List.of("결제대기", "승인대기", "예약확정").contains(reservation.getStatus()) && reservation.getReservedTime() != null).toList();
        List<PublicDtos.Slot> result = new ArrayList<>();
        for (WeeklySchedule schedule : weekly) {
            for (LocalTime time = schedule.getStartTime(); !time.plusMinutes(duration).isAfter(schedule.getEndTime()); time = time.plusMinutes(15)) {
                LocalTime slotStart = time;
                LocalTime end = slotStart.plusMinutes(duration);
                boolean available = booked.stream().noneMatch(reservation -> slotStart.isBefore(reservation.getReservedTime().plusMinutes(reservation.getDurationMin())) && reservation.getReservedTime().isBefore(end));
                result.add(new PublicDtos.Slot(date, slotStart, end, duration, available, available ? null : "이미 예약된 시간"));
            }
        }
        return result;
    }

    private Seller resolve(String key) {
        return key.matches("\\d+")
                ? sellers.findById(Long.valueOf(key)).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."))
                : sellers.findByPublicSlug(key).orElseThrow(() -> new NotFoundException("셀러를 찾을 수 없습니다."));
    }
}
