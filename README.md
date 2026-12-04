# Chapter & Co. Library Management System

Library portal and REST API built with Node.js, Express, and MySQL. The Home, Login, Register, Student, and Admin pages are served by the same Express app.

## Requirements

- Node.js 20 or newer
- MySQL 8 or compatible
- MySQL account with permission to create/use the application database and tables

## Setup and run

1. Install dependencies: `npm install` (or `npm.cmd install` in Windows PowerShell).
2. Connect to MySQL Workbench as an administrator and run `schema.sql` to create the `library_management` database, session table, student tables, catalog, loans, and fines.
3. Still as an administrator, create a local app user. Replace the password locally; do not commit it or share it:

   ```sql
   CREATE USER IF NOT EXISTS 'library_app'@'127.0.0.1'
     IDENTIFIED BY 'REPLACE_WITH_A_LONG_RANDOM_PASSWORD';
   GRANT SELECT, INSERT, UPDATE, DELETE
     ON library_management.*
     TO 'library_app'@'127.0.0.1';
   ```

4. Copy `.env.example` to `.env` and set `DB_HOST=127.0.0.1`, `DB_PORT=3306`, `DB_USER=library_app`, `DB_PASSWORD` to the password you just chose, and `DB_NAME=library_management`. Set `ADMIN_USERNAME` and `ADMIN_PASSWORD` for the Admin dashboard.
5. Generate a unique session secret with `node -e "console.log(require('node:crypto').randomBytes(48).toString('hex'))"` and set it as `SESSION_SECRET`.
6. Start the app with `npm start` (or `npm.cmd start` in Windows PowerShell).
7. Open `http://localhost:3002/` for Home, `http://localhost:3002/login/` to sign in, `http://localhost:3002/register/` to register, or `http://localhost:3002/Admin/` for the administrator module.

Before starting the app, create a local MySQL account with access to the already-created `library_management` database, then put its credentials in `.env`. The `.env.example` defaults to port `3002` because ports `3000` and `3001` are occupied in the current VS Code environment; change `PORT` only if you choose another free port.

Open the login page from the URL printed by `npm start`; do not open it using `file://`, VS Code Live Server, or a different port. The frontend calls same-origin `/api` endpoints and relies on the Express session cookie. Local HTTP on `localhost` uses a non-secure cookie; production HTTPS enables `Secure` cookies and proxy trust.

For local development only, MySQL RSA public-key retrieval is enabled when `DB_HOST` is a loopback address, which supports the default `caching_sha2_password` plugin without enabling retrieval for remote hosts or production. For a remote database, configure verified TLS with `DB_SSL_CA` pointing to the trusted CA certificate.

If a student page is opened on local port `3000`, it redirects to the matching Express page on port `3002`; API paths stay same-origin. For other ports, stop using Live Server, run `npm.cmd start`, and open the Express URL printed in the terminal (default `http://localhost:3002/`). A non-JSON 404 means the page is still being served by a different web server.

The public pages remain available if MySQL is unavailable; API requests return `503` until the database and schema are ready. If MySQL reports `ER_ACCESS_DENIED_ERROR`, verify that the `.env` username/password match an account allowed from the configured host. If startup reports `EADDRINUSE`, the app is already running on that port; stop the existing server in its terminal before starting another copy. If the login page cannot load a CSRF token, read the API error shown on the page and the MySQL error in the server terminal. Confirm `schema.sql` has been applied. The Student Portal at `/Student/` requires an authenticated student session. Existing HTML/CSS has been preserved; its JavaScript now reads and updates the API rather than browser demo storage.

## API

Student routes require a student session, and `/api/admin/*` routes require a separate administrator session. State-changing requests require the CSRF token from `GET /api/csrf-token` in the `X-CSRF-Token` header. Admin login also requires this token.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| GET | `/api/csrf-token` | Start a secure session and obtain a CSRF token |
| POST | `/api/register` | Register a student with full name and course details, then start a session |
| POST | `/api/login` | Authenticate a student or administrator and route to the matching portal |
| GET | `/api/me` | Get the current student session identity |
| POST | `/api/logout` | End the current student or admin session |
| GET | `/api/student/dashboard` | Dashboard totals and upcoming due dates |
| GET / PUT | `/api/student/profile` | Read or update the signed-in student's profile |
| GET | `/api/books?title=&author=&category=` | Search the book catalog |
| GET | `/api/books/:bookId` | Get book details |
| GET | `/api/books/:bookId/availability` | Check available copies |
| GET | `/api/loans` | Borrowing history and active loans |
| POST | `/api/loans/issue` | Issue an available book |
| POST | `/api/loans/:loanId/return` | Return a book and calculate any overdue fine |
| GET | `/api/fines` | Get pending/paid fines and current overdue accruals |
| POST | `/api/fines/:fineId/pay-demo` | Record a development-only demo payment |
| GET | `/api/admin/me` | Get the current admin session identity |
| GET | `/api/admin/dashboard` | Admin overview totals |
| GET / POST / PUT / DELETE | `/api/admin/books` | List, add, update, and delete books |
| GET / POST / PUT | `/api/admin/students` | List, add, and update students |
| GET | `/api/admin/students/:studentId/loans` | View a student's borrowing history |
| GET / POST | `/api/admin/loans` | List transactions or issue a book |
| POST | `/api/admin/loans/:loanId/return` | Return a book and calculate overdue fines |
| GET | `/api/admin/overdue` | List overdue books |
| GET / PATCH | `/api/admin/fines` | View fines or update fine status |
| GET | `/api/admin/reports?type=books\|students\|transactions` | Retrieve report data for print/PDF |

The local Admin account is stored in the ignored `.env` file. The default development password is not permitted in production; configure a unique admin password of at least 12 characters there. Issuing and returning use MySQL transactions and row locks. Student passwords are bcrypt-hashed, SQL uses prepared statements, sessions are stored in MySQL, and student routes enforce student-role authorization. Self-registration validates the student ID format but does not verify it against an official roster; connect registration to your institution's roster or invitation process before relying on it for identity verification.

The Pay Now interface is a demonstration only. Development mode can mark an existing fine paid with payment method `demo`; production mode refuses this endpoint. Configure a real payment provider and trusted payment confirmation flow before collecting or recording actual payments.

## Tests

Run `npm test` for the API integration test. To run it, first create a separate test database and install the schema there. When applying `schema.sql` to that database, remove or adjust its initial `CREATE DATABASE` and `USE library_management;` statements; the unmodified file targets the regular `library_management` database. Set `TEST_DB_NAME` (for example, `library_management_test`) in `.env`; it must contain `test` and differ from `DB_NAME`. Use a MySQL account that can access both configured databases. The test only inserts/deletes uniquely named fixture records and never clears the database. If `TEST_DB_NAME` is not set, the integration test is skipped.

In production, set `NODE_ENV=production`, use HTTPS, use a unique `SESSION_SECRET` of at least 32 characters, and use a least-privilege MySQL account.
