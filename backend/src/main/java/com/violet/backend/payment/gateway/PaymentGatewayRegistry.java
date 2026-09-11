package com.violet.backend.payment.gateway;

import com.violet.backend.config.PaymentProperties;
import org.springframework.stereotype.Component;

import java.util.EnumMap;
import java.util.List;
import java.util.Map;

@Component
public class PaymentGatewayRegistry {
    private final PaymentProperties properties;
    private final Map<PaymentProvider, PaymentGateway> gateways = new EnumMap<>(PaymentProvider.class);

    public PaymentGatewayRegistry(PaymentProperties properties, List<PaymentGateway> implementations) {
        this.properties = properties;
        for (PaymentGateway gateway : implementations) {
            if (gateways.put(gateway.provider(), gateway) != null) {
                throw new IllegalStateException("결제 제공자 구현이 중복되었습니다: " + gateway.provider());
            }
        }
        gateway(properties.mode());
    }

    public PaymentGateway activeGateway() {
        return gateway(properties.mode());
    }

    public PaymentGateway gateway(PaymentProvider provider) {
        PaymentGateway gateway = gateways.get(provider);
        if (gateway == null) throw new IllegalStateException("결제 제공자 구현을 찾을 수 없습니다: " + provider);
        gateway.validateConfiguration();
        return gateway;
    }
}
