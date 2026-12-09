# EOS — Online Services Management System

**eSeva and Online Services Portal** built with Grails 8 / Spring Boot for citizen self-service, Agent center onboarding, Admin approvals, and Job Order management.

---

## 1. Overview & User Roles

The portal supports three user types (`User.userType` / `Role`):

| Role Code | Description | Registration & Access |
|---|---|---|
| **`ADMIN`** | System Administrator | Seeded via `BootStrap.groovy` / `database.sql`. Approves, rejects, disapproves, or deletes Agent shop registrations and can view all job orders. |
| **`USER`** | Agent / E-Sevai Shop Owner | Registers via **Agent Registration** (`/register?type=agent`), creating an `ESevaiShop` record and a `PENDING_APPROVAL` account until approved by an Admin. |
| **`CUSTOMER`** | Customer (or Shop Staff / Employee) | Self-registers via **Customer Registration** (`/register?type=customer`) with immediate `ACTIVE` status (`shop: null`), or can be created under a shop via `UserService.registerEmployee`. |

---

## 2. Key Features

### Home Portal (`/`)
* Full-width landing page with the **EOS** logo, **Online Services Management System** subtitle, and `Access • Apply • Track • Get Service` tagline.
* Global notification bell popup ([`_headerNotifications.gsp`](grails-app/views/shared/_headerNotifications.gsp)) with individual message close (`×`) buttons, **Mark all read**, and `sessionStorage` state sync across pages.
* Clickable profile menu (when signed in) with **Name**, **My Profile**, **Help**, and **Logout** (automatically closes on navigation / browser back).
* Live quick-service search filter, announcements, and support contact card.

### Dual-Section Login & Registration (`/login`, `/register`)
* **Login (`/login`)**: Dedicated **Agent Login** (default) and **Customer Login** sections (`?type=agent` / `?type=customer`), client-side field validation, server-side role-section matching (Admins can sign in from either section), and top-right toast notifications.
* **Registration (`/register`)**: Dedicated **Agent Registration** (Shop/Center Name, License No., Agent Name, Mobile, Email, Password) and **Customer Registration** (Full Name, Mobile, Email, Password) sections with password confirmation and top-right toast notifications.
* **Working Remember Me**:
  * On **Login**: Extends the session to 30 days, skips the 5-minute inactivity timeout, sets an HMAC-SHA256 `HttpOnly` `eos_remember_auth` cookie for persistent sign-in, and pre-fills the remembered identifier per section.
  * On **Register**: Saves non-password form details locally and sets remembered email cookies so `/login` pre-fills the registered email.

### Dashboard (`/dashboard`)
* Uniform EOS top bar, slide-out mobile sidebar drawer with backdrop, and 5-item sidebar order: **Home**, **Dashboard**, **Job Orders**, **My Services**, **Applications**.
* Role banner with **Create Job Order** action and a context-aware back button (navigates to `/` right after login, or returns to the previous page otherwise).
* Summary cards and (for `ADMIN`) the **E-Sevai Shop Approval Requests** table with status filter chips (`All`, `Pending`, `Approved`, `Rejected`) and `Approve`, `Reject`, `Disapprove`, and `Delete` actions.
* Success messages (`flash.message`) rendered as dismissible top-right toast notifications.

### Job Orders (`/job-orders`)
* Create new job orders (`Customer Name`, `Customer Mobile`, `Service Type`, `Service Fee`, `Priority`, `Remarks`).
* Filter by status (`ALL`, `PENDING`, `IN_PROGRESS`, `COMPLETED`), advance/cancel statuses, and delete orders.
* Access scoped by role: `ADMIN` sees all orders, shop users see orders for their `ESevaiShop`, and self-registered customers see their own orders.

### Profile (`/profile`)
* Displays **Account Details** (Full Name, Username, Email, Mobile, Role, Status, Last Login) and either **Center Details** (for Agents/Shop Staff) or **Portal Access Summary** (for Customers/Admin).

### Security & Auditing
* **Password Hashing**: `PBKDF2WithHmacSHA256` with per-user random salt (`UserService`).
* **Account Lockout**: Locks accounts for 15 minutes after 5 consecutive failed login attempts (`AuthService`).
* **Inactivity Timeout**: Logs out inactive users after 5 minutes (`UserActivityInterceptor`), bypassed when **Remember Me** is active.
* **Audit & History**: Records `LoginHistory` (`LOGIN` / `LOGIN_FAILURE`) and `AuditLog` (`PAGE_VIEW`, `USER_LOGIN`, `USER_LOGOUT`, `CUSTOMER_REGISTERED`, shop approvals/deletions, and job order creation).

---

## 3. Technology Stack

* **Framework**: Grails `8.0.0` (Spring Boot / Groovy, Java 17)
* **Security**: `org.apache.grails:grails-spring-security:8.0.0` + custom PBKDF2 & HMAC Remember-Me
* **ORM / Database**: Hibernate 5 / GORM + **MySQL 8.0+** (`mysql-connector-j:8.4.0`, `Esevai_db` at `localhost:3306`)
  * **Development & Test**: `dbCreate: update` (auto-creates `Esevai_db` if needed)
  * **Production**: `dbCreate: none` (override via `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`)
* **Frontend**: Responsive GSP views, Bootstrap Icons, `Inter` / `Plus Jakarta Sans` / `JetBrains Mono`

---

## 4. Database Schema (`Esevai_db`)

Defined in [`database.sql`](database.sql) (9 tables):

| Table Name | Purpose |
|---|---|
| `app_role` | Role definitions (`ADMIN`, `USER`, `CUSTOMER`). |
| `esevai_shop` | E-Sevai shop/center profile, license, subscription, and approval status. |
| `app_user` | User accounts, password hashes, status, `user_type`, OTP/lockout metadata, and `shop_id`. |
| `user_role` | Join table mapping `app_user` to `app_role`. |
| `active_session` | Active session tracking records. |
| `login_history` | Login success and failure audit trail (`ip_address`, `user_agent`). |
| `password_policy` | Password length/complexity and lockout policy rules. |
| `audit_log` | Navigation (`PAGE_VIEW`) and security/business event logs. |
| `job_order` | Service job orders linked to `esevai_shop` and `created_by`. |

---

## 5. Project Structure

```text
grails-app/
├── assets/images/
│   ├── eos-logo.png                # Application-wide EOS logo & favicon
│   ├── esevai-hero-banner.jpg      # Home hero banner image
│   └── favicon.ico
├── conf/
│   └── application.yml             # Grails, Spring Security & environment datasource config
├── controllers/
│   ├── com/esevai/
│   │   ├── AuthController.groovy           # Login, Remember Me, Logout
│   │   ├── HomeController.groovy           # Home, Dashboard, Profile, Shop Approvals
│   │   ├── JobOrderController.groovy       # Job Order CRUD & status updates
│   │   ├── UserActivityInterceptor.groovy  # Route guard, Remember Me restore, timeout, AuditLog
│   │   └── UserController.groovy           # Registration (Agent & Customer) & OTP endpoints
│   └── esevai/UrlMappings.groovy           # /, /dashboard, /profile, /job-orders, /login, /logout, /register
├── domain/com/esevai/                      # User, Role, UserRole, ESevaiShop, JobOrder, AuditLog, LoginHistory, ActiveSession, PasswordPolicy
├── init/esevai/BootStrap.groovy            # Seeds roles & default Admin user
├── services/com/esevai/                    # AuthService, UserService, EmailService
└── views/
    ├── auth/login.gsp
    ├── home/{index,dashboard,profile}.gsp
    ├── jobOrder/index.gsp
    ├── shared/_headerNotifications.gsp
    └── user/register.gsp
```

---

## 6. Seeded Account

`BootStrap.groovy` (and `database.sql`) seeds the core roles (`ADMIN`, `USER`, `CUSTOMER`) and the System Administrator account:

| Role | Username | Password |
|---|---|---|
| `ADMIN` | `admin` | `Admin@123` |

Additional **Agent** (`USER`) and **Customer** (`CUSTOMER`) accounts can be registered directly from `/register`.

---

## 7. Setup & Running

### Development & Test (MySQL 8.0+)
Ensure MySQL is running on `localhost:3306` (default credentials configured in `grails-app/conf/application.yml` for `Esevai_db`, with optional `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` overrides; `development` uses `dbCreate: update` with `createDatabaseIfNotExist=true`):

```powershell
# Windows
.\gradlew.bat bootRun
```

```bash
# Linux / macOS
./gradlew bootRun
```

Then open `http://localhost:8080/`.

### Production Mode (MySQL 8.0+)
1. Execute [`database.sql`](database.sql) in MySQL (`Esevai_db`) to create all 9 tables and initial seed data.
2. Configure `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` environment variables if overriding defaults.
3. Run with the `prod` environment:
   ```powershell
   .\gradlew.bat bootRun --args="--spring.profiles.active=production"
   ```

### Build / Compile Verification
```powershell
.\gradlew.bat compileGroovy compileGroovyPages
```
