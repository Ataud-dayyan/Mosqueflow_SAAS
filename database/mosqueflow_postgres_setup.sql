-- ============================================================
-- MosqueFlow SaaS - PostgreSQL Setup & Sample Seed Data
-- ============================================================
-- 1. First create database "mosqueflow_db" in pgAdmin or psql.
-- 2. Connect to "mosqueflow_db" and run this script.
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'MEMBER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS departments (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    description VARCHAR(255),
    lead_name VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS members (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(30),
    address VARCHAR(255),
    department_id BIGINT REFERENCES departments(id) ON DELETE SET NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    joined_date DATE DEFAULT CURRENT_DATE
);

CREATE TABLE IF NOT EXISTS donations (
    id BIGSERIAL PRIMARY KEY,
    donor_name VARCHAR(100) NOT NULL,
    donor_email VARCHAR(120),
    amount DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50) NOT NULL,
    payment_method VARCHAR(40) DEFAULT 'CARD',
    note VARCHAR(255),
    donated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS events (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    event_date DATE NOT NULL,
    event_time VARCHAR(20) NOT NULL,
    location VARCHAR(150) NOT NULL,
    department_name VARCHAR(80),
    attendees_count INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS notifications (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(30) DEFAULT 'ANNOUNCEMENT',
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- Sample Seed Data
-- ============================================================

INSERT INTO users (full_name, email, password, role) VALUES
('Imam Yusuf Al-Mansoor', 'admin@mosqueflow.com', 'admin123', 'ADMIN'),
('Amina Ibrahim', 'member@mosqueflow.com', 'member123', 'MEMBER')
ON CONFLICT (email) DO NOTHING;

INSERT INTO departments (name, description, lead_name) VALUES
('Youth Wing', 'Youth mentorship, sports, and Islamic workshops', 'Bilal Hassan'),
('Education & Quran', 'Weekend Madrasah and adult Quran study circles', 'Ustadha Fatima Zahra'),
('Charity & Welfare', 'Food bank, Zakat distribution, and community aid', 'Tariq Mahmood'),
('Mosque Maintenance', 'Facility upkeep, cleaning, and audio/visual setup', 'Omar Farooq')
ON CONFLICT (name) DO NOTHING;

INSERT INTO members (full_name, email, phone, address, department_id, status, joined_date) VALUES
('Bilal Hassan', 'bilal@example.com', '+1-555-0101', '12 Crescent Ave', 1, 'ACTIVE', '2025-01-15'),
('Fatima Zahra', 'fatima@example.com', '+1-555-0102', '45 Olive St', 2, 'ACTIVE', '2025-02-10'),
('Tariq Mahmood', 'tariq@example.com', '+1-555-0103', '88 Cedar Rd', 3, 'ACTIVE', '2025-03-05'),
('Omar Farooq', 'omar@example.com', '+1-555-0104', '19 Palm Blvd', 4, 'ACTIVE', '2025-04-20'),
('Amina Ibrahim', 'amina@example.com', '+1-555-0105', '73 Noor Ln', 2, 'ACTIVE', '2025-05-12')
ON CONFLICT (email) DO NOTHING;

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
