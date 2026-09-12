package com.violet.backend.seller;

import com.violet.backend.common.BadRequestException;
import com.violet.backend.reservation.AvailabilityService;
import com.violet.backend.reservation.domain.Product;
import com.violet.backend.reservation.domain.Reservation;
import com.violet.backend.reservation.repository.ProductOptionRepository;
import com.violet.backend.reservation.repository.ProductQuestionRepository;
import com.violet.backend.reservation.repository.ProductRepository;
import com.violet.backend.reservation.repository.ProductTopicRepository;
import com.violet.backend.reservation.repository.ReservationRepository;
import com.violet.backend.seller.repository.ChannelRepository;
import com.violet.backend.seller.repository.HolidayRepository;
import com.violet.backend.seller.repository.NoticeRepository;
import com.violet.backend.seller.repository.RecurringHolidayRepository;
import com.violet.backend.seller.repository.SellerRepository;
import com.violet.backend.seller.repository.SellerTagRepository;
import com.violet.backend.seller.repository.WeeklyScheduleRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class SellerManagementServiceProductDeletionTest {
    private static final long SELLER_ID = 7L;
    private static final long PRODUCT_ID = 44L;

    private ProductRepository products;
    private ReservationRepository reservations;
    private SellerManagementService service;
    private Product product;

    @BeforeEach
    void setUp() {
        products = mock(ProductRepository.class);
        reservations = mock(ReservationRepository.class);
        AvailabilityService availability = mock(AvailabilityService.class);
        service = new SellerManagementService(
                mock(SellerRepository.class), mock(SellerTagRepository.class), mock(ChannelRepository.class),
                mock(NoticeRepository.class), products, mock(ProductOptionRepository.class),
                mock(ProductQuestionRepository.class), mock(ProductTopicRepository.class),
                mock(WeeklyScheduleRepository.class), mock(HolidayRepository.class),
                mock(RecurringHolidayRepository.class), mock(ProfileImageStorageService.class),
                availability, reservations);
        product = mock(Product.class);
        when(product.getSellerId()).thenReturn(SELLER_ID);
        when(products.findById(PRODUCT_ID)).thenReturn(Optional.of(product));
    }

    @Test
    void deletesProductAfterDetachingCancelledReservation() {
        Reservation cancelled = terminalReservation("고객취소");
        when(reservations.findByProductIdForUpdate(PRODUCT_ID)).thenReturn(List.of(cancelled));

        service.deleteProduct(SELLER_ID, PRODUCT_ID);

        verify(cancelled).detachProduct();
        verify(reservations).flush();
        verify(products).delete(product);
        verify(products).flush();
    }

    @Test
    void deletesProductAfterDetachingExpiredPaymentReservation() {
        Reservation expired = terminalReservation("결제대기");
        when(expired.isPaymentExpired(any(LocalDateTime.class))).thenReturn(true);
        when(reservations.findByProductIdForUpdate(PRODUCT_ID)).thenReturn(List.of(expired));

        service.deleteProduct(SELLER_ID, PRODUCT_ID);

        verify(expired).detachProduct();
        verify(products).delete(product);
    }

    @Test
    void blocksProductDeletionWhilePaymentReservationIsStillActive() {
        Reservation pending = terminalReservation("결제대기");
        when(pending.isPaymentExpired(any(LocalDateTime.class))).thenReturn(false);
        when(reservations.findByProductIdForUpdate(PRODUCT_ID)).thenReturn(List.of(pending));

        assertThatThrownBy(() -> service.deleteProduct(SELLER_ID, PRODUCT_ID))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("진행 중인 예약");

        verify(pending, never()).detachProduct();
        verify(products, never()).delete(any());
    }

    @Test
    void blocksDeletionWhenHistoricalSnapshotIsIncomplete() {
        Reservation cancelled = mock(Reservation.class);
        when(cancelled.getStatus()).thenReturn("고객취소");
        when(cancelled.getProductTypeSnapshot()).thenReturn("시간제");
        when(cancelled.getProductNameSnapshot()).thenReturn(null);
        when(cancelled.getPriceSnapshot()).thenReturn(15000);
        when(reservations.findByProductIdForUpdate(PRODUCT_ID)).thenReturn(List.of(cancelled));

        assertThatThrownBy(() -> service.deleteProduct(SELLER_ID, PRODUCT_ID))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("상품 정보 보존");

        verify(products, never()).delete(any());
    }

    private Reservation terminalReservation(String status) {
        Reservation reservation = mock(Reservation.class);
        when(reservation.getStatus()).thenReturn(status);
        when(reservation.getProductTypeSnapshot()).thenReturn("시간제");
        when(reservation.getProductNameSnapshot()).thenReturn("삭제 대상 상품");
        when(reservation.getPriceSnapshot()).thenReturn(15000);
        return reservation;
    }
}
