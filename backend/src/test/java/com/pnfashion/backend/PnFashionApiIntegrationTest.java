package com.pnfashion.backend;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PnFashionApiIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void categoriesAndProductsSeededAndFilterable() throws Exception {
        mockMvc.perform(get("/api/categories"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(12)))
            .andExpect(jsonPath("$[0].nameKh", is("T-Shirts")));

        mockMvc.perform(get("/api/products"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(greaterThanOrEqualTo(21))))
            .andExpect(jsonPath("$[0].name", is("T-Shirt Los Angeles")))
            .andExpect(jsonPath("$[0].price", is(8.0)));

        mockMvc.perform(get("/api/products").param("q", "Brooklyn"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$", hasSize(1)))
            .andExpect(jsonPath("$[0].name", is("Hoodie Brooklyn")));
    }

    @Test
    void wishlistToggleWorks() throws Exception {
        mockMvc.perform(post("/api/wishlist")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"userId\": 1, \"productId\": 3}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.wishlisted", is(true)));

        mockMvc.perform(post("/api/wishlist")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"userId\": 1, \"productId\": 3}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.wishlisted", is(false)));
    }

    @Test
    void cartDeliveryFeeAndCheckoutFlow() throws Exception {
        // Initial cart has Los Angeles ($8.00) + Brooklyn ($16.00) = $24.00 -> $1.50 shipping = $25.50
        mockMvc.perform(get("/api/cart").param("userId", "1"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subtotal", is(24.0)))
            .andExpect(jsonPath("$.deliveryFee", is(1.5)))
            .andExpect(jsonPath("$.totalAmount", is(25.5)));

        // Add another Brooklyn ($16.00) -> subtotal $40.00 >= $30.00 -> free shipping ($0.00)
        mockMvc.perform(post("/api/cart")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"userId\": 1, \"productId\": 2, \"selectedSize\": \"M\", \"selectedColor\": \"Black\", \"quantity\": 1}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subtotal", is(40.0)))
            .andExpect(jsonPath("$.deliveryFee", is(0.0)))
            .andExpect(jsonPath("$.totalAmount", is(40.0)));

        mockMvc.perform(post("/api/orders/checkout")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"userId\": 1}"))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.subtotal", is(40.0)));
    }
}
