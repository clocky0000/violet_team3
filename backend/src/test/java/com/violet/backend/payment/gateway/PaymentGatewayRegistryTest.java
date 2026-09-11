package com.violet.backend.payment.gateway;

import com.violet.backend.config.PaymentProperties;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

class PaymentGatewayRegistryTest {
    @Test
    void selectsExplicitMockModeWithoutRequiringPoint3Configuration() {
        PaymentGateway mockGateway = gateway(PaymentProvider.MOCK);
        PaymentGateway point3Gateway = gateway(PaymentProvider.POINT3);
        PaymentGatewayRegistry registry = new PaymentGatewayRegistry(
                new PaymentProperties(PaymentProvider.MOCK), List.of(mockGateway, point3Gateway));

        assertThat(registry.activeGateway()).isSameAs(mockGateway);
        verify(point3Gateway, never()).validateConfiguration();
    }

    @Test
    void failsFastWhenSelectedPoint3ModeHasNoToken() {
        PaymentGateway mockGateway = gateway(PaymentProvider.MOCK);
        PaymentGateway point3Gateway = gateway(PaymentProvider.POINT3);
        doThrow(new PaymentGatewayException("POINT3_ACCESS_TOKEN_MISSING", "토큰 필요",
                new IllegalStateException("토큰 필요")))
                .when(point3Gateway).validateConfiguration();

        assertThatThrownBy(() -> new PaymentGatewayRegistry(
                new PaymentProperties(PaymentProvider.POINT3), List.of(mockGateway, point3Gateway)))
                .isInstanceOf(PaymentGatewayException.class)
                .hasMessage("토큰 필요");
    }

    @Test
    void routesExistingPaymentToItsStoredProviderInsteadOfCurrentMode() {
        PaymentGateway mockGateway = gateway(PaymentProvider.MOCK);
        PaymentGateway point3Gateway = gateway(PaymentProvider.POINT3);
        PaymentGatewayRegistry registry = new PaymentGatewayRegistry(
                new PaymentProperties(PaymentProvider.MOCK), List.of(mockGateway, point3Gateway));

        assertThat(registry.gateway(PaymentProvider.POINT3)).isSameAs(point3Gateway);
        verify(point3Gateway).validateConfiguration();
    }

    private PaymentGateway gateway(PaymentProvider provider) {
        PaymentGateway gateway = mock(PaymentGateway.class);
        when(gateway.provider()).thenReturn(provider);
        return gateway;
    }
}
