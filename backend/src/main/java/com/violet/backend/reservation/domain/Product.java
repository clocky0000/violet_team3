package com.violet.backend.reservation.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "product")
public class Product {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "product_id")
    private Long productId;

    @Column(name = "seller_id", nullable = false)
    private Long sellerId;

    @Column(name = "product_type", nullable = false)
    private String productType;

    @Column(nullable = false)
    private String name;

    @Column(name = "duration_min")
    private Short durationMin;

    @Column(name = "unit_price", nullable = false)
    private Integer unitPrice;

    @Column(name = "description") private String description;
    @Column(name = "display_order", nullable = false) private Short displayOrder;
    @Column(name = "max_question_count") private Short maxQuestionCount;
    @Column(name = "question_price") private Integer questionPrice;
    @Column(name = "is_active", nullable = false) private boolean active = true;
    @Column(name = "subject_enabled", nullable = false) private boolean subjectEnabled = false;
    @Column(name = "current_situation_enabled", nullable = false) private boolean currentSituationEnabled = false;
    @Column(name = "created_at", nullable = false) private java.time.LocalDateTime createdAt;
    @Column(name = "updated_at", nullable = false) private java.time.LocalDateTime updatedAt;

    protected Product() {
    }

    public static Product create(Long sellerId,String type,String name,Integer unitPrice,Short duration,String description,Short maxQuestions){Product p=new Product();p.sellerId=sellerId;p.productType=type;p.name=name;p.unitPrice=unitPrice;p.durationMin=duration;p.description=description;p.maxQuestionCount=maxQuestions;p.questionPrice=unitPrice;p.displayOrder=0;p.active=true;p.createdAt=java.time.LocalDateTime.now();p.updatedAt=p.createdAt;return p;}
    public void update(String type,String name,Integer price,Short duration,String description,Short maxQuestions,Boolean active){if(type!=null)productType=type;if(name!=null) this.name=name;if(price!=null){unitPrice=price;questionPrice=price;}if(duration!=null)durationMin=duration;if(description!=null)this.description=description;if(maxQuestions!=null)maxQuestionCount=maxQuestions;if(active!=null)this.active=active;updatedAt=java.time.LocalDateTime.now();}
    public void updatePreQuestionSettings(Boolean subjectEnabled, Boolean currentSituationEnabled){if(subjectEnabled!=null)this.subjectEnabled=subjectEnabled;if(currentSituationEnabled!=null)this.currentSituationEnabled=currentSituationEnabled;updatedAt=java.time.LocalDateTime.now();}

    public Long getProductId() { return productId; }
    public Long getSellerId() { return sellerId; }
    public String getProductType() { return productType; }
    public String getName() { return name; }
    public Short getDurationMin() { return durationMin; }
    public Integer getUnitPrice() { return unitPrice; }
    public String getDescription(){return description;} public Short getDisplayOrder(){return displayOrder;} public Short getMaxQuestionCount(){return maxQuestionCount;} public Integer getQuestionPrice(){return questionPrice==null?unitPrice:questionPrice;} public boolean isActive(){return active;} public boolean isSubjectEnabled(){return subjectEnabled;} public boolean isCurrentSituationEnabled(){return currentSituationEnabled;}
}
