# PN-Fashion — Wear Your Style

A full-stack mobile e-commerce application built with **Flutter** (Android & iOS) and **Java Spring Boot + PostgreSQL**.

---

## Project Structure

```text
PN-Fashion-App/
├── pnapp/            # Flutter Mobile App (Android & iOS)
├── backend/          # Java Spring Boot 3.4.3 + PostgreSQL REST API
├── reference/        # Original UI mockup, logo & reference files
└── codemagic.yaml    # CI/CD configuration for building iOS .ipa
```

---

## Key Features

### Customer Experience
- **Animated Intro Slideshow** (2.9s with custom fashion lookbook slides & Skip button)
- **Persistent Authentication Gate** (Sign In, Create Account, Edit Profile & Password, Email Verification Password Reset)
- **Catalog & Discovery**: 12 Categories, 40 Fashion Products, Search & Filter, Sort by Price/Discount/Popular, Wishlist
- **Shopping & Checkout**: Size/Color selection, Cart management, Promo Codes (`PN20`, `WEEKEND15`, `VIP10`), automatic Free Shipping from `$30.00` (otherwise `$1.50`), ABA Pay / Wing Pay / Cash on Delivery
- **Order Tracking & Notifications**: Live Order History, Order Details, Tracking Timeline, and Android Heads-Up Push Notifications + Bell Badge

### Admin Dashboard
- **Manage Products**: Add / Edit / Delete products (name, price, original price, discount %, sizes, Hot Deals toggle), pick photos directly from **Phone Gallery** or built-in gallery, plus **Search & Category Filter**
- **Manage Categories**: Create / Edit / Delete categories & icons
- **Manage Promotions**: Create / Edit / Pause / Delete promo codes and send **Push Notifications** to customers
- **Manage Slides & Banners**: Edit or add Intro Slideshow slides & Home Top Hero Banners with live preview
- **Manage Orders**: View itemized customer orders with product photos and update order status in real time (`Pending` -> `Processing` -> `Shipping` -> `Delivered` -> `Cancelled`)

---

## Demo Accounts

| Role | Email | Password |
|------|-------|----------|
| **Admin** | `admin@pnfashion.com` | `admin123` |
| **Customer** | `vonpanha@gmail.com` | `password123` |

---

## How to Run Locally

### 1. Database (PostgreSQL)
Create a PostgreSQL database named `pn_fashion_db` (default config in `backend/src/main/resources/application.properties`: host `localhost:5432`, user `postgres`, password `postgres`).

### 2. Spring Boot Backend (`backend/`)
```powershell
cd backend
.\mvnw.cmd spring-boot:run
```
Backend runs on `http://localhost:8080` and automatically creates tables & seeds initial data.

### 3. Flutter Mobile App (`pnapp/`)
```powershell
cd pnapp
flutter pub get
flutter run
```
- **Android Emulator** connects automatically to `http://10.0.2.2:8080/api`
- Includes offline fallback data so the UI can also be previewed even without the backend running.
