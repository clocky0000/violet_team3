package com.violet.backend.reservation.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "product_topic")
public class ProductTopic {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "product_topic_id")
    private Long id;

    @Column(name = "product_id", nullable = false)
    private Long productId;

    @Column(name = "topic_code", nullable = false, length = 50)
    private String topicCode;

    @Column(nullable = false, length = 100)
    private String label;

    @Column(name = "display_order", nullable = false)
    private Short displayOrder = 0;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected ProductTopic() {}

    public static ProductTopic create(Long productId, String code, String label, short order, boolean active) {
        ProductTopic topic = new ProductTopic();
        topic.productId = productId;
        topic.topicCode = code;
        topic.label = label;
        topic.displayOrder = order;
        topic.active = active;
        return topic;
    }

    public Long getId() { return id; }
    public Long getProductId() { return productId; }
    public String getTopicCode() { return topicCode; }
    public String getLabel() { return label; }
    public Short getDisplayOrder() { return displayOrder; }
    public boolean isActive() { return active; }
}
