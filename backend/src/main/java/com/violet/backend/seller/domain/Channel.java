package com.violet.backend.seller.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "channel")
public class Channel {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "channel_id")
    private Long channelId;

    @Column(name = "seller_id", nullable = false)
    private Long sellerId;

    @Column(name = "channel_type", nullable = false)
    private String channelType;

    @Column(name = "channel_url", nullable = false)
    private String channelUrl;

    @Column(name = "channel_label")
    private String channelLabel;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    @Column(name = "is_representative", nullable = false)
    private boolean representative;

    @Column(name = "display_order", nullable = false)
    private Short displayOrder = 0;

    protected Channel() {}

    public static Channel create(Long sellerId, String type, String url, String label, short order,
                                 boolean active, boolean representative) {
        Channel channel = new Channel();
        channel.sellerId = sellerId;
        channel.channelType = type;
        channel.channelUrl = url;
        channel.channelLabel = label;
        channel.displayOrder = order;
        channel.active = active;
        channel.representative = representative;
        return channel;
    }

    public void update(String type, String url, String label, Short order, Boolean active, Boolean representative) {
        if (type != null) channelType = type;
        if (url != null) channelUrl = url;
        if (label != null) channelLabel = label;
        if (order != null) displayOrder = order;
        if (active != null) this.active = active;
        if (representative != null) this.representative = representative;
    }

    public void setRepresentative(boolean representative) {
        this.representative = representative;
    }

    public Long getChannelId() { return channelId; }
    public Long getSellerId() { return sellerId; }
    public String getChannelType() { return channelType; }
    public String getChannelUrl() { return channelUrl; }
    public String getChannelLabel() { return channelLabel; }
    public boolean isActive() { return active; }
    public boolean isRepresentative() { return representative; }
    public Short getDisplayOrder() { return displayOrder; }
}
