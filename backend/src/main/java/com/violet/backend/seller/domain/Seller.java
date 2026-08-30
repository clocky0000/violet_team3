package com.violet.backend.seller.domain;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity @Table(name="seller")
public class Seller {
    @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="seller_id") private Long sellerId;
    @Column(name="phone_number", nullable=false, unique=true) private String phoneNumber;
    @Column(name="password_hash", nullable=false) private String passwordHash;
    @Column(name="display_name", nullable=false) private String displayName;
    @Column(name="profile_intro") private String profileIntro;
    @Column(name="profile_image_url") private String profileImageUrl;
    @Column(name="cancel_deadline_min", nullable=false) private Short cancelDeadlineMin=60;
    @Column(name="booking_notice") private String bookingNotice;
    @Column(name="cancel_policy") private String cancelPolicy;
    @Column(name="timezone", nullable=false) private String timezone="Asia/Seoul";
    @Column(name="kakao_channel_url") private String kakaoChannelUrl;
    @Column(name="public_slug", unique=true) private String publicSlug;
    @Column(name="created_at", nullable=false) private LocalDateTime createdAt;
    @Column(name="updated_at", nullable=false) private LocalDateTime updatedAt;
    protected Seller() {}
    public static Seller create(String phone, String passwordHash, String displayName) { Seller s=new Seller(); s.phoneNumber=phone; s.passwordHash=passwordHash; s.displayName=displayName; s.publicSlug="seller-"+java.util.UUID.randomUUID().toString().replace("-","").substring(0,12); s.createdAt=LocalDateTime.now(); s.updatedAt=s.createdAt; return s; }
    @PreUpdate void touch(){updatedAt=LocalDateTime.now();}
    public Long getSellerId(){return sellerId;} public String getPhoneNumber(){return phoneNumber;} public String getPasswordHash(){return passwordHash;} public String getDisplayName(){return displayName;} public String getProfileIntro(){return profileIntro;} public String getProfileImageUrl(){return profileImageUrl;} public Short getCancelDeadlineMin(){return cancelDeadlineMin;} public String getBookingNotice(){return bookingNotice;} public String getCancelPolicy(){return cancelPolicy;} public String getTimezone(){return timezone;} public String getKakaoChannelUrl(){return kakaoChannelUrl;} public String getPublicSlug(){return publicSlug;} public LocalDateTime getCreatedAt(){return createdAt;}
    public void updateProfile(String name,String intro,String image,String slug){if(name!=null&&!name.isBlank())displayName=name; profileIntro=intro; profileImageUrl=image; if(slug!=null&&!slug.isBlank())publicSlug=slug;}
    public void updatePolicy(String notice,String policy,Short deadline){bookingNotice=notice;cancelPolicy=policy;if(deadline!=null&&deadline>=0)cancelDeadlineMin=deadline;}
    public void updateKakaoChannel(String url){kakaoChannelUrl=url;}
    public void updatePhoneNumber(String phone){phoneNumber=phone;}
    public void updatePasswordHash(String hash){passwordHash=hash;}
    public void setCreatedAtForSeed(LocalDateTime value){createdAt=value;updatedAt=value;}
}
