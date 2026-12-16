package com.pnfashion.backend.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "promotions")
public class Promotion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 160)
    private String title;

    @Column(length = 300)
    private String subtitle;

    @Column(nullable = false, unique = true, length = 40)
    private String code;

    @Column(name = "discount_percent", nullable = false)
    private Integer discountPercent = 10;

    @Column(name = "banner_image_url", length = 500)
    private String bannerImageUrl;

    @Column(nullable = false)
    private Boolean active = true;

    public Promotion() {
    }

    public Promotion(String title, String subtitle, String code, Integer discountPercent, String bannerImageUrl, Boolean active) {
        this.title = title;
        this.subtitle = subtitle;
        this.code = code;
        this.discountPercent = discountPercent;
        this.bannerImageUrl = bannerImageUrl;
        this.active = active;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSubtitle() { return subtitle; }
    public void setSubtitle(String subtitle) { this.subtitle = subtitle; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public Integer getDiscountPercent() { return discountPercent; }
    public void setDiscountPercent(Integer discountPercent) { this.discountPercent = discountPercent; }

    public String getBannerImageUrl() { return bannerImageUrl; }
    public void setBannerImageUrl(String bannerImageUrl) { this.bannerImageUrl = bannerImageUrl; }

    public Boolean getActive() { return active; }
    public void setActive(Boolean active) { this.active = active; }
}
