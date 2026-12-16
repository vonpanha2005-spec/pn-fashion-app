package com.pnfashion.backend.service;

import com.pnfashion.backend.dto.OrderItemDto;
import com.pnfashion.backend.dto.OrderResponse;
import com.pnfashion.backend.entity.CartItem;
import com.pnfashion.backend.entity.Order;
import com.pnfashion.backend.entity.OrderItem;
import com.pnfashion.backend.entity.User;
import com.pnfashion.backend.exception.BadRequestException;
import com.pnfashion.backend.exception.ResourceNotFoundException;
import com.pnfashion.backend.repository.CartItemRepository;
import com.pnfashion.backend.repository.OrderRepository;
import com.pnfashion.backend.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;

@Service
@Transactional
public class OrderService {

    private final OrderRepository orderRepository;
    private final CartItemRepository cartItemRepository;
    private final UserRepository userRepository;

    public OrderService(
        OrderRepository orderRepository,
        CartItemRepository cartItemRepository,
        UserRepository userRepository
    ) {
        this.orderRepository = orderRepository;
        this.cartItemRepository = cartItemRepository;
        this.userRepository = userRepository;
    }

    public OrderResponse checkout(Long userId) {
        User user = userRepository.findById(userId)
            .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + userId));

        List<CartItem> cartItems = cartItemRepository.findByUserIdOrderByIdAsc(userId);
        if (cartItems.isEmpty()) {
            throw new BadRequestException("Cart is empty. Add items before checking out.");
        }

        Order order = new Order();
        order.setUser(user);
        order.setOrderCode("#PN2026" + ThreadLocalRandom.current().nextInt(1000, 10000));
        order.setStatus("Pending");

        BigDecimal subtotal = PricingUtils.ZERO;
        for (CartItem cartItem : cartItems) {
            BigDecimal unitPrice = cartItem.getProduct().getPrice();
            BigDecimal lineTotal = unitPrice.multiply(BigDecimal.valueOf(cartItem.getQuantity()));
            subtotal = subtotal.add(lineTotal);

            OrderItem orderItem = new OrderItem(
                cartItem.getProduct(),
                cartItem.getSelectedSize(),
                cartItem.getSelectedColor(),
                cartItem.getQuantity(),
                unitPrice
            );
            order.addItem(orderItem);
        }

        subtotal = subtotal.setScale(2, RoundingMode.HALF_UP);
        BigDecimal deliveryFee = PricingUtils.calculateDeliveryFee(subtotal);
        BigDecimal totalAmount = subtotal.add(deliveryFee).setScale(2, RoundingMode.HALF_UP);

        order.setSubtotal(subtotal);
        order.setDeliveryFee(deliveryFee);
        order.setTotalAmount(totalAmount);

        Order savedOrder = orderRepository.save(order);
        cartItemRepository.deleteByUserId(userId);

        return toOrderResponse(savedOrder);
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getOrdersByUser(Long userId) {
        if (!userRepository.existsById(userId)) {
            throw new ResourceNotFoundException("User not found with id: " + userId);
        }
        return orderRepository.findByUserIdOrderByCreatedAtDesc(userId).stream()
            .map(this::toOrderResponse)
            .toList();
    }

    @Transactional(readOnly = true)
    public List<OrderResponse> getAllOrders() {
        return orderRepository.findAll().stream()
            .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
            .map(this::toOrderResponse)
            .toList();
    }

    public OrderResponse updateOrderStatus(Long orderId, String status) {
        Order order = orderRepository.findById(orderId)
            .orElseThrow(() -> new ResourceNotFoundException("Order not found with id: " + orderId));
        if (status == null || status.isBlank()) {
            throw new BadRequestException("Status is required");
        }
        order.setStatus(status.trim());
        return toOrderResponse(orderRepository.save(order));
    }

    private OrderResponse toOrderResponse(Order order) {
        List<OrderItemDto> itemDtos = order.getItems().stream()
            .map(item -> {
                BigDecimal lineTotal = item.getUnitPrice()
                    .multiply(BigDecimal.valueOf(item.getQuantity()))
                    .setScale(2, RoundingMode.HALF_UP);
                return new OrderItemDto(
                    item.getId(),
                    item.getProduct().getId(),
                    item.getProduct().getName(),
                    item.getProduct().getImageUrl(),
                    item.getSelectedSize(),
                    item.getSelectedColor(),
                    item.getQuantity(),
                    item.getUnitPrice(),
                    lineTotal
                );
            })
            .toList();

        int itemsCount = itemDtos.stream().mapToInt(OrderItemDto::quantity).sum();

        return new OrderResponse(
            order.getId(),
            order.getOrderCode(),
            order.getUser().getId(),
            order.getSubtotal(),
            order.getDeliveryFee(),
            order.getTotalAmount(),
            order.getStatus(),
            order.getCreatedAt(),
            itemsCount,
            itemDtos
        );
    }
}
