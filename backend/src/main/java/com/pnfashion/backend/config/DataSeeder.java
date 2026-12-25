package com.pnfashion.backend.config;

import com.pnfashion.backend.entity.*;
import com.pnfashion.backend.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Component
public class DataSeeder implements CommandLineRunner {

    private final CategoryRepository categoryRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final WishlistRepository wishlistRepository;
    private final CartItemRepository cartItemRepository;
    private final OrderRepository orderRepository;
    private final PromotionRepository promotionRepository;

    public DataSeeder(
        CategoryRepository categoryRepository,
        ProductRepository productRepository,
        UserRepository userRepository,
        WishlistRepository wishlistRepository,
        CartItemRepository cartItemRepository,
        OrderRepository orderRepository,
        PromotionRepository promotionRepository
    ) {
        this.categoryRepository = categoryRepository;
        this.productRepository = productRepository;
        this.userRepository = userRepository;
        this.wishlistRepository = wishlistRepository;
        this.cartItemRepository = cartItemRepository;
        this.orderRepository = orderRepository;
        this.promotionRepository = promotionRepository;
    }

    @Override
    @Transactional
    public void run(String... args) {
        if (categoryRepository.count() > 0) {
            return;
        }

        Category tshirts = categoryRepository.save(new Category("T-Shirts", "assets/images/cat_tshirt.png"));
        Category hoodies = categoryRepository.save(new Category("Hoodies", "assets/images/cat_hoodie.png"));
        Category dresses = categoryRepository.save(new Category("Dresses", "assets/images/cat_dress.png"));
        Category pants = categoryRepository.save(new Category("Pants", "assets/images/cat_pants.png"));
        Category jackets = categoryRepository.save(new Category("Jackets", "assets/images/cat_jacket.png"));
        Category caps = categoryRepository.save(new Category("Caps", "assets/images/cat_cap.png"));
        Category bags = categoryRepository.save(new Category("Bags", "assets/images/cat_bag.png"));
        Category shoes = categoryRepository.save(new Category("Shoes", "assets/images/cat_shoes.png"));
        Category shorts = categoryRepository.save(new Category("Shorts", "assets/images/prod_shorts.jpg"));
        Category sweaters = categoryRepository.save(new Category("Sweaters", "assets/images/prod_sweater.jpg"));
        Category glasses = categoryRepository.save(new Category("Glasses", "assets/images/prod_sunglasses.jpg"));
        Category watches = categoryRepository.save(new Category("Watches", "assets/images/prod_watch.jpg"));
        Category shirts = categoryRepository.save(new Category("Shirts", "assets/images/prod_shirt.jpg"));
        Category skirts = categoryRepository.save(new Category("Skirts", "assets/images/prod_skirt.jpg"));
        Category activewear = categoryRepository.save(new Category("Activewear", "assets/images/prod_activewear.jpg"));
        Category jewelry = categoryRepository.save(new Category("Jewelry", "assets/images/prod_jewelry.jpg"));
        Category belts = categoryRepository.save(new Category("Belts", "assets/images/prod_belt.jpg"));
        Category socks = categoryRepository.save(new Category("Socks", "assets/images/prod_socks.jpg"));

        Product p1 = createProduct(
            tshirts, "T-Shirt Los Angeles",
            "Soft breathable cotton Los Angeles California graphic streetwear T-shirt with relaxed modern fit.",
            "8.00", "10.00", 20, 4.8, 120, "assets/images/prod_la.png",
            "S,M,L,XL,XXL", "Black:#18181B,White:#F9FAFB,Gray:#6B7280", true
        );
        Product p2 = createProduct(
            hoodies, "Hoodie Brooklyn",
            "Cozy fleece-lined Brooklyn New York pullover hoodie with front kangaroo pocket and adjustable hood.",
            "16.00", "19.00", 15, 4.7, 95, "assets/images/prod_brooklyn.png",
            "S,M,L,XL,XXL", "Gray:#B8BCC2,Black:#18181B,Navy:#1E293B", true
        );
        Product p3 = createProduct(
            tshirts, "T-Shirt NY",
            "Crisp white oversized tee featuring embroidered NY emblem in heavyweight combed cotton.",
            "9.00", "12.00", 25, 4.7, 87, "assets/images/prod_ny.png",
            "S,M,L,XL,XXL", "White:#F9FAFB,Black:#18181B", true
        );
        Product p4 = createProduct(
            tshirts, "T-Shirt Jordan",
            "Athletic streetwear cotton T-shirt with iconic silhouette print for everyday comfort.",
            "10.00", "13.00", 23, 4.6, 73, "assets/images/prod_jordan.png",
            "S,M,L,XL,XXL", "Black:#18181B,White:#F9FAFB", false
        );
        Product p5 = createProduct(
            tshirts, "T-Shirt Essentials",
            "Minimalist neutral sand oversized tee crafted from heavyweight jersey fabric.",
            "11.00", "14.00", 21, 4.7, 66, "assets/images/prod_essentials.png",
            "S,M,L,XL,XXL", "Sand:#D6BFA9,Black:#18181B,White:#F9FAFB", true
        );
        Product p6 = createProduct(
            tshirts, "T-Shirt Nike",
            "Classic athletic crew-neck tee in breathable cotton blend.",
            "10.50", "13.00", 19, 4.8, 112, "assets/images/prod_nike.png",
            "S,M,L,XL,XXL", "White:#F9FAFB,Black:#18181B", false
        );
        Product p7 = createProduct(
            tshirts, "T-Shirt Adidas",
            "Iconic trefoil graphic black tee with soft ribbed crew neckline.",
            "10.00", "12.50", 20, 4.8, 98, "assets/images/prod_adidas.png",
            "S,M,L,XL,XXL", "Black:#18181B,White:#F9FAFB", false
        );
        Product p8 = createProduct(
            dresses, "Summer Rose Dress",
            "Flattering fit-and-flare sleeveless rose pink dress tailored for casual outings and events.",
            "18.00", "22.00", 18, 4.9, 72, "assets/images/cat_dress.png",
            "S,M,L,XL", "Pink:#EC1C61,White:#F9FAFB", true
        );
        Product p9 = createProduct(
            pants, "Classic Indigo Jeans",
            "Straight-leg dark wash denim pants with comfortable stretch and timeless 5-pocket styling.",
            "15.00", "19.00", 21, 4.8, 85, "assets/images/cat_pants.png",
            "S,M,L,XL,XXL", "Indigo:#1E3A5F,Black:#18181B", true
        );
        Product p10 = createProduct(
            jackets, "Varsity Bomber Jacket",
            "Lightweight zip-up black bomber jacket with embroidered chest badge and ribbed cuffs.",
            "22.00", "28.00", 21, 4.7, 60, "assets/images/cat_jacket.png",
            "M,L,XL,XXL", "Black:#18181B,Olive:#2D3A30", true
        );
        Product p11 = createProduct(
            caps, "Classic Baseball Cap",
            "Structured 6-panel navy cap with embroidered P emblem and adjustable back strap.",
            "6.50", "8.00", 19, 4.9, 40, "assets/images/cat_cap.png",
            "S,M,L", "Navy:#1E293B,Black:#18181B", false
        );
        Product p12 = createProduct(
            bags, "Mini Leather Handbag",
            "Sleek structured black shoulder handbag with silver hardware and magnetic flap closure.",
            "19.50", "24.00", 19, 4.8, 38, "assets/images/cat_bag.png",
            "M", "Black:#18181B,Cream:#F5F0E6", false
        );
        Product p13 = createProduct(
            shoes, "Cloud White Sneakers",
            "Clean platform low-top white sneakers with cushioned insole for all-day street comfort.",
            "24.00", "30.00", 20, 4.9, 75, "assets/images/cat_shoes.png",
            "S,M,L,XL", "White:#FFFFFF,Black:#18181B", true
        );

        Product p14 = createProduct(
            shorts, "Urban Cargo Shorts",
            "Relaxed khaki streetwear cargo shorts with deep side pockets and breathable cotton twill.",
            "12.50", "16.00", 22, 4.8, 54, "assets/images/prod_shorts.jpg",
            "S,M,L,XL", "Khaki:#C2B280,Black:#18181B", true
        );
        Product p15 = createProduct(
            sweaters, "Cream Knit Pullover",
            "Cozy ribbed-knit crewneck sweater in warm cream cotton blend for effortless layering.",
            "18.00", "23.00", 22, 4.9, 82, "assets/images/prod_sweater.jpg",
            "S,M,L,XL", "Cream:#F5F0E6,Pink:#F46293", true
        );
        Product p16 = createProduct(
            glasses, "Retro Matte Sunglasses",
            "UV400 matte black fashion sunglasses with sleek vintage square frame.",
            "9.50", "13.00", 27, 4.7, 41, "assets/images/prod_sunglasses.jpg",
            "One Size", "Black:#18181B,Tortoise:#78350F", true
        );
        Product p17 = createProduct(
            watches, "Minimalist Rose Watch",
            "Elegant rose-gold case fashion wristwatch with cream dial and soft black leather strap.",
            "26.00", "34.00", 24, 4.9, 59, "assets/images/prod_watch.jpg",
            "One Size", "Rose Gold:#E11D48,Black:#18181B", true
        );
        Product p18 = createProduct(
            jackets, "Vintage Denim Jacket",
            "Classic light-wash blue denim streetwear jacket with chest flap pockets.",
            "24.50", "30.00", 18, 4.9, 91, "assets/images/prod_denim_jacket.jpg",
            "S,M,L,XL", "Light Blue:#60A5FA,Indigo:#1E3A5F", true
        );
        Product p19 = createProduct(
            dresses, "Blush Floral Midi Dress",
            "Chic pastel blush-pink summer midi dress with delicate tonal floral pattern.",
            "21.00", "27.00", 22, 4.9, 68, "assets/images/prod_floral_dress.jpg",
            "S,M,L,XL", "Blush Pink:#F9A8D4,White:#F9FAFB", true
        );
        Product p20 = createProduct(
            shoes, "Blush Low-Top Sneakers",
            "Trendy white leather and soft pastel-pink suede streetwear sneakers.",
            "27.50", "35.00", 21, 4.9, 104, "assets/images/prod_sneakers.jpg",
            "37,38,39,40,41,42", "White/Pink:#FBCFE8,White:#FFFFFF", true
        );
        Product p21 = createProduct(
            bags, "Noir Crossbody Bag",
            "Sleek minimalist matte black leather crossbody shoulder bag with silver clasp.",
            "19.00", "25.00", 24, 4.8, 47, "assets/images/prod_crossbody_bag.jpg",
            "One Size", "Black:#18181B,Cream:#F5F0E6", true
        );
        Product p22 = createProduct(
            hoodies, "Shadow Oversized Hoodie",
            "Heavyweight matte-black streetwear pullover hoodie with dropped shoulders and cozy fleece lining.",
            "18.50", "23.00", 20, 4.9, 112, "assets/images/prod_black_hoodie.jpg",
            "S,M,L,XL,XXL", "Black:#18181B,Charcoal:#374151", true
        );
        Product p23 = createProduct(
            pants, "Olive Street Cargo Pants",
            "Relaxed-fit olive green utility cargo pants with multi-pocket styling and adjustable cuffs.",
            "17.00", "22.00", 23, 4.9, 93, "assets/images/prod_cargo_pants.jpg",
            "S,M,L,XL,XXL", "Olive:#4B553B,Black:#18181B", true
        );
        Product p24 = createProduct(
            watches, "Executive Leather Strap Watch",
            "Slim minimalist quartz wristwatch with scratch-resistant glass and genuine leather band.",
            "29.00", "38.00", 24, 4.9, 72, "assets/images/prod_watch.jpg",
            "One Size", "Rose Gold:#E11D48,Silver:#9CA3AF", true
        );
        Product p25 = createProduct(
            shirts, "Sky Blue Oxford Shirt",
            "Crisp breathable cotton button-down Oxford shirt tailored for smart-casual wear.",
            "16.00", "21.00", 24, 4.9, 84, "assets/images/prod_shirt.jpg",
            "S,M,L,XL,XXL", "Sky Blue:#93C5FD,White:#F9FAFB", true
        );
        Product p26 = createProduct(
            skirts, "Blush Pleated Tennis Skirt",
            "Chic high-waist pastel-pink knife-pleated mini skirt with hidden side zip.",
            "14.00", "18.00", 22, 4.9, 97, "assets/images/prod_skirt.jpg",
            "XS,S,M,L", "Pastel Pink:#F9A8D4,White:#F9FAFB", true
        );
        Product p27 = createProduct(
            activewear, "Pro Flex Track Jacket",
            "Breathable four-way stretch charcoal zip track jacket built for training and street style.",
            "21.00", "27.00", 22, 4.9, 78, "assets/images/prod_activewear.jpg",
            "S,M,L,XL,XXL", "Charcoal:#27272A,Black:#18181B", true
        );
        Product p28 = createProduct(
            jewelry, "Rose Gold Pendant Necklace",
            "Dainty 18k rose-gold plated chain necklace with minimalist luminous pendant.",
            "12.00", "16.00", 25, 4.9, 89, "assets/images/prod_jewelry.jpg",
            "One Size", "Rose Gold:#E11D48,Gold:#D97706", true
        );
        Product p29 = createProduct(
            belts, "Classic Matte Leather Belt",
            "Full-grain matte black leather belt with brushed silver rectangular buckle.",
            "9.00", "12.00", 25, 4.8, 67, "assets/images/prod_belt.jpg",
            "S,M,L,XL", "Black:#18181B,Brown:#78350F", true
        );
        Product p30 = createProduct(
            socks, "PN Striped Crew Socks",
            "Cushioned combed-cotton ribbed crew socks with signature blush-pink cuff stripes.",
            "4.50", "6.00", 25, 4.9, 118, "assets/images/prod_socks.jpg",
            "One Size", "White/Pink:#FBCFE8,White:#FFFFFF", true
        );

        productRepository.saveAll(List.of(p1, p2, p3, p4, p5, p6, p7, p8, p9, p10, p11, p12, p13, p14, p15, p16, p17, p18, p19, p20, p21, p22, p23, p24, p25, p26, p27, p28, p29, p30));

        User defaultUser = userRepository.save(new User(
            "Von Panha",
            "+855 12 345 678",
            "vonpanha@gmail.com",
            "password123",
            "Kour Srov, Siem Reap, Cambodia",
            "USER"
        ));

        userRepository.save(new User(
            "PN Fashion Admin",
            "+855 99 888 777",
            "admin@pnfashion.com",
            "admin123",
            "PN-Fashion HQ, Phnom Penh, Cambodia",
            "ADMIN"
        ));

        promotionRepository.saveAll(List.of(
            new Promotion(
                "Grand Opening 20% OFF",
                "Use code PN20 at checkout for 20% off your order",
                "PN20",
                20,
                "assets/images/hero_banner.png",
                true
            ),
            new Promotion(
                "Weekend Flash Sale 15%",
                "Save 15% on Hoodies & Streetwear with WEEKEND15",
                "WEEKEND15",
                15,
                "assets/images/prod_brooklyn.png",
                true
            ),
            new Promotion(
                "VIP Member 10% Discount",
                "Extra 10% off all new arrivals with code VIP10",
                "VIP10",
                10,
                "assets/images/prod_la.png",
                true
            )
        ));

        wishlistRepository.saveAll(List.of(
            new Wishlist(defaultUser, p1),
            new Wishlist(defaultUser, p2)
        ));

        cartItemRepository.saveAll(List.of(
            new CartItem(defaultUser, p1, "L", "Black", 1),
            new CartItem(defaultUser, p2, "L", "Gray", 1)
        ));

        Order order1 = new Order();
        order1.setOrderCode("#PN20261203");
        order1.setUser(defaultUser);
        order1.setSubtotal(new BigDecimal("24.00"));
        order1.setDeliveryFee(new BigDecimal("0.00"));
        order1.setTotalAmount(new BigDecimal("24.00"));
        order1.setStatus("Delivered");
        order1.setCreatedAt(LocalDateTime.of(2026, 12, 3, 10, 30));
        order1.addItem(new OrderItem(p1, "L", "Black", 1, p1.getPrice()));
        order1.addItem(new OrderItem(p2, "L", "Gray", 1, p2.getPrice()));
        orderRepository.save(order1);

        Order order2 = new Order();
        order2.setOrderCode("#PN20261128");
        order2.setUser(defaultUser);
        order2.setSubtotal(new BigDecimal("32.00"));
        order2.setDeliveryFee(new BigDecimal("0.00"));
        order2.setTotalAmount(new BigDecimal("32.00"));
        order2.setStatus("Shipping");
        order2.setCreatedAt(LocalDateTime.of(2026, 11, 28, 14, 15));
        order2.addItem(new OrderItem(p8, "M", "Pink", 1, p8.getPrice()));
        order2.addItem(new OrderItem(p1, "M", "Black", 1, new BigDecimal("14.00")));
        orderRepository.save(order2);
    }

    private Product createProduct(
        Category category, String name, String description,
        String price, String originalPrice, int discountPercent,
        double rating, int reviewCount, String imageUrl,
        String sizes, String colors, boolean isPopular
    ) {
        Product p = new Product();
        p.setCategory(category);
        p.setName(name);
        p.setDescription(description);
        p.setPrice(new BigDecimal(price));
        p.setOriginalPrice(new BigDecimal(originalPrice));
        p.setDiscountPercent(discountPercent);
        p.setRating(rating);
        p.setReviewCount(reviewCount);
        p.setImageUrl(imageUrl);
        p.setSizes(sizes);
        p.setColors(colors);
        p.setIsPopular(isPopular);
        return p;
    }
}
