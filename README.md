# E-Sevai Portal - Authentication & Onboarding Module

**Integrated Application Flow – User Onboarding, Shop Registration & Role-Based Access**

Aligned directly with **Section 1 (User Registration & Approval)** and **Section 2 (Existing User Login)** of the Integrated Application Flow.

---

## 1. Overview & Architecture

This module implements the complete authentication and access management foundation for the **E-Sevai Portal**, connecting the 3 user types:

1. **`ADMIN` (System Administrator)**: Oversees shop approvals, platform security, and audit trails.
2. **`USER` (E-Sevai Shop Owner)**: Registers their shop/center, completes verification, and manages service operations.
3. **`CUSTOMER` (Shop Employee / Operator)**: Counter staff employed by the E-Sevai shop owner who handles day-to-day citizen service execution.

### Technology Stack
* **Framework**: Grails 8.0.0 / Spring Boot
* **Security**: Grails Spring Security Core & PBKDF2WithHmacSHA256 salted password hashing
* **Database**: MySQL 8.0+ (Database: `esevai_db`, InnoDB, UTF-8mb4)
* **ORM**: Hibernate 5 / GORM (`dbCreate: update`)
* **Session Security**: 5-minute inactivity session timeout with mandatory OTP re-authentication
* **Frontend**: Responsive GSP templates with built-in Dark/Light theme switching

---

## 2. Database Schema (`esevai_db`)

The database contains **only** the clean, dedicated authentication and shop profile tables (with zero leftover grievance or money lender artifacts):

| Table Name | Description |
|---|---|
| **`app_role`** | Role master table (`ADMIN`, `USER`, `CUSTOMER`). |
| **`esevai_shop`** | E-Sevai shop entity (name, license, owner, district, subscription status, approval status). |
| **`app_user`** | User account credentials, OTP flags, 2FA status, and shop foreign key. |
| **`user_role`** | Many-to-many join table mapping users to roles. |
| **`active_session`** | Real-time concurrent login and active session tracking. |
| **`login_history`** | Audit trail of all login successes and failures (IP address, user agent, timestamp). |
| **`password_policy`** | Password complexity, expiry, and lockout configuration rules. |
| **`audit_log`** | Interceptor audit log tracking user navigation and critical security events. |

---

## 3. Seed Accounts for Evaluation

The system comes pre-configured with test accounts for each role:

| Role Code | User Description | Username | Password | Linked Shop |
|---|---|---|---|---|
| **`ADMIN`** | Portal Administrator | `admin` | `Admin@123` | *Super Admin Console* |
| **`USER`** | E-Sevai Shop Owner | `owner@esevai.com` | `Owner@123` | Chennai Central E-Sevai Maiyam |
| **`CUSTOMER`** | Shop Staff / Employee | `employee@esevai.com` | `Employee@123` | Chennai Central E-Sevai Maiyam |

---

## 4. Setup & Running Instructions

### Option 1: Automatic Table Creation (Easiest)
Make sure `esevai_db` exists in MySQL:
```sql
CREATE DATABASE IF NOT EXISTS esevai_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Run the application:
```bash
# Windows
.\gradlew.bat bootRun

# Linux / macOS
./gradlew bootRun
```
Hibernate GORM will automatically create all 8 tables, and `BootStrap.groovy` will seed the 3 test users and demo shop.

### Option 2: Pre-load via MySQL Workbench
You can also execute the included [`database.sql`](database.sql) script directly in MySQL Workbench:
1. Open MySQL Workbench.
2. Click **File** ➔ **Open SQL Script...** (Ctrl+O) ➔ choose `D:\Projects\esevai\database.sql`.
3. Click the **lightning bolt icon (⚡)** to execute.
4. Refresh the SCHEMAS panel to inspect all tables and pre-loaded accounts.

---

## 5. Testing the Flows

* **Login Page**: `http://localhost:8080/auth/login`
* **Shop Registration (Section 1 Flowchart)**: `http://localhost:8080/register`
* **Inactivity Session Timeout**: Log in and stay inactive for 5 minutes; you will automatically be redirected to the OTP security check.
* **Console OTP Logging**: Whenever an OTP is generated (login 2FA or registration), it is printed directly to the server terminal console for testing.
