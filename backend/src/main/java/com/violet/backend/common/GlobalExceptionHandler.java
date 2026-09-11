package com.violet.backend.common;

import com.violet.backend.payment.gateway.PaymentGatewayException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.dao.DataIntegrityViolationException;

import java.time.LocalDateTime;
import java.util.stream.Collectors;

@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(NotFoundException.class)
    ResponseEntity<ApiError> notFound(NotFoundException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(ApiError.of(ex.getMessage()));
    }

    @ExceptionHandler(BadRequestException.class)
    ResponseEntity<ApiError> badRequest(BadRequestException ex) {
        return ResponseEntity.badRequest().body(ApiError.of(ex.getMessage()));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<ApiError> validation(MethodArgumentNotValidException ex) {
        String message = ex.getBindingResult().getFieldErrors().stream()
                .map(error -> error.getField() + ": " + error.getDefaultMessage())
                .collect(Collectors.joining(", "));
        return ResponseEntity.badRequest().body(ApiError.of(message));
    }

    @ExceptionHandler(DataIntegrityViolationException.class)
    ResponseEntity<ApiError> dataIntegrity(DataIntegrityViolationException ex) {
        return ResponseEntity.badRequest().body(ApiError.of("입력값이 데이터베이스 조건과 맞지 않습니다. 중복 값이나 필수 입력값을 확인해주세요."));
    }

    @ExceptionHandler(PaymentGatewayException.class)
    ResponseEntity<ApiError> paymentGateway(PaymentGatewayException ex) {
        HttpStatus status = ex.uncertain() ? HttpStatus.SERVICE_UNAVAILABLE : HttpStatus.BAD_GATEWAY;
        String message = ex.uncertain()
                ? "결제 제공자의 처리 결과를 확인할 수 없습니다. 잠시 후 결제 상태를 다시 확인해주세요."
                : "결제 제공자 요청에 실패했습니다. (" + ex.code() + ")";
        return ResponseEntity.status(status).body(ApiError.of(message));
    }

    public record ApiError(LocalDateTime timestamp, String message) {
        static ApiError of(String message) { return new ApiError(LocalDateTime.now(), message); }
    }
}
