# GardenConnect — Review 2 Calibration & Evaluation Guide

> **Review 2 Focus**: Project Structure & Planning, Database Design & Connectivity, UI/UX Aesthetics & Responsiveness, Code Quality, Teamwork & Collaboration, and Presentation Readiness.

---

## 1. Review 2 Checklist & Deliverables

| Deliverable | Location | Status |
|---|---|---|
| **Presentation Deck (HTML + 1-Click PDF Export)** | [docs/presentation/GardenConnect-Review2-Presentation.html](presentation/GardenConnect-Review2-Presentation.html) | Ready (11 widescreen slides with SVG diagrams) |
| **Project Structure & Setup README** | [README.md](../README.md) | Ready (Prerequisites, 1-click `start.bat`, manual Maven/Tomcat) |
| **Database Schema (3NF, 9 Tables)** | [database/schema.sql](../database/schema.sql) & [docs/database-schema.md](database-schema.md) | Ready (9 normalized InnoDB tables, FKs, CHECK constraints, indexes) |
| **Database Connectivity & Health Probe** | `DatabaseConfig.java` + `GET /health` (`HealthCheckController.java`) | Ready (HikariCP pool + JSON connectivity probe) |
| **UI/UX & Responsive Design System** | `src/main/webapp/assets/css/main.css` + Bootstrap 5.3 + JSP fragments | Ready (Botanical tokens, responsive breakpoints, collapsible mobile sidebars) |
| **Automated Unit Test Suite** | `src/test/java/com/gardenconnect/` | Ready (43/43 JUnit 5 + Mockito tests) |
| **Teamwork & Collaboration Docs** | [CONTRIBUTING.md](../CONTRIBUTING.md), [CHANGELOG.md](../CHANGELOG.md), Section 16 of [README.md](../README.md) | Ready (Branching workflow, PR checklist, module ownership) |

---

## 2. Marking Rubric Alignment

### A. Java GUI Based Projects Marking Rubric
1. **Servlet Implementation (10 Marks)**
   - **15 Jakarta Servlet 6.0 Controllers** inheriting from abstract `BaseController` (`forward()`, `redirect()`, flash messages, IP extraction, HTTP 403/404/500 handlers).
   - **5-Stage Ordered Filter Pipeline** in `web.xml`: `EncodingFilter` $\rightarrow$ `MaintenanceFilter` $\rightarrow$ `AuthenticationFilter` $\rightarrow$ `AuthorizationFilter` $\rightarrow$ `CsrfFilter`.
   - **Lifecycle Listeners**: `AppContextListener` (HikariCP + `AsyncActivityProcessor` + `MaintenanceScheduler`) and `SessionListener` (`AtomicInteger` active session tracking).
   - **Runtime Health Endpoint**: `GET /health` (`HealthCheckController`) returning live MySQL connectivity, active sessions, and async audit-logger metrics as JSON.

2. **Code Quality & Execution (5 Marks)**
   - Strict separation of concerns: `controller` $\rightarrow$ `service` $\rightarrow$ `dao` $\rightarrow$ `model`.
   - Javadoc documentation across public classes and methods; zero raw scriptlets (`<% ... %>`) in JSPs.
   - Smooth local execution via `start.bat` (auto-detects JDK, Maven, Tomcat 10.1, MySQL 8.0, seeds DB, deploys WAR) or `mvn clean package`.

3. **Innovation / Extra Effort (2 Marks)**
   - **Producer-Consumer Async Audit Logger** (`AsyncActivityProcessor` using `LinkedBlockingQueue`, `ExecutorService`, `AtomicInteger`, `ConcurrentHashMap`).
   - **Constant-Time CSRF Validation** (`MessageDigest.isEqual`) + **jBCrypt** cost-12 password hashing.
   - **Chart.js Interactive Admin Analytics** + **Live `/health` JSON endpoint** + **Self-contained 16:9 Presentation Deck**.

---

### B. Java Web Based Projects Marking Rubric
1. **Code Quality & Testing (10 Marks)**
   - **43/43 Passing JUnit 5 + Mockito Unit Tests** covering validation (`ValidationUtilTest`: 24), project business rules (`ProjectServiceTest`: 5), moderation (`ModerationServiceTest`: 4), security (`PasswordHasherTest`: 4), pagination (`PaginationUtilTest`: 4), and concurrency (`AsyncActivityProcessorTest`: 2).
   - 100% `PreparedStatement` parameterization, try-with-resources resource management, and explicit ACID transaction boundaries.

2. **Teamwork & Collaboration (5 Marks)**
   - Standardized Git branching (`main`, `develop`, `feature/*`, `fix/*`), Conventional Commits, Pull Request review checklist (`CONTRIBUTING.md`), and semantic release history (`CHANGELOG.md`).
   - Clear modular package boundaries enabling parallel development across Database/DAO, Service/Security, Servlets/Filters, and UI/JSP teams.

3. **Innovation / Extra Effort (2 Marks)**
   - Same high-impact engineering extras above, plus responsive mobile-collapsible portal sidebars and custom Botanical Design System.

---

## 3. Exporting the Presentation to PDF / PPTX

1. Open [docs/presentation/GardenConnect-Review2-Presentation.html](presentation/GardenConnect-Review2-Presentation.html) in Chrome or Edge.
2. Click the **"Save as PDF"** button in the top-right toolbar (or press `Ctrl+P`).
3. Choose **Save as PDF**, set **Margins: None**, and enable **Background graphics**.
4. Every slide is pre-formatted to 16:9 widescreen (`13.333in x 7.5in`) for crisp PDF submission.

