# 🕌 MosqueFlow SaaS

A beginner-friendly **Mosque Management SaaS** built with **5 standalone Spring Boot microservices**, **MySQL**, **Spring Data JPA**, and a clean **HTML/CSS/JavaScript** frontend.

No Docker, no complex Spring Cloud/Gateway setup, and no external API keys required — just clone, run the SQL script, start the services, and open the frontend!

---

## 📁 Project Structure

```text
mosqueflow-saas/
├── auth-service/          # Port 8081 — User registration, login, roles (ADMIN / MEMBER)
├── member-service/        # Port 8082 — Member directory & department grouping
├── donation-service/      # Port 8083 — Online giving (Zakat, Sadaqah, etc.) & totals
├── event-service/         # Port 8084 — Mosque events/programs & RSVP tracking
├── notification-service/  # Port 8085 — In-app announcements & notifications
├── frontend/              # HTML, CSS, Vanilla JavaScript dashboard
├── database/              # MySQL schema & sample seed data
└── postman/               # Ready-to-import Postman API collection
```

---

## 🛠️ Prerequisites

Make sure you have these installed:
1. **Java 17** (or newer)
2. **Maven** (or use IntelliJ IDEA's built-in Maven)
3. **MySQL Server** (and MySQL Workbench or CLI)
4. **IntelliJ IDEA** or **VS Code**
5. **Postman** (optional, for API testing)

---

## 🚀 Step-by-Step Setup Guide

### Step 1: Set Up the MySQL Database
1. Start your local **MySQL Server**.
2. Open **MySQL Workbench** (or MySQL CLI) and run the file:
   `database/mosqueflow_setup.sql`
3. This creates the `mosqueflow_db` database, all 6 tables, and sample data (including demo login accounts).

### Step 2: Check Your MySQL Password
Each microservice has a file at:
`<service-name>/src/main/resources/application.properties`

By default, it is configured for:
```properties
spring.datasource.username=root
spring.datasource.password=
```
If your local MySQL `root` user has a password, update `spring.datasource.password=YOUR_PASSWORD` in each of the 5 `application.properties` files.

### Step 3: Run the 5 Microservices

#### Option A: Using IntelliJ IDEA (Easiest)
1. Open the `mosqueflow-saas` folder in IntelliJ IDEA.
2. Right-click each service's `pom.xml` → **Add as Maven Project** (if IntelliJ doesn't auto-detect them).
3. Run each `*ServiceApplication.java` main class:
   - `AuthServiceApplication` → `http://localhost:8081`
   - `MemberServiceApplication` → `http://localhost:8082`
   - `DonationServiceApplication` → `http://localhost:8083`
   - `EventServiceApplication` → `http://localhost:8084`
   - `NotificationServiceApplication` → `http://localhost:8085`

#### Option B: Using Terminal / VS Code (Maven)
Open 5 terminals (one per service) and run:
```bash
cd auth-service && mvn spring-boot:run
cd member-service && mvn spring-boot:run
cd donation-service && mvn spring-boot:run
cd event-service && mvn spring-boot:run
cd notification-service && mvn spring-boot:run
```

### Step 4: Open the Frontend
1. Open `frontend/index.html` directly in your browser (or use the **Live Server** extension in VS Code).
2. Sign in with one of the demo accounts:
   - **Admin:** `admin@mosqueflow.com` / `admin123`
   - **Member:** `member@mosqueflow.com` / `member123`

---

## 🧪 Testing APIs with Postman

1. Open **Postman**.
2. Click **Import** → select `postman/MosqueFlow.postman_collection.json`.
3. You'll see 5 folders (one for each microservice) with pre-filled sample JSON requests ready to click **Send**.

---

## 📤 Pushing to GitHub (For Sharing)

```bash
cd mosqueflow-saas
git remote add origin https://github.com/YOUR_USERNAME/mosqueflow-saas.git
git branch -M main
git push -u origin main
```
Your friend can then run:
```bash
git clone https://github.com/YOUR_USERNAME/mosqueflow-saas.git
```
