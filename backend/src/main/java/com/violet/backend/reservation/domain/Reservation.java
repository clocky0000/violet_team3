package com.violet.backend.reservation.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import com.fasterxml.jackson.databind.JsonNode;

import java.time.LocalDateTime;

@Entity
@Table(name = "reservation")
public class Reservation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "reservation_id")
    private Long reservationId;

    @Column(name = "customer_id", nullable = false)
    private Long customerId;

    @Column(name = "seller_id", nullable = false)
    private Long sellerId;

    @Column(name = "product_id")
    private Long productId;
    @Column(name="product_option_id") private Long productOptionId;

    @Column(name = "question_count")
    private Short questionCount;

    @Column(name="order_code", nullable=false, unique=true) private String orderCode;
    @Column(name="customer_name", nullable=false) private String customerName;
    @Column(name="contact_method", nullable=false) private String contactMethod;
    @Column(name="contact_value", nullable=false) private String contactValue;
    @Column(name="notify_phone", nullable=false) private String notifyPhone;
    @Column(name="reserved_date", nullable=false) private java.time.LocalDate reservedDate;
    @Column(name="reserved_time") private java.time.LocalTime reservedTime;
    @Column(name="duration_min") private Short durationMin;
    @Column(name="question_contents", columnDefinition="jsonb") @JdbcTypeCode(SqlTypes.JSON) private JsonNode questionContents;
    @Column(name="topic_code") private String topicCode;
    @Column(name="topic_other") private String topicOther;
    @Column(name="current_situation", columnDefinition="TEXT") private String currentSituation;
    @Column(name="agreed_terms", nullable=false) private boolean agreedTerms;
    @Column(name="agreed_privacy", nullable=false) private boolean agreedPrivacy;
    @Column(name="requested_at", nullable=false) private java.time.LocalDateTime requestedAt;
    @Column(name="approved_at") private java.time.LocalDateTime approvedAt;
    @Column(name="completed_at") private java.time.LocalDateTime completedAt;
    @Column(name="access_token_hash") private String accessTokenHash;
    @Column(name="access_token_created_at") private java.time.LocalDateTime accessTokenCreatedAt;
    @Column(name="pre_question_answers", columnDefinition="jsonb") @JdbcTypeCode(SqlTypes.JSON) private JsonNode preQuestionAnswers;
    @Column(name="customer_memo", columnDefinition="TEXT") private String customerMemo;

    @Column(name="product_type_snapshot", length=10) private String productTypeSnapshot;
    @Column(name="product_name_snapshot", length=100) private String productNameSnapshot;
    @Column(name="product_option_description_snapshot", length=500) private String productOptionDescriptionSnapshot;
    @Column(name="price_snapshot") private Integer priceSnapshot;
    @Column(name="payment_expires_at") private LocalDateTime paymentExpiresAt;

    @Column(nullable = false, length = 10)
    private String status;

    @Column(name = "rejected_reason", length = 500)
    private String rejectedReason;

    @Column(name = "rejection_reason_code", length = 40)
    private String rejectionReasonCode;

    @Column(name = "rejection_message", length = 500)
    private String rejectionMessage;

    @Column(name = "rejected_at")
    private LocalDateTime rejectedAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    protected Reservation() {
    }

    @PreUpdate
    void updateTimestamp() {
        updatedAt = LocalDateTime.now();
    }

    public Long getReservationId() { return reservationId; }
    public Long getSellerId() { return sellerId; }
    public Long getCustomerId(){return customerId;} public Long getProductOptionId(){return productOptionId;} public String getOrderCode(){return orderCode;} public String getCustomerName(){return customerName;} public String getContactMethod(){return contactMethod;} public String getContactValue(){return contactValue;} public String getNotifyPhone(){return notifyPhone;} public java.time.LocalDate getReservedDate(){return reservedDate;} public java.time.LocalTime getReservedTime(){return reservedTime;} public Short getDurationMin(){return durationMin;} public JsonNode getQuestionContents(){return questionContents;} public String getTopicCode(){return topicCode;} public String getTopicOther(){return topicOther;} public String getCurrentSituation(){return currentSituation;} public boolean isAgreedTerms(){return agreedTerms;} public boolean isAgreedPrivacy(){return agreedPrivacy;} public java.time.LocalDateTime getRequestedAt(){return requestedAt;} public java.time.LocalDateTime getApprovedAt(){return approvedAt;} public java.time.LocalDateTime getCompletedAt(){return completedAt;} public String getAccessTokenHash(){return accessTokenHash;} public java.time.LocalDateTime getAccessTokenCreatedAt(){return accessTokenCreatedAt;} public JsonNode getPreQuestionAnswers(){return preQuestionAnswers;} public String getCustomerMemo(){return customerMemo;} public String getProductTypeSnapshot(){return productTypeSnapshot;} public String getProductNameSnapshot(){return productNameSnapshot;} public String getProductOptionDescriptionSnapshot(){return productOptionDescriptionSnapshot;} public Integer getPriceSnapshot(){return priceSnapshot;} public LocalDateTime getPaymentExpiresAt(){return paymentExpiresAt;}
    public Long getProductId() { return productId; }
    public Short getQuestionCount() { return questionCount; }
    public String getStatus() { return status; }
    public String getRejectedReason() { return rejectedReason; }
    public String getRejectionReasonCode() { return rejectionReasonCode; }
    public String getRejectionMessage() { return rejectionMessage; }
    public LocalDateTime getRejectedAt() { return rejectedAt; }

    public void reject(String reason) {
        reject("LEGACY", reason, reason);
    }

    public void reject(String reasonCode, String message, String finalReason) {
        this.status = "거절";
        this.rejectionReasonCode = reasonCode;
        this.rejectionMessage = message;
        this.rejectedReason = finalReason;
        this.rejectedAt = LocalDateTime.now();
    }

    public static Reservation create(Long customerId,Long sellerId,Long productId,Long optionId,String orderCode,String name,String contactMethod,String contactValue,String notifyPhone,java.time.LocalDate date,java.time.LocalTime time,Short duration,Short questionCount,JsonNode contents,String topic,String topicOther,String situation,JsonNode preAnswers,String memo){
        Reservation r=new Reservation();r.customerId=customerId;r.sellerId=sellerId;r.productId=productId;r.productOptionId=optionId;r.orderCode=orderCode;r.customerName=name;r.contactMethod=contactMethod;r.contactValue=contactValue;r.notifyPhone=notifyPhone;r.reservedDate=date;r.reservedTime=time;r.durationMin=duration;r.questionCount=questionCount;r.questionContents=contents;r.topicCode=topic;r.topicOther=topicOther;r.currentSituation=situation;r.preQuestionAnswers=preAnswers;r.customerMemo=memo;r.agreedTerms=true;r.agreedPrivacy=true;r.status="결제대기";r.requestedAt=java.time.LocalDateTime.now();r.updatedAt=r.requestedAt;return r;
    }
    public void setAccessTokenHash(String hash){accessTokenHash=hash;accessTokenCreatedAt=java.time.LocalDateTime.now();}
    public void applySnapshot(String productType, String productName, String optionDescription, int price, LocalDateTime paymentExpiresAt){this.productTypeSnapshot=productType;this.productNameSnapshot=productName;this.productOptionDescriptionSnapshot=optionDescription;this.priceSnapshot=price;this.paymentExpiresAt=paymentExpiresAt;}
    public boolean isPaymentExpired(LocalDateTime now){return "결제대기".equals(status) && paymentExpiresAt != null && !paymentExpiresAt.isAfter(now);}
    public void renewPaymentDeadline(LocalDateTime paymentExpiresAt){this.paymentExpiresAt=paymentExpiresAt;}
    public void detachProduct(){this.productId=null;this.productOptionId=null;}
    public void paymentCompleted(){if("결제대기".equals(status))status="승인대기";}
    public void approve(){if(!"승인대기".equals(status))throw new IllegalStateException("승인대기 상태가 아닙니다.");status="예약확정";approvedAt=java.time.LocalDateTime.now();}
    public void complete(){if(!"예약확정".equals(status))throw new IllegalStateException("예약확정 상태가 아닙니다.");status="진행완료";completedAt=java.time.LocalDateTime.now();}
    public void cancel(String reason){status="고객취소";cancelReason=reason;}
    public void changeSchedule(java.time.LocalDate date,java.time.LocalTime time){reservedDate=date;reservedTime=time;}
    public void updateDetails(Long productId, Long productOptionId, String name, String contactMethod, String contactValue, String notifyPhone, java.time.LocalDate date, java.time.LocalTime time, Short duration, Short questionCount, JsonNode contents, String topic, String topicOther, String situation, JsonNode preAnswers, String memo){this.productId=productId;this.productOptionId=productOptionId;this.customerName=name;this.contactMethod=contactMethod;this.contactValue=contactValue;this.notifyPhone=notifyPhone;this.reservedDate=date;this.reservedTime=time;this.durationMin=duration;this.questionCount=questionCount;this.questionContents=contents;this.topicCode=topic;this.topicOther=topicOther;this.currentSituation=situation;this.preQuestionAnswers=preAnswers;this.customerMemo=memo;}
    @Column(name="cancel_reason", length=500) private String cancelReason;
    public String getCancelReason(){return cancelReason;}
}
