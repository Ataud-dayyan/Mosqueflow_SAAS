# 🕌 MosqueFlow SaaS

A beginner-friendly **Mosque Management SaaS** built with **5 standalone Spring Boot microservices**, **Thymeleaf**, **PostgreSQL**, and **Spring Data JPA**.

No Docker, no complex Spring Cloud/Gateway setup, and no external API keys required — just clone, run the SQL script, start the services, and open `http://localhost:8081`!

---

## 📁 Project Structure

```text
mosqueflow-saas/
├── auth-service/          # Port 8081 — Auth + Spring Boot Thymeleaf Web Portal (7 separate pages)
│   └── src/main/resources/
│       ├── templates/     # login.html, register.html, dashboard.html, members.html, donations.html, events.html, notifications.html
│       └── static/        # css/style.css, js/api.js
├── member-service/        # Port 8082 — Member directory & department grouping
├── donation-service/      # Port 8083 — Online giving (Zakat, Sadaqah, etc.) & totals
├── event-service/         # Port 8084 — Mosque events/programs & RSVP tracking
├── notification-service/  # Port 8085 — In-app announcements & notifications
├── database/              # PostgreSQL (and MySQL) schema & sample seed data
└── postman/               # Ready-to-import Postman API collection
```

---

## 🛠️ Prerequisites

1. **Java 17** (or newer)
2. **Maven** (or IntelliJ IDEA's built-in Maven)
3. **PostgreSQL** (pgAdmin or `psql`)
4. **IntelliJ IDEA** or **VS Code**
5. **Postman** (optional, for API testing)

---

## 🚀 Step-by-Step Setup Guide

### Step 1: Set Up the PostgreSQL Database
1. Start **PostgreSQL** and open **pgAdmin** (or `psql`).
2. Create a database named `mosqueflow_db`.
3. Open `database/mosqueflow_postgres_setup.sql` and run it against `mosqueflow_db`.

### Step 2: Check Your PostgreSQL Password
All 5 services have `application.properties` under `<service-name>/src/main/resources/application.properties`.
Make sure `spring.datasource.username` and `spring.datasource.password` match your local PostgreSQL credentials.

### Step 3: Run the 5 Microservices
Open 5 terminals (one per service) or run each `*ServiceApplication.java` in IntelliJ IDEA:
```bash
cd auth-service && mvn spring-boot:run
cd member-service && mvn spring-boot:run
cd donation-service && mvn spring-boot:run
cd event-service && mvn spring-boot:run
cd notification-service && mvn spring-boot:run
```

### Step 4: Open the Web App in Your Browser
Go to: **http://localhost:8081**

Sign in with one of the demo accounts:
- **Admin:** `admin@mosqueflow.com` / `admin123`
- **Member:** `member@mosqueflow.com` / `member123`

---

## 🧪 Testing APIs with Postman

1. Open **Postman** → **Import** → select `postman/MosqueFlow.postman_collection.json`.
2. Test any endpoint across all 5 microservices (`8081`–`8085`).
