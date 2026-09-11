package com.violet.backend.payment.gateway;

public class PaymentGatewayException extends RuntimeException {
    private final int httpStatus;
    private final String code;

    public PaymentGatewayException(int httpStatus, String code, String message) {
        super(message);
        this.httpStatus = httpStatus;
        this.code = code;
    }

    public PaymentGatewayException(String code, String message, Throwable cause) {
        super(message, cause);
        this.httpStatus = 0;
        this.code = code;
    }

    public int httpStatus() { return httpStatus; }
    public String code() { return code; }

    public boolean uncertain() {
        return httpStatus == 0 || httpStatus == 408 || httpStatus == 425 || httpStatus == 429 || httpStatus >= 500
                || "REFUND_TEMPORARY_UNAVAILABLE".equals(code)
                || "TEMPORARY_UNAVAILABLE".equals(code)
                || "REFUND_DUPLICATE_REQUEST".equals(code)
                || "DUPLICATE_REQUEST".equals(code)
                || "REFUND_ACTIVE_REQUEST_EXISTS".equals(code)
                || "ACTIVE_REQUEST_EXISTS".equals(code);
    }
}
