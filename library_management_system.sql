-- Student: Abu Junior Vandi
-- Date: August 3, 2025

-- =====================================================
-- LIBRARY MANAGEMENT SYSTEM DATABASE
-- =====================================================
-- Author: Database Management System Project
-- Purpose: Complete library management with books, members, staff, and transactions
-- Database: MySQL
-- =====================================================

-- Create database
CREATE DATABASE IF NOT EXISTS library_management_system;
USE library_management_system;

-- =====================================================
-- TABLE: categories
-- Purpose: Store book categories/genres
-- =====================================================
CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- TABLE: publishers
-- Purpose: Store publisher information
-- =====================================================
CREATE TABLE publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(200) NOT NULL,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    website VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- TABLE: authors
-- Purpose: Store author information
-- =====================================================
CREATE TABLE authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(100),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Ensure unique combination of first and last name
    UNIQUE KEY unique_author_name (first_name, last_name)
);

-- =====================================================
-- TABLE: books
-- Purpose: Store book information
-- =====================================================
CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(300) NOT NULL,
    subtitle VARCHAR(300),
    publication_year YEAR,
    pages INT,
    language VARCHAR(50) DEFAULT 'English',
    edition VARCHAR(50),
    description TEXT,
    category_id INT NOT NULL,
    publisher_id INT NOT NULL,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    price DECIMAL(10,2),
    location_shelf VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE RESTRICT,
    
    -- Business logic constraints
    CHECK (pages > 0),
    CHECK (total_copies >= 0),
    CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies),
    CHECK (price >= 0)
);

-- =====================================================
-- TABLE: book_authors (Many-to-Many relationship)
-- Purpose: Link books with their authors
-- =====================================================
CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    author_role ENUM('Primary Author', 'Co-Author', 'Editor', 'Translator') DEFAULT 'Primary Author',
    
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- =====================================================
-- TABLE: member_types
-- Purpose: Define different types of library members
-- =====================================================
CREATE TABLE member_types (
    type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    max_books_allowed INT NOT NULL DEFAULT 5,
    loan_duration_days INT NOT NULL DEFAULT 14,
    fine_per_day DECIMAL(5,2) NOT NULL DEFAULT 1.00,
    description TEXT
);

-- =====================================================
-- TABLE: members
-- Purpose: Store library member information
-- =====================================================
CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    membership_number VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Other'),
    member_type_id INT NOT NULL,
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date DATE NOT NULL,
    status ENUM('Active', 'Inactive', 'Suspended') DEFAULT 'Active',
    total_fines DECIMAL(10,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    FOREIGN KEY (member_type_id) REFERENCES member_types(type_id) ON DELETE RESTRICT,
    
    -- Business logic constraints
    CHECK (total_fines >= 0),
    CHECK (expiry_date > registration_date)
);

-- =====================================================
-- TABLE: staff
-- Purpose: Store library staff information
-- =====================================================
CREATE TABLE staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    position VARCHAR(100) NOT NULL,
    department VARCHAR(100),
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    status ENUM('Active', 'Inactive', 'On Leave') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Business logic constraints
    CHECK (salary >= 0)
);

-- =====================================================
-- TABLE: loans
-- Purpose: Track book borrowing transactions
-- =====================================================
CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    staff_id INT NOT NULL,
    loan_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date DATE NOT NULL,
    return_date DATE NULL,
    status ENUM('Active', 'Returned', 'Overdue', 'Lost') DEFAULT 'Active',
    fine_amount DECIMAL(10,2) DEFAULT 0.00,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE RESTRICT,
    
    -- Business logic constraints
    CHECK (due_date > loan_date),
    CHECK (return_date IS NULL OR return_date >= loan_date),
    CHECK (fine_amount >= 0)
);

-- =====================================================
-- TABLE: reservations
-- Purpose: Handle book reservations by members
-- =====================================================
CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date DATE NOT NULL,
    status ENUM('Active', 'Fulfilled', 'Cancelled', 'Expired') DEFAULT 'Active',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    
    -- Business logic constraints
    CHECK (expiry_date > reservation_date),
    
    -- Prevent duplicate active reservations
    UNIQUE KEY unique_active_reservation (member_id, book_id, status)
);

-- =====================================================
-- TABLE: fines
-- Purpose: Track all fines and payments
-- =====================================================
CREATE TABLE fines (
    fine_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    loan_id INT,
    fine_type ENUM('Overdue', 'Lost Book', 'Damage', 'Other') NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    description TEXT,
    fine_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    paid_date DATE NULL,
    status ENUM('Pending', 'Paid', 'Waived') DEFAULT 'Pending',
    staff_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Foreign key constraints
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE SET NULL,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE SET NULL,
    
    -- Business logic constraints
    CHECK (amount > 0),
    CHECK (paid_date IS NULL OR paid_date >= fine_date)
);

-- =====================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =====================================================

-- Books table indexes
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_category ON books(category_id);
CREATE INDEX idx_books_publisher ON books(publisher_id);

-- Members table indexes
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_members_membership_number ON members(membership_number);
CREATE INDEX idx_members_name ON members(last_name, first_name);

-- Loans table indexes
CREATE INDEX idx_loans_member ON loans(member_id);
CREATE INDEX idx_loans_book ON loans(book_id);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_due_date ON loans(due_date);

-- Authors table indexes
CREATE INDEX idx_authors_name ON authors(last_name, first_name);

-- =====================================================
-- TRIGGERS FOR BUSINESS LOGIC
-- =====================================================

-- Trigger to update available copies when a book is loaned
DELIMITER //
CREATE TRIGGER update_available_copies_on_loan
    AFTER INSERT ON loans
    FOR EACH ROW
BEGIN
    UPDATE books 
    SET available_copies = available_copies - 1 
    WHERE book_id = NEW.book_id;
END//
DELIMITER ;

-- Trigger to update available copies when a book is returned
DELIMITER //
CREATE TRIGGER update_available_copies_on_return
    AFTER UPDATE ON loans
    FOR EACH ROW
BEGIN
    IF OLD.status != 'Returned' AND NEW.status = 'Returned' THEN
        UPDATE books 
        SET available_copies = available_copies + 1 
        WHERE book_id = NEW.book_id;
    END IF;
END//
DELIMITER ;

-- Trigger to automatically update loan status to overdue
DELIMITER //
CREATE TRIGGER update_overdue_status
    BEFORE UPDATE ON loans
    FOR EACH ROW
BEGIN
    IF NEW.due_date < CURDATE() AND NEW.status = 'Active' THEN
        SET NEW.status = 'Overdue';
    END IF;
END//
DELIMITER ;

-- =====================================================
-- SAMPLE DATA INSERTION
-- =====================================================

-- Insert member types
INSERT INTO member_types (type_name, max_books_allowed, loan_duration_days, fine_per_day, description) VALUES
('Student', 5, 14, 1.00, 'Regular student membership'),
('Faculty', 10, 30, 0.50, 'Faculty and staff membership'),
('Premium', 15, 21, 0.75, 'Premium membership with extended privileges'),
('Guest', 2, 7, 2.00, 'Temporary guest membership');

-- Insert categories
INSERT INTO categories (category_name, description) VALUES
('Fiction', 'Novels, short stories, and fictional works'),
('Non-Fiction', 'Biographies, essays, and factual books'),
('Science & Technology', 'Scientific research, technology, and engineering'),
('History', 'Historical accounts and documentation'),
('Literature', 'Classic and contemporary literature'),
('Business', 'Business, economics, and management'),
('Education', 'Educational materials and textbooks'),
('Arts', 'Art, music, and creative works');

-- Insert publishers
INSERT INTO publishers (publisher_name, address, phone, email, website) VALUES
('Penguin Random House', '1745 Broadway, New York, NY 10019', '+1-212-782-9000', 'info@penguinrandomhouse.com', 'www.penguinrandomhouse.com'),
('HarperCollins', '195 Broadway, New York, NY 10007', '+1-212-207-7000', 'info@harpercollins.com', 'www.harpercollins.com'),
('Simon & Schuster', '1230 Avenue of the Americas, New York, NY 10020', '+1-212-698-7000', 'info@simonandschuster.com', 'www.simonandschuster.com'),
('McGraw-Hill Education', '2 Penn Plaza, New York, NY 10121', '+1-212-904-2000', 'info@mheducation.com', 'www.mheducation.com');

-- Insert authors
INSERT INTO authors (first_name, last_name, birth_date, nationality, biography) VALUES
('George', 'Orwell', '1903-06-25', 'British', 'English novelist and essayist, journalist and critic'),
('Jane', 'Austen', '1775-12-16', 'British', 'English novelist known for her wit and social commentary'),
('Mark', 'Twain', '1835-11-30', 'American', 'American writer, humorist, entrepreneur, publisher, and lecturer'),
('Virginia', 'Woolf', '1882-01-25', 'British', 'English writer, considered one of the most important modernist authors'),
('Ernest', 'Hemingway', '1899-07-21', 'American', 'American novelist, short story writer, and journalist');

-- Insert books
INSERT INTO books (isbn, title, publication_year, pages, category_id, publisher_id, total_copies, available_copies, price, location_shelf) VALUES
('978-0-452-28423-4', '1984', 1949, 328, 1, 1, 5, 5, 15.99, 'A-101'),
('978-0-14-143951-8', 'Pride and Prejudice', 1813, 432, 5, 1, 3, 3, 12.99, 'L-205'),
('978-0-486-40077-6', 'The Adventures of Tom Sawyer', 1876, 274, 1, 2, 4, 4, 9.99, 'A-150'),
('978-0-15-602732-3', 'To the Lighthouse', 1927, 209, 5, 3, 2, 2, 14.50, 'L-180'),
('978-0-684-80122-3', 'The Old Man and the Sea', 1952, 127, 1, 4, 6, 6, 11.99, 'A-175');

-- Insert book-author relationships
INSERT INTO book_authors (book_id, author_id, author_role) VALUES
(1, 1, 'Primary Author'),
(2, 2, 'Primary Author'),
(3, 3, 'Primary Author'),
(4, 4, 'Primary Author'),
(5, 5, 'Primary Author');

-- Insert staff
INSERT INTO staff (employee_id, first_name, last_name, email, phone, position, department, hire_date, salary) VALUES
('LIB001', 'Sarah', 'Johnson', 'sarah.johnson@library.edu', '+1-555-0101', 'Head Librarian', 'Administration', '2020-01-15', 65000.00),
('LIB002', 'Michael', 'Chen', 'michael.chen@library.edu', '+1-555-0102', 'Assistant Librarian', 'Circulation', '2021-03-20', 45000.00),
('LIB003', 'Emily', 'Rodriguez', 'emily.rodriguez@library.edu', '+1-555-0103', 'Reference Librarian', 'Reference', '2019-08-10', 50000.00);

-- Insert members
INSERT INTO members (membership_number, first_name, last_name, email, phone, address, date_of_birth, gender, member_type_id, expiry_date) VALUES
('MEM001', 'John', 'Doe', 'john.doe@email.com', '+1-555-1001', '123 Main St, City, State 12345', '1995-05-15', 'Male', 1, '2024-12-31'),
('MEM002', 'Alice', 'Smith', 'alice.smith@email.com', '+1-555-1002', '456 Oak Ave, City, State 12345', '1988-09-22', 'Female', 2, '2024-12-31'),
('MEM003', 'Bob', 'Wilson', 'bob.wilson@email.com', '+1-555-1003', '789 Pine Rd, City, State 12345', '1992-12-08', 'Male', 1, '2024-12-31');

-- =====================================================
-- USEFUL VIEWS FOR REPORTING
-- =====================================================

-- View for book availability
CREATE VIEW book_availability AS
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    c.category_name,
    p.publisher_name,
    b.total_copies,
    b.available_copies,
    (b.total_copies - b.available_copies) AS copies_on_loan
FROM books b
JOIN categories c ON b.category_id = c.category_id
JOIN publishers p ON b.publisher_id = p.publisher_id
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
WHERE ba.author_role = 'Primary Author';

-- View for active loans
CREATE VIEW active_loans AS
SELECT 
    l.loan_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.membership_number,
    b.title AS book_title,
    l.loan_date,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue,
    l.status
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books b ON l.book_id = b.book_id
WHERE l.status IN ('Active', 'Overdue');

-- View for member statistics
CREATE VIEW member_statistics AS
SELECT 
    m.member_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.membership_number,
    mt.type_name AS membership_type,
    COUNT(l.loan_id) AS total_books_borrowed,
    SUM(CASE WHEN l.status = 'Active' THEN 1 ELSE 0 END) AS current_loans,
    m.total_fines
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
JOIN member_types mt ON m.member_type_id = mt.type_id
WHERE m.status = 'Active'
GROUP BY m.member_id;

-- =====================================================
-- END OF LIBRARY MANAGEMENT SYSTEM DATABASE
-- =====================================================
