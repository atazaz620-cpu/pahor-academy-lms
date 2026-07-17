# 🎓 Pahor Academy LMS

A complete, production-ready **Learning Management System** built for academies with ~250–500 students. Three role-based portals — **Admin**, **Teacher**, and **Student** — cover course management, attendance, monthly fee tracking, assessments/results, and notifications.

**Stack:** HTML5 · CSS3 · Bootstrap 5 · Vanilla JavaScript (frontend) · Node.js · Express.js · MySQL (backend) · JWT + bcrypt auth · Clean MVC architecture.

---

## 📁 Project Structure

```
pahor-academy-lms/
├── backend/
│   ├── config/db.js              # MySQL connection pool
│   ├── controllers/              # Business logic (Controller layer)
│   ├── models/                   # Raw-SQL data access layer (Model layer)
│   ├── routes/                   # Express route definitions
│   ├── middleware/                # auth (JWT), role guard, validation, error handler
│   ├── utils/seedPasswords.js    # One-time demo-password hash utility
│   ├── server.js                 # App entrypoint
│   ├── package.json
│   └── .env.example
├── frontend/
│   ├── index.html                # Login page (entry point)
│   ├── admin/                    # Admin portal (dashboard, students, teachers, courses, fees, notifications)
│   ├── teacher/                  # Teacher portal (dashboard, students, attendance, fees, results)
│   ├── student/                  # Student portal (single unified dashboard)
│   └── assets/
│       ├── css/style.css         # Shared premium theme (View layer)
│       └── js/api.js             # Shared API client, auth guard, UI helpers
├── database/
│   └── schema.sql                # Full normalized schema + seed data
└── README.md
```

This follows an **MVC** pattern on the backend (Models = `/models`, Views = JSON API responses consumed by the frontend, Controllers = `/controllers`), with the frontend acting as a separate, decoupled single-page-per-route client that talks to the REST API.

---

## ✅ Features

### Admin Portal
- Dashboard with KPI cards (students, teachers, courses, fees collected/pending, attendance %) and charts (fee trend, class distribution)
- Full CRUD: Students, Teachers, Courses
- Fee record generation + payment tracking (paid / unpaid / partial)
- Notification broadcast system (target all / admin / teacher / student)

### Teacher Portal
- Dashboard with course & assessment summary
- Student search across the academy
- Attendance marking per course/date (present / absent / leave), editable same-day
- Monthly fee collection with paid/unpaid tracking
- Create quizzes/exams/assignments and upload/edit results per student

### Student Portal
- Unified dashboard: profile, attendance % + breakdown chart, fee history, assessment results, notifications

### Platform-wide
- JWT authentication + bcrypt password hashing
- Role-based route protection (backend middleware + frontend guards)
- RESTful JSON API with centralized error handling & validation (`express-validator`)
- Responsive, animated, professional Bootstrap 5 UI with a reusable sidebar/topbar shell, searchable tables, modals, and toasts
- Normalized MySQL schema (3NF) with foreign keys and cascading deletes where appropriate

---

## 🛠️ Setup Instructions

### 1. Prerequisites
- Node.js 18+
- MySQL 8.0+

### 2. Database Setup
```bash
mysql -u root -p < database/schema.sql
```
This creates the `pahor_academy_lms` database, all tables, and seed data (2 teachers, 2 students, 2 courses, sample attendance/fees/results).

### 3. Backend Setup
```bash
cd backend
npm install
cp .env.example .env
# Edit .env with your MySQL credentials and a strong JWT_SECRET

# One-time: generate real bcrypt hashes for the demo accounts
npm run seed:passwords

npm run dev        # development (nodemon, auto-reload)
# or
npm start          # production
```
The API runs at `http://localhost:5000` by default. Verify with: `GET http://localhost:5000/api/health`.

### 4. Frontend Setup
The frontend is plain static HTML/CSS/JS — no build step required.

- Open `frontend/assets/js/api.js` and confirm `API_BASE_URL` matches your backend address (default `http://localhost:5000/api`).
- Serve the `frontend/` folder with any static server, e.g.:
```bash
cd frontend
npx serve .
# or use the VS Code "Live Server" extension
```
- Visit the served URL (e.g. `http://localhost:5500/index.html`).

### 5. Demo Login Credentials
All demo accounts use the password: **`Password123!`**

| Role    | Email                              |
|---------|-------------------------------------|
| Admin   | admin@pahoracademy.com              |
| Teacher | ahmad.teacher@pahoracademy.com      |
| Teacher | sara.teacher@pahoracademy.com       |
| Student | bilal.student@pahoracademy.com      |
| Student | ayesha.student@pahoracademy.com     |

---

## 🔌 Key API Endpoints

| Method | Endpoint                              | Access          | Description                     |
|--------|-----------------------------------------|-----------------|----------------------------------|
| POST   | `/api/auth/login`                       | Public          | Login, returns JWT              |
| POST   | `/api/auth/register`                    | Admin           | Create admin/teacher/student     |
| GET    | `/api/students`                         | Admin, Teacher  | List/search students             |
| POST   | `/api/students`                         | Admin           | Create student                   |
| GET    | `/api/students/me/dashboard`            | Student         | Own profile + attendance + fees + results |
| GET    | `/api/teachers`                         | Admin           | List/search teachers             |
| GET    | `/api/courses`                          | Authenticated   | List courses                     |
| POST   | `/api/attendance`                       | Teacher         | Mark bulk attendance             |
| GET    | `/api/fees`                             | Admin, Teacher  | List/filter fee records          |
| PUT    | `/api/fees/:id/pay`                     | Admin, Teacher  | Collect a payment                |
| POST   | `/api/assessments`                      | Teacher         | Create quiz/exam/assignment      |
| POST   | `/api/assessments/:id/results`          | Teacher         | Bulk upload results              |
| GET    | `/api/results/me`                       | Student         | Own results                      |
| POST   | `/api/notifications`                    | Admin, Teacher  | Broadcast notification           |
| GET    | `/api/dashboard/admin`                  | Admin           | KPI + chart data                 |

All protected routes require header: `Authorization: Bearer <token>`.

---

## 🔒 Security Notes
- Passwords are hashed with bcrypt (10 salt rounds); plaintext passwords are never stored or logged.
- JWT tokens expire (`JWT_EXPIRES_IN`, default 7 days) and are verified on every protected request.
- `helmet` sets secure HTTP headers; `cors` restricts allowed origins via `CLIENT_ORIGIN`.
- All SQL queries use parameterized/named placeholders (`mysql2` — no string concatenation), preventing SQL injection.
- Role checks are enforced server-side (`authorize()` middleware) — frontend guards are a UX convenience only, not the security boundary.

---

## 🚀 Suggested Next Steps for Production
- Add refresh tokens / token rotation and rate limiting on `/api/auth/login`.
- Add file uploads (student/teacher avatars, assignment attachments) via a storage service (S3, etc.).
- Add automated tests (Jest + Supertest for API, Playwright/Cypress for UI flows).
- Add pagination to large list endpoints (students, fees) once enrollment grows well beyond 500.
- Add a proper email service integration for fee reminders and result notifications.
- Containerize with Docker Compose (app + MySQL) for one-command local spin-up.

---

## 📄 License
MIT — free to use and modify for your academy.
