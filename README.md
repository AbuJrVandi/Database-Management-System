# Library Management System Database

## Project Title
**Complete Library Management System Database**

## Description
This project implements a comprehensive database management system for a library using MySQL. The system manages books, members, staff, loans, reservations, and fines with proper relational database design principles.

### Key Features
- **Book Management**: Track books, authors, publishers, and categories
- **Member Management**: Handle different membership types with varying privileges
- **Loan System**: Complete borrowing and returning workflow
- **Reservation System**: Allow members to reserve books
- **Fine Management**: Automatic fine calculation and tracking
- **Staff Management**: Track library staff and their roles
- **Reporting Views**: Pre-built views for common queries

### Database Schema Overview
The database consists of 11 main tables with proper relationships:

1. **categories** - Book categories/genres
2. **publishers** - Publisher information
3. **authors** - Author details
4. **books** - Book catalog with inventory tracking
5. **book_authors** - Many-to-many relationship between books and authors
6. **member_types** - Different membership categories
7. **members** - Library member information
8. **staff** - Library staff details
9. **loans** - Book borrowing transactions
10. **reservations** - Book reservation system
11. **fines** - Fine tracking and payment records

### Relationships Implemented
- **One-to-Many (1:M)**:
  - Categories → Books
  - Publishers → Books
  - Member Types → Members
  - Members → Loans
  - Books → Loans
  - Staff → Loans

- **Many-to-Many (M:M)**:
  - Books ↔ Authors (via book_authors junction table)

- **One-to-One (1:1)**:
  - Each loan can have one associated fine record

## How to Setup/Run the Project

### Prerequisites
- MySQL Server (version 5.7 or higher)
- MySQL client or GUI tool (MySQL Workbench, phpMyAdmin, etc.)

### Installation Steps

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd library-management-system
   ```

2. **Import the database**
   
   **Option A: Using MySQL Command Line**
   ```bash
   mysql -u your_username -p < library_management_system.sql
   ```
   
   **Option B: Using MySQL Workbench**
   - Open MySQL Workbench
   - Connect to your MySQL server
   - Go to File → Open SQL Script
   - Select `library_management_system.sql`
   - Execute the script

3. **Verify Installation**
   ```sql
   USE library_management_system;
   SHOW TABLES;
   ```

### Sample Queries to Test the System

```sql
-- View all available books
SELECT * FROM book_availability;

-- Check active loans
SELECT * FROM active_loans;

-- View member statistics
SELECT * FROM member_statistics;

-- Find overdue books
SELECT * FROM active_loans WHERE days_overdue > 0;

-- Search books by author
SELECT b.title, CONCAT(a.first_name, ' ', a.last_name) AS author
FROM books b
JOIN book_authors ba ON b.book_id = ba.book_id
JOIN authors a ON ba.author_id = a.author_id
WHERE a.last_name LIKE '%Orwell%';
```

## Entity Relationship Diagram (ERD)

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│ categories  │    │ publishers  │    │ member_types│
│             │    │             │    │             │
│ category_id │────│ publisher_id│    │ type_id     │
│ category_name│   │ publisher_name   │ type_name   │
└─────────────┘    └─────────────┘    └─────────────┘
       │                   │                   │
       │                   │                   │
       ▼                   ▼                   ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   books     │    │   authors   │    │   members   │
│             │    │             │    │             │
│ book_id     │    │ author_id   │    │ member_id   │
│ title       │    │ first_name  │    │ first_name  │
│ isbn        │    │ last_name   │    │ last_name   │
│ category_id │    └─────────────┘    │ member_type_id
│ publisher_id│           │           └─────────────┘
└─────────────┘           │                   │
       │                  │                   │
       │         ┌─────────────┐              │
       │         │book_authors │              │
       └─────────│             │              │
                 │ book_id     │              │
                 │ author_id   │              │
                 └─────────────┘              │
                                              │
┌─────────────┐                              │
│    staff    │                              │
│             │                              │
│ staff_id    │                              │
│ first_name  │                              │
│ last_name   │                              │
└─────────────┘                              │
       │                                     │
       │              ┌─────────────┐        │
       └──────────────│    loans    │────────┘
                      │             │
                      │ loan_id     │
                      │ member_id   │
                      │ book_id     │
                      │ staff_id    │
                      │ loan_date   │
                      │ due_date    │
                      └─────────────┘
                             │
                      ┌─────────────┐
                      │    fines    │
                      │             │
                      │ fine_id     │
                      │ member_id   │
                      │ loan_id     │
                      │ amount      │
                      └─────────────┘
```

## Database Features

### Constraints Implemented
- **Primary Keys**: All tables have auto-incrementing primary keys
- **Foreign Keys**: Proper referential integrity with CASCADE and RESTRICT options
- **Unique Constraints**: ISBN, email addresses, membership numbers
- **Check Constraints**: Business logic validation (positive amounts, valid dates)
- **NOT NULL**: Required fields properly marked

### Triggers
- Automatic update of available book copies on loan/return
- Automatic overdue status updates
- Business logic enforcement

### Indexes
- Performance optimization on frequently queried columns
- Composite indexes for name searches
- Status and date-based indexes for reporting

### Views
- **book_availability**: Real-time book availability status
- **active_loans**: Current active and overdue loans
- **member_statistics**: Member borrowing statistics

## Sample Data
The database includes sample data for testing:
- 4 member types (Student, Faculty, Premium, Guest)
- 8 book categories
- 4 publishers
- 5 authors and books
- 3 staff members
- 3 library members

## Technical Specifications
- **Database Engine**: MySQL 5.7+
- **Character Set**: UTF-8
- **Storage Engine**: InnoDB (default)
- **Referential Integrity**: Enforced through foreign keys
- **Data Validation**: Check constraints and triggers

## Future Enhancements
- Add book review and rating system
- Implement digital resource management
- Add notification system for due dates
- Create web-based interface
- Add reporting dashboard
- Implement barcode scanning integration

---

**Author**: Database Management System Project  
**Created**: 2025  
**Database**: MySQL  
**Purpose**: Academic project demonstrating complete database design and implementation
