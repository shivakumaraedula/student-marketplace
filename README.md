# 🎓 UniMarket — Student Marketplace

A full-stack, portfolio-grade Student Marketplace web application built with **React (Vite)**, **Spring Boot**, and **MySQL**.

---

## ✨ Tech Stack

| Layer     | Technology |
|-----------|-----------|
| Frontend  | React 18 + Vite, Tailwind CSS, Framer Motion, Recharts, Zustand |
| Backend   | Spring Boot 3.2, Spring Security, JWT, Spring Data JPA |
| Database  | MySQL 8 |
| Auth      | JWT (RS256) |
| Images    | Cloudinary (optional) |

---

## 📁 Project Structure

```
student-marketplace/
├── frontend/                  # React (Vite) app
│   ├── src/
│   │   ├── components/
│   │   │   ├── layout/        # Layout, Sidebar, Navbar
│   │   │   ├── marketplace/   # ItemCard
│   │   │   ├── ui/            # StatCard, reusable UI
│   │   ├── pages/
│   │   │   ├── Login.jsx
│   │   │   ├── Register.jsx
│   │   │   ├── Dashboard.jsx
│   │   │   ├── ItemDetail.jsx
│   │   │   ├── SellItem.jsx
│   │   │   ├── Chat.jsx
│   │   │   ├── Wishlist.jsx
│   │   │   ├── Profile.jsx
│   │   │   └── AdminDashboard.jsx
│   │   ├── store/             # Zustand auth store
│   │   ├── lib/               # API client, utils, mock data
│   │   └── index.css          # Global styles + design system
│   ├── package.json
│   ├── vite.config.js
│   └── tailwind.config.js
│
├── backend/                   # Spring Boot app
│   └── src/main/java/com/marketplace/
│       ├── controller/        # REST endpoints
│       ├── service/           # Business logic
│       ├── repository/        # JPA repositories
│       ├── entity/            # JPA entities
│       ├── dto/               # Request/Response DTOs
│       ├── security/          # JWT + Spring Security
│       ├── config/            # SecurityConfig, CORS
│       └── exception/         # Global error handling
│
└── database/
    └── schema.sql             # Full MySQL schema + seed data
```

---

## 🚀 Setup Instructions

### Prerequisites

- Node.js ≥ 18
- Java 17 (JDK)
- Maven 3.8+
- MySQL 8.0+

---

### Step 1 — Clone the project

```bash
git clone <your-repo-url>
cd student-marketplace
```

---

### Step 2 — Set up the Database

```bash
# Log into MySQL
mysql -u root -p

# Run the schema file
source /path/to/student-marketplace/database/schema.sql
```

This creates the `student_marketplace` database, all tables, and seeds sample data.

**Default credentials seeded:**
| Role  | Email                  | Password     |
|-------|------------------------|--------------|
| Admin | admin@unimarket.com    | Admin@1234   |
| User  | alex@mit.edu           | Student@1234 |
| User  | sarah@stanford.edu     | Student@1234 |

---

### Step 3 — Configure the Backend

Edit `backend/src/main/resources/application.properties`:

```properties
# Update these with your MySQL credentials
spring.datasource.url=jdbc:mysql://localhost:3306/student_marketplace?createDatabaseIfNotExist=true&useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
spring.datasource.username=root
spring.datasource.password=YOUR_MYSQL_PASSWORD

# JWT secret (change in production)
app.jwt.secret=UniMarketSecretKey2024VeryLongSecretKeyForJWTSigningWithHS256Algorithm
app.jwt.expiration=86400000
```

---

### Step 4 — Run the Backend

```bash
cd backend
mvn clean install -DskipTests
mvn spring-boot:run
```

Backend starts on **http://localhost:8080**

Verify: `curl http://localhost:8080/api/items`

---

### Step 5 — Run the Frontend

```bash
cd frontend
npm install
npm run dev
```

Frontend starts on **http://localhost:3000**

> The Vite dev server proxies `/api` requests to `http://localhost:8080` automatically.

---

## 📡 REST API Reference

### Authentication

| Method | Endpoint          | Auth | Description         |
|--------|-------------------|------|---------------------|
| POST   | /api/auth/register | ❌   | Register new user   |
| POST   | /api/auth/login    | ❌   | Login, returns JWT  |

**Register body:**
```json
{
  "name": "Alex Johnson",
  "email": "alex@mit.edu",
  "password": "MyPass@123",
  "university": "MIT"
}
```

**Login body:**
```json
{
  "email": "alex@mit.edu",
  "password": "MyPass@123"
}
```

**Response:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "type": "Bearer",
  "id": 2,
  "name": "Alex Johnson",
  "email": "alex@mit.edu",
  "university": "MIT",
  "role": "USER",
  "verified": true,
  "rating": 4.8
}
```

---

### Items

| Method | Endpoint               | Auth | Description              |
|--------|------------------------|------|--------------------------|
| GET    | /api/items             | ❌   | List all (paginated)     |
| GET    | /api/items?search=mac  | ❌   | Full-text search         |
| GET    | /api/items?category=electronics | ❌ | Filter by category  |
| GET    | /api/items/featured    | ❌   | Get featured items       |
| GET    | /api/items/{id}        | ❌   | Get item by ID           |
| POST   | /api/items             | ✅   | Create item              |
| PUT    | /api/items/{id}        | ✅   | Update item              |
| DELETE | /api/items/{id}        | ✅   | Soft-delete item         |
| GET    | /api/items/user/{uid}  | ❌   | Items by seller          |

**Query params for GET /api/items:**
```
page=0&size=12&sortBy=createdAt&direction=desc
```

**Create item body:**
```json
{
  "title": "MacBook Pro 14\"",
  "description": "Barely used, comes with charger",
  "price": 1499.00,
  "category": "electronics",
  "condition": "LIKE_NEW",
  "location": "Campus Library",
  "images": ["https://..."],
  "tags": ["apple","laptop"]
}
```

---

### Messages

| Method | Endpoint                         | Auth | Description            |
|--------|----------------------------------|------|------------------------|
| POST   | /api/messages                    | ✅   | Send a message         |
| GET    | /api/messages/conversation/{id}  | ✅   | Get conversation       |
| PUT    | /api/messages/read/{otherId}     | ✅   | Mark messages as read  |
| GET    | /api/messages/unread/count       | ✅   | Unread count           |

**Send message body:**
```json
{
  "content": "Is this still available?",
  "receiverId": 3,
  "itemId": 1
}
```

---

### Wishlist

| Method | Endpoint             | Auth | Description           |
|--------|----------------------|------|-----------------------|
| GET    | /api/wishlist        | ✅   | Get user's wishlist   |
| POST   | /api/wishlist/{itemId} | ✅ | Add item to wishlist  |
| DELETE | /api/wishlist/{itemId} | ✅ | Remove from wishlist  |

---

### Reviews

| Method | Endpoint                   | Auth | Description          |
|--------|----------------------------|------|----------------------|
| GET    | /api/reviews/seller/{id}   | ❌   | Get seller reviews   |
| POST   | /api/reviews               | ✅   | Post a review        |

---

### Admin (requires ADMIN role)

| Method | Endpoint         | Auth  | Description       |
|--------|------------------|-------|-------------------|
| GET    | /api/admin/stats | ✅ 👑 | Dashboard stats   |

---

## 🎨 UI Features

### Pages

| Page           | Route          | Description                               |
|----------------|----------------|-------------------------------------------|
| Login          | /login         | Glassmorphism auth with animated inputs   |
| Register       | /register      | Multi-field signup with password strength |
| Dashboard      | /              | Hero, stats, featured, browsable grid     |
| Item Detail    | /item/:id      | Zoom gallery, seller info, reviews        |
| Sell Item      | /sell          | Drag-drop upload, category picker         |
| Chat           | /chat          | Real-time-style messaging UI              |
| Wishlist       | /wishlist      | Animated saved items grid                 |
| Profile        | /profile       | Tabs: Listings, Sold, Reviews             |
| Admin          | /admin         | Charts, stats table, user management      |

### Design System

- **Font**: Syne (display) + DM Sans (body)
- **Theme**: Dark — `#080B14` background with glass panels
- **Accent**: Blue `#3B82F6` → Purple `#8B5CF6` gradients
- **Animations**: Framer Motion page transitions, scroll reveals, hover effects
- **Effects**: Glassmorphism, floating orbs, grid pattern, neon glow borders

---

## 🛠️ Development Tips

### Hot reload
Both frontend (HMR) and backend (Spring DevTools) support hot reload.

### Add Spring DevTools for faster backend reload:
```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-devtools</artifactId>
  <optional>true</optional>
</dependency>
```

### Environment variables (frontend)
Create `frontend/.env`:
```env
VITE_API_URL=http://localhost:8080/api
```

### Build for production

**Frontend:**
```bash
cd frontend && npm run build
# Output in frontend/dist/
```

**Backend:**
```bash
cd backend && mvn clean package -DskipTests
java -jar target/student-marketplace-1.0.0.jar
```

---

## 🔐 Security Notes

- Passwords are hashed with **BCrypt** (strength 10)
- JWTs expire after **24 hours** by default
- CORS is restricted to `http://localhost:3000` — update `app.cors.allowed-origins` for production
- Admin endpoints require `ROLE_ADMIN`
- All mutation endpoints require a valid Bearer token

---

## 📦 Dependencies Summary

### Frontend
```json
react, react-dom, react-router-dom,
framer-motion, tailwindcss,
axios, zustand, recharts,
lucide-react, react-hot-toast,
date-fns, clsx, tailwind-merge
```

### Backend
```
spring-boot-starter-web
spring-boot-starter-data-jpa
spring-boot-starter-security
spring-boot-starter-validation
mysql-connector-j
jjwt-api / jjwt-impl / jjwt-jackson
lombok
modelmapper
```

---

## 🧪 Quick API Test (curl)

```bash
# Register
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@uni.edu","password":"Test@1234","university":"MIT"}'

# Login
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@uni.edu","password":"Test@1234"}'

# Get items (no auth needed)
curl http://localhost:8080/api/items

# Get featured items
curl http://localhost:8080/api/items/featured
```

---

## 📸 Screenshots

> After running the app, visit:
> - **http://localhost:3000** — Marketplace Dashboard
> - **http://localhost:3000/login** — Login Page
> - **http://localhost:3000/admin** — Admin Dashboard

---

## 👤 Author

Built as a final-year college project demonstrating full-stack development with modern technologies.

---

*UniMarket — Connecting students, one listing at a time.* 🎓
