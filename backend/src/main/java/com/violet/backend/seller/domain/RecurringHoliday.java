package com.violet.backend.seller.domain;

import jakarta.persistence.*;

@Entity
@Table(name = "seller_recurring_holiday")
public class RecurringHoliday {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "recurring_holiday_id")
    private Long id;

    @Column(name = "seller_id", nullable = false)
    private Long sellerId;

    @Column(name = "day_of_week", nullable = false)
    private Short dayOfWeek;

    @Column(length = 200)
    private String reason;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected RecurringHoliday() {}

    public static RecurringHoliday create(Long sellerId, short dayOfWeek, String reason, boolean active) {
        RecurringHoliday holiday = new RecurringHoliday();
        holiday.sellerId = sellerId;
        holiday.dayOfWeek = dayOfWeek;
        holiday.reason = reason;
        holiday.active = active;
        return holiday;
    }

    public Long getId() { return id; }
    public Long getSellerId() { return sellerId; }
    public Short getDayOfWeek() { return dayOfWeek; }
    public String getReason() { return reason; }
    public boolean isActive() { return active; }
    public void update(String reason, Boolean active) {
        if (reason != null) this.reason = reason;
        if (active != null) this.active = active;
    }
}
