-- ============================================================
-- MosqueFlow SaaS - MySQL Database Setup & Sample Seed Data
-- ============================================================
-- Run this script in MySQL Workbench or MySQL CLI before
-- starting the Spring Boot microservices.
-- ============================================================

CREATE DATABASE IF NOT EXISTS mosqueflow_db;
USE mosqueflow_db;

-- 1. Users table (used by auth-service on port 8081)
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'MEMBER', -- 'ADMIN' or 'MEMBER'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Departments table (used by member-service on port 8082)
CREATE TABLE IF NOT EXISTS departments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255),
    lead_name VARCHAR(100)
);

-- 3. Members table (used by member-service on port 8082)
CREATE TABLE IF NOT EXISTS members (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(30),
    address VARCHAR(255),
    department_id BIGINT,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    joined_date DATE DEFAULT (CURRENT_DATE),
    CONSTRAINT fk_member_department FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL
);

-- 4. Donations table (used by donation-service on port 8083)
CREATE TABLE IF NOT EXISTS donations (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    donor_name VARCHAR(100) NOT NULL,
    donor_email VARCHAR(120),
    amount DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL, -- 'ZAKAT', 'SADAQAH', 'MAINTENANCE', 'EDUCATION', 'GENERAL'
    payment_method VARCHAR(40) DEFAULT 'CARD',
    note VARCHAR(255),
    donated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. Events table (used by event-service on port 8084)
CREATE TABLE IF NOT EXISTS events (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    event_date DATE NOT NULL,
    event_time VARCHAR(20) NOT NULL,
    location VARCHAR(150) NOT NULL,
    department_name VARCHAR(80),
    attendees_count INT DEFAULT 0
);

-- 6. Notifications table (used by notification-service on port 8085)
CREATE TABLE IF NOT EXISTS notifications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(30) DEFAULT 'ANNOUNCEMENT', -- 'ANNOUNCEMENT', 'EVENT', 'DONATION', 'GENERAL'
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- Sample Seed Data (Safe to run once on a fresh database)
-- ============================================================

INSERT IGNORE INTO users (full_name, email, password, role) VALUES
('Imam Yusuf Al-Mansoor', 'admin@mosqueflow.com', 'admin123', 'ADMIN'),
('Amina Ibrahim', 'member@mosqueflow.com', 'member123', 'MEMBER');

INSERT IGNORE INTO departments (id, name, description, lead_name) VALUES
(1, 'Youth Wing', 'Youth mentorship, sports, and Islamic workshops', 'Bilal Hassan'),
(2, 'Education & Quran', 'Weekend Madrasah and adult Quran study circles', 'Ustadha Fatima Zahra'),
(3, 'Charity & Welfare', 'Food bank, Zakat distribution, and community aid', 'Tariq Mahmood'),
(4, 'Mosque Maintenance', 'Facility upkeep, cleaning, and audio/visual setup', 'Omar Farooq');

INSERT IGNORE INTO members (full_name, email, phone, address, department_id, status, joined_date) VALUES
('Bilal Hassan', 'bilal@example.com', '+1-555-0101', '12 Crescent Ave', 1, 'ACTIVE', '2025-01-15'),
('Fatima Zahra', 'fatima@example.com', '+1-555-0102', '45 Olive St', 2, 'ACTIVE', '2025-02-10'),
('Tariq Mahmood', 'tariq@example.com', '+1-555-0103', '88 Cedar Rd', 3, 'ACTIVE', '2025-03-05'),
('Omar Farooq', 'omar@example.com', '+1-555-0104', '19 Palm Blvd', 4, 'ACTIVE', '2025-04-20'),
('Amina Ibrahim', 'amina@example.com', '+1-555-0105', '73 Noor Ln', 2, 'ACTIVE', '2025-05-12');

INSERT INTO donations (donor_name, donor_email, amount, category, payment_method, note) VALUES
('Bilal Hassan', 'bilal@example.com', 250.00, 'ZAKAT', 'CARD', 'Annual Zakat contribution'),
('Fatima Zahra', 'fatima@example.com', 100.00, 'EDUCATION', 'BANK_TRANSFER', 'Support for weekend Quran class'),
('Anonymous', 'anon@example.com', 500.00, 'MAINTENANCE', 'CARD', 'New prayer hall carpets'),
('Tariq Mahmood', 'tariq@example.com', 75.00, 'SADAQAH', 'CASH', 'Friday Sadaqah');

INSERT INTO events (title, description, event_date, event_time, location, department_name, attendees_count) VALUES
('Friday Jumuah Khutbah', 'Weekly congregational Friday prayer and sermon on community unity.', '2026-01-09', '13:00', 'Main Prayer Hall', 'General', 142),
('Youth Leadership Workshop', 'Interactive session for young Muslims on career and faith balance.', '2026-01-17', '16:00', 'Community Center Room B', 'Youth Wing', 34),
('Weekend Quran Tafsir Circle', 'Open study circle covering Surah Al-Kahf with Ustadha Fatima.', '2026-01-18', '10:30', 'Library Hall', 'Education & Quran', 28),
('Monthly Food Drive', 'Packing and distributing food parcels to local families in need.', '2026-01-24', '09:00', 'Mosque Courtyard', 'Charity & Welfare', 45);

INSERT INTO notifications (title, message, type, is_read) VALUES
('Welcome to MosqueFlow!', 'Our new digital portal for members, donations, and events is now live.', 'ANNOUNCEMENT', FALSE),
('Friday Jumuah Reminder', 'First Khutbah starts promptly at 1:00 PM. Please arrive early for parking.', 'EVENT', FALSE),
('Zakat Fund Update', 'Alhamdulillah, we have reached 65% of this month''s community welfare goal.', 'DONATION', FALSE);
