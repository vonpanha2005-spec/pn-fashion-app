package com.pnfashion.backend.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

public final class PricingUtils {

    public static final BigDecimal FREE_SHIPPING_THRESHOLD = new BigDecimal("30.00");
    public static final BigDecimal STANDARD_DELIVERY_FEE = new BigDecimal("1.50");
    public static final BigDecimal ZERO = new BigDecimal("0.00");

    private PricingUtils() {
    }

    /**
     * Delivery Fee Logic matching Figma Checkout ($24.00 subtotal -> $1.50 shipping = $25.50;
     * Free $0.00 when subtotal >= $30.00 or cart is empty).
     */
    public static BigDecimal calculateDeliveryFee(BigDecimal subtotal) {
        if (subtotal == null || subtotal.compareTo(BigDecimal.ZERO) <= 0) {
            return ZERO;
        }
        if (subtotal.compareTo(FREE_SHIPPING_THRESHOLD) >= 0) {
            return ZERO;
        }
        return STANDARD_DELIVERY_FEE;
    }

    public static BigDecimal calculateAmountToFreeShipping(BigDecimal subtotal) {
        if (subtotal == null || subtotal.compareTo(FREE_SHIPPING_THRESHOLD) >= 0) {
            return ZERO;
        }
        return FREE_SHIPPING_THRESHOLD.subtract(subtotal).setScale(2, RoundingMode.HALF_UP);
    }
}
