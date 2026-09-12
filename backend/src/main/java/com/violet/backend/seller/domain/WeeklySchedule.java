package com.violet.backend.seller.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.LocalTime;

@Entity
@Table(name = "seller_weekly_schedule")
public class WeeklySchedule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "weekly_schedule_id")
    private Long id;

    @Column(name = "seller_id", nullable = false)
    private Long sellerId;

    @Column(name = "day_of_week", nullable = false)
    private Short dayOfWeek;

    @Column(name = "start_time", nullable = false)
    private LocalTime startTime;

    @Column(name = "end_time", nullable = false)
    private LocalTime endTime;

    @Column(name = "end_next_day", nullable = false)
    private boolean endNextDay;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected WeeklySchedule() {}

    public static WeeklySchedule create(Long sellerId, short dayOfWeek, LocalTime startTime,
                                        LocalTime endTime, boolean endNextDay) {
        WeeklySchedule schedule = new WeeklySchedule();
        schedule.sellerId = sellerId;
        schedule.dayOfWeek = dayOfWeek;
        schedule.startTime = startTime;
        schedule.endTime = endTime;
        schedule.endNextDay = endNextDay;
        return schedule;
    }

    public static WeeklySchedule create(Long sellerId, short dayOfWeek, LocalTime startTime, LocalTime endTime) {
        return create(sellerId, dayOfWeek, startTime, endTime, false);
    }

    public Long getId() { return id; }
    public Long getSellerId() { return sellerId; }
    public Short getDayOfWeek() { return dayOfWeek; }
    public LocalTime getStartTime() { return startTime; }
    public LocalTime getEndTime() { return endTime; }
    public boolean isEndNextDay() { return endNextDay; }
    public boolean isActive() { return active; }

    public void update(LocalTime startTime, LocalTime endTime, boolean endNextDay) {
        this.startTime = startTime;
        this.endTime = endTime;
        this.endNextDay = endNextDay;
        this.active = true;
    }
}
