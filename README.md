# UTEP EHR: Teaching Electronic Health Record

A web-based electronic health record (EHR) built for teaching at UTEP. Instructors in Nursing, Pharmacy, and Physical Therapy build patient cases and assign them to students in their courses. Students chart the case (clinical notes, medical history, medications) and submit it for grading. Instructors review, score against a rubric, and publish grades. The system also includes a front desk portal for check-ins and room assignments, a read-only patient portal, and admin audit logs for note access and deletions.

<!-- TODO: fill in the team/course section at the bottom -->
**Live site:** https://ehr-frontend-dy43.onrender.com

| Production | URL |
|---|---|
| Frontend | https://ehr-frontend-dy43.onrender.com |
| Backend API | https://ehr-backend-ohio.onrender.com (health check: [`/health`](https://ehr-backend-ohio.onrender.com/health)) |
| Database | Supabase Postgres: `aws-0-us-east-2.pooler.supabase.com:5432`, database `postgres` ([dashboard](https://supabase.com/dashboard/project/qrsszxfqhwgzdhciyyek)) |

---

## Contents

- [Features](#features)
- [Tech stack](#tech-stack)
- [Architecture](#architecture)
- [Project structure](#project-structure)
- [Roles and permissions](#roles-and-permissions)
- [Running locally (Docker)](#running-locally-docker)
- [Demo logins](#demo-logins)
- [Tests](#tests)
- [Configuration (environment variables)](#configuration-environment-variables)
- [Deployment](#deployment)
- [Database access](#database-access)
- [Security](#security)
- [Local development without Docker](#local-development-without-docker)
- [Known limitations](#known-limitations)
- [Team](#team)

---

## Features

### Teaching workflow
- **Courses**: instructors create courses and enroll students; active courses are listed first. Students can be enrolled in bulk from the roster.
- **Student batch import**: create many student accounts at once from a CSV (columns `FirstName`, `LastName`, `Discipline`, and `Email` or `UserPrincipalName`; up to 500 rows).
- **Case builder**: instructors write a case around a patient, attach a rubric, and assign it to enrolled students as `practice` or `graded`.
- **Case workspace**: students open an assigned case, chart it, and submit it. Notes autosave while the student works.
- **Review and grading**: instructors review submissions, give feedback, score each rubric item, and publish the grade. Students only see grades once they are published.
- **Progress tracking**: instructors see every student's status across their assignments.

### Clinical chart
- **Patients**: demographics, an allergy banner on every chart page, medical and family history, and medications (with drug and dose autocomplete).
- **Clinical notes**: several note formats, each with its own fields and privacy rules (see [Clinical note types](#clinical-note-types)). Notes keep a full version history, and signed notes are locked: changes can only be made through a dated addendum.
- **Scheduling, billing, insurance**: appointments, billing charges, and patient insurance records.
- **Providers and rooms**: the provider directory and clinic rooms.

### Front desk portal
- Check patients in (and register new patients), manage the waiting list, put patients in rooms on the room board, and discharge them.
- Check-in status flow: `waiting` → `roomed` → `done` (or `cancelled`).

### Patient portal
- Patients sign in on the same login page and see only their own record, read-only: home, appointments, history, health summary, results, and billing.
- Staff create or manage a patient's portal login from the patient's chart. New patients get a portal login when they are registered.

### Administration and audit
- **Staff and accounts**: create staff and students, assign roles, departments, and disciplines.
- **Audit Log** (admin only), with two tabs:
  - **Note access log**: every request on a clinical note (views, edits, archives, and refused attempts), with who, which note and patient, and the result. Attempts on mental health notes are flagged.
  - **Deletion log**: every DELETE request, with who sent it, what object it targeted (including the object's details), and how it ended (`deleted`, `denied`, `not_found`, `conflict`, `rejected`, `error`).

### Clinical note types

Defined in `backend/app/note_templates.py` and served at `GET /note-templates`. The frontend builds its template picker from this list.

| Note type | Sensitivity | Who can open it | Patient portal |
|---|---|---|---|
| SOAP note | baseline | anyone whose role grants note access | shown once signed |
| Progress Note | baseline | anyone whose role grants note access | shown once signed |
| Nursing Shift Note | baseline | anyone whose role grants note access | shown once signed |
| PT Assessment | baseline | anyone whose role grants note access | shown once signed |
| Discharge Summary | baseline | anyone whose role grants note access | shown once signed |
| Psychiatry Note | sensitive | matching discipline **and** involved with the patient (care team) | only after a clinician releases it |
| Psychotherapy Note (process note) | psychotherapy | author only | never |
| SUD Treatment Note (42 CFR Part 2) | part2 | care team; disclosure requires patient consent | shown once signed |

Every note type is role-checked, written to the note access log on each view or change, and locked once signed.

---

## Tech stack

| Layer | Technology |
|---|---|
| Frontend | React 18, TypeScript 5, Vite 5, served by nginx (Docker) or Render static hosting |
| Backend | Python 3.12, FastAPI 0.115, SQLAlchemy 2.0, Pydantic 2, Uvicorn |
| Database | SQL Server 2022 (local Docker, Azure SQL backup) or PostgreSQL 16 (Supabase, production) |
| Auth | bcrypt password hashes, server-side sessions in an HTTP-only cookie, optional Duo Universal Prompt two-factor |
| Testing | pytest and httpx (backend API), Vitest (frontend page-access rules) |
| Hosting | Render (backend web service and frontend static site, Ohio region) and Supabase Postgres (AWS us-east-2) |
| Local tools | Docker Compose, CloudBeaver (web DB GUI) |

---

## Architecture

```
                 Browser
                    │
                    ▼
  ┌──────────────────────────────────┐
  │ Frontend (React + Vite)          │   Render static site / nginx :3000 locally
  │ /api/* is proxied to the backend │   (same origin, so the session cookie works)
  └────────────────┬─────────────────┘
                   ▼
  ┌──────────────────────────────────┐
  │ Backend (FastAPI)                │   Render web service / :8000 locally
  │ middleware: request protection,  │
  │ deletion audit, note access log  │
  │ routers → crud → SQLAlchemy      │
  └────────────────┬─────────────────┘
                   ▼
  ┌──────────────────────────────────┐
  │ Database                         │   Supabase Postgres (production)
  │ schema "dbo"                     │   SQL Server 2022 (local Docker)
  └──────────────────────────────────┘   Azure SQL (backup)
```

One set of SQLAlchemy models works with both SQL Server and Postgres. `DB_DIALECT` picks the driver (`pyodbc` or `psycopg`), and on Postgres the table names are sent unquoted so they match case-insensitively, the same way SQL Server does.

---

## Project structure

```
repo/
├── docker-compose.yml        # local stack: db, db-init, backend, frontend, cloudbeaver, tests
├── render.yaml               # Render Blueprint: production backend + frontend
│
├── frontend/                 # React + TypeScript (Vite)
│   ├── nginx.conf            # serves the built app in Docker
│   └── src/
│       ├── App.tsx           # top-level layout and page switching
│       ├── access.ts         # which role sees which page (unit-tested in access.test.ts)
│       ├── api/              # one file per backend resource (fetch calls)
│       ├── hooks/            # state + data-fetching logic, one hook per resource
│       ├── components/       # pages and UI, one folder per feature, each with its own CSS
│       └── styles/           # theme.css (UTEP colors and design tokens), shared styles
│
├── backend/                  # FastAPI + SQLAlchemy
│   ├── app/
│   │   ├── main.py           # creates the app, registers middleware and routers
│   │   ├── database.py       # DB connection for SQL Server or Postgres
│   │   ├── note_templates.py # clinical note types, fields, and privacy rules
│   │   ├── models/           # one file per DB table (SQLAlchemy classes)
│   │   ├── schemas/          # request/response shapes (Pydantic)
│   │   ├── crud/             # DB queries, one file per resource
│   │   ├── routers/          # API endpoints, one file per resource
│   │   └── security/         # sessions, permissions, Duo, login throttle, audit middleware
│   └── tests/                # pytest API tests against a throwaway database
│
└── db/
    ├── init/                 # SQL Server: init.sql + tables/ (one file per table) + seed/ (demo data)
    └── postgres/             # Postgres (Supabase) version of the same scripts
```

Each backend feature follows the same four-file shape, named after the resource: `models/`, `schemas/`, `crud/`, `routers/` (for example `patients.py` in each).

> **Keep the two database folders in sync.** `db/init/` (SQL Server) and `db/postgres/` (Postgres) must get the same change whenever a table or seed file changes.

---

## Roles and permissions

Each person (`dbo.Staff`) has exactly one role, and usually a department and discipline. The login account (`dbo.Users`, `dbo.T_Login`) is separate from the person. Patient portal accounts link to `dbo.Patients` instead of `dbo.Staff`, so they never get staff permissions.

| Role | Code | What they can do |
|---|---|---|
| Administrator | `ADMIN` | Every permission, across all departments. Only role with the Audit Log. |
| Instructor | `FACULTY_INSTRUCTOR` | Manage patients, cases, providers, drugs, rooms, courses; assign, review, and grade students in their courses. |
| Student | `STUDENT` | Work on their own assignments (chart, notes, history) and see their published grades. |
| Front Desk | `FRONT_DESK` | Front desk portal only: check-ins, registering patients, rooms. |
| Patient | (portal account) | Patient portal only: their own record, read-only. |

Permissions are stored in `dbo.Permissions` and granted through `dbo.RolePermissions` (for example `patient.read`, `case.create`, `assignment.manage`, `note.read.restricted`, `audit.read`). The backend checks them on every request. The frontend hides pages the user can't use (`frontend/src/access.ts`), but that is only for convenience.

---

## Running locally (Docker)

### Prerequisites
- Docker and Docker Compose
- About 4 GB of free RAM for the SQL Server container

### Start everything

From the repo root:

```bash
docker compose up --build -d
```

After making changes, rebuild with:

```bash
docker compose stop && docker compose up --build -d
```

| Service | Container | Port |
|---|---|---|
| `db` | `app-db` | `1433` (SQL Server) |
| `db-init` | `app-db-init` | none (runs `db/init/init.sql` once, then exits) |
| `backend` | `app-backend` | `8000` (FastAPI) |
| `frontend` | `app-frontend` | `3000` (nginx serving the built React app) |
| `cloudbeaver` | `app-cloudbeaver` | `8081` (web DB GUI) |
| `urls` | `app-urls` | none (prints the URLs below, then exits) |

All ports are bound to `127.0.0.1` only.

Once it's up:

- Frontend: http://localhost:3000
- API docs (Swagger UI): http://localhost:8000/docs
- Health check: http://localhost:8000/health (and http://localhost:8000/health/db, which also queries the database)
- CloudBeaver: http://localhost:8081

`db-init` waits for SQL Server's healthcheck, then runs `db/init/init.sql`. That script creates the `AppDb` database, runs every table script in `db/init/tables/`, and loads the demo data from `db/init/seed/`. It exits when finished; that's expected. The scripts skip anything that already exists, so re-running them is safe.

---

## Demo logins

These accounts come from `db/init/seed/users.sql` and are for **local development and demos only**.

| Role | Department | Username | Password |
|---|---|---|---|
| Administrator | (all) | `admin` | `admin123` |
| Instructor | Nursing | `instructor` | `instructor123` |
| Instructor | Pharmacy | `pharmacy` | `pharmacy123` |
| Instructor | Physical Therapy | `therapy` | `therapy123` |
| Instructor | Occupational Therapy | `occupational` | `occupational123` |
| Student | Nursing | `student` | `student123` |
| Student | Nursing | `marcus` | `marcus` |
| Student | Pharmacy | `ana` | `ana` |
| Student | Pharmacy | `luis` | `luis` |
| Student | Occupational Therapy | `maya` | `maya` |
| Front Desk | none | `frontdesk` | `frontdesk` |
| Patient (portal) | none | `james` | `james` (James Carter, MRN000001) |
| Patient (portal) | none | `carmen` | `carmen` (Carmen Rodriguez, MRN000007) |

More students (`emmanuel`, `daniel`, `jacob`, `kinley`, `zachary`) use their username as the password.

`db/init/seed/demo.sql` fills every page with fake data: course enrollments (including past and next terms), case rubrics, notes in every assignment state and in three templates (SOAP, nursing shift, PT assessment) with versions, addenda, and audit events, published grades, room assignments, a front desk queue with today's appointments and walk-ins, appointments, billing, insurance, and the deletion and note access logs. `cases.sql` and `chart.sql` add the demo cases and patient chart data: 12 patients (MRN000001-MRN000012), each with a story that runs through their history, allergies, medications, vitals, labs, case, and bills. MRN000003 and MRN000012 deliberately have gaps, so the chart shows "not recorded" instead of a normal result.

---

## Tests

The backend tests run the real API against a throwaway database that is rebuilt from the init scripts (including the demo data) on every run.

```bash
docker compose --profile test run --rm backend-tests                  # SQL Server (database AppDbTest)
docker compose --profile test run --rm backend-tests-pg               # Postgres (temporary postgres:16 container)
docker compose --profile test run --rm backend-tests -k assignments   # extra arguments go to pytest
```

| Test file | Covers |
|---|---|
| `test_access.py` | Expected status for every endpoint and every role |
| `test_assignment_workflow.py` | A case from creation through submission, grading, and publishing |
| `test_auth.py` | Sign in/out, sessions, `/auth/me` for each role |
| `test_chart.py` | Patients, providers, drugs, history, rooms, appointments, billing, insurance, notes |
| `test_check_ins.py` | Front desk check-in, rooming, discharge |
| `test_departments_courses.py` | Departments, disciplines, courses, enrollments |
| `test_duo.py` | Duo two-factor sign-in |
| `test_people.py` | Staff, accounts, roles, student CSV import |
| `test_portal.py` | Patient portal access and isolation from the staff API |
| `test_security_hardening.py` | Request verification, security headers, record ownership |
| `test_seed.py` | Every demo role can sign in and finds data on each page |

Frontend unit tests for the page-access rules:

```bash
cd frontend && npm test
```

---

## Configuration (environment variables)

Backend variables. Local values are set in `docker-compose.yml`; production values are set in `render.yaml` and the Render dashboard.

| Variable | Default | Purpose |
|---|---|---|
| `DB_DIALECT` | `mssql` | `mssql` (SQL Server / Azure SQL) or `postgres` (Supabase) |
| `DB_SERVER` | `db` | Database host |
| `DB_PORT` | `1433` / `5432` | Database port (default depends on the dialect) |
| `DB_NAME` | `AppDb` / `postgres` | Database name |
| `DB_USER` | `sa` / `postgres` | Database login |
| `DB_PASSWORD` | **required** | Database password. The backend refuses to start without it. |
| `DB_TRUST_CERT` | `yes` | SQL Server only. `yes` for the local self-signed certificate, `no` for Azure SQL. |
| `DB_SSLMODE` | `require` | Postgres only. `disable` for a local Postgres container. |
| `DB_LOGIN_TIMEOUT` | `15` | Seconds to wait for a DB login (Render uses 60 for Azure SQL wake-up). |
| `CORS_ORIGINS` | `http://localhost:3000` | Comma-separated allowed frontend origins |
| `COOKIE_SECURE` | `false` | `true` sends the session cookie over HTTPS only (set in production) |
| `APP_ENV` | `development` | `production` hides `/docs` and enforces the production checks below |
| `DUO_ENABLED` | `false` | Turn Duo two-factor sign-in on |
| `DUO_ONLY_USERS` | (empty) | Comma-separated usernames. When set, only these accounts go through Duo. |
| `DUO_INCLUDE_PATIENTS` | `false` | Also require Duo for patient portal accounts |
| `DUO_CLIENT_ID`, `DUO_CLIENT_SECRET`, `DUO_API_HOST` | (empty) | Duo application credentials |
| `DUO_REDIRECT_URI` | `http://localhost:8000/auth/duo/callback` | Where Duo sends the user back |
| `FRONTEND_URL` | `http://localhost:3000` | Where the backend sends the user after Duo |

Frontend:

| Variable | Purpose |
|---|---|
| `VITE_API_URL` | Backend URL. `http://localhost:8000` locally, `/api` on Render. Vite bakes it in at **build** time, so changing it means rebuilding the image, not just restarting the container. |

To turn on Duo locally, put the Duo values in the repo-root `.env` (ignored by git) and set `DUO_ENABLED=true`.

### Production checks (`APP_ENV=production`)

When `APP_ENV=production`, the backend refuses to start unless all of the following hold: `COOKIE_SECURE=true`, Duo enabled for everyone (including patients), `CORS_ORIGINS`, `FRONTEND_URL`, and `DUO_REDIRECT_URI` all HTTPS, a non-demo `DB_PASSWORD`, a dedicated `DB_USER` (not `sa`/`postgres`/`dev`), and TLS on the database connection.

---

## Deployment

Production runs on **Render**, defined in `render.yaml` (a Render Blueprint). It redeploys on every push to `main`.

| Component | Render service | URL | Notes |
|---|---|---|---|
| Backend | `ehr-backend-ohio` (Docker, Starter plan, Ohio) | https://ehr-backend-ohio.onrender.com | Built from `backend/Dockerfile`; health check `/health` |
| Frontend | `ehr-frontend` (static site) | https://ehr-frontend-dy43.onrender.com | `npm run build`; `/api/*` is rewritten to the backend so the session cookie stays same-origin; every other path goes to `index.html` |
| Database | Supabase Postgres (AWS us-east-2) | `aws-0-us-east-2.pooler.supabase.com:5432` (database `postgres`) | Reached through the Supabase session pooler; in the same region as the backend to keep round trips short |

Secrets (`DB_PASSWORD`, `CORS_ORIGINS`, Duo credentials, `DUO_REDIRECT_URI`, `FRONTEND_URL`) are marked `sync: false` in `render.yaml`. Render asks for them when the Blueprint is created, and they are never stored in git.

### Loading the Supabase database

Run the Postgres init script from the repo root (connection string from Supabase → Project Settings → Database):

```bash
psql "<connection string>" -v ON_ERROR_STOP=1 --single-transaction -f db/postgres/init.sql
```

It creates the `dbo` schema, every table, and the demo data. Re-running it is safe.

---

## Database access

### SQL Server Management Studio (local)
- **Server name:** `localhost,1433`
- **Authentication:** SQL Server Authentication
- **Login / password:** `dev` / `dev123` (local only, set in `docker-compose.yml` and `db/init/init.sql`)

### CloudBeaver (local)
1. Open http://localhost:8081. On the first visit it asks you to create a CloudBeaver admin account (separate from the database credentials).
2. Add a connection: **SQL Server**, host `db`, port `1433`, database `AppDb`, user `dev`, password `dev123`.
3. Saved connections persist in the `cloudbeaver-data` volume.

### Azure SQL (backup)
Connect with SQL Authentication to `utepehrserver.database.windows.net`, database `UTEP-EHR-DB`. The login is kept in the Render dashboard environment variables. Your IP (or the UTEP VPN range) must be allowed in the server firewall.

---

## Security

- **Passwords** are hashed with bcrypt.
- **Sessions** are stored server-side and referenced by an HTTP-only, `SameSite=Lax` cookie (`ehr_session`). A session ends after 30 minutes without a request, or 8 hours after sign-in at most.
- **Two-factor sign-in** with Duo Universal Prompt, optionally limited to specific users (`DUO_ONLY_USERS`).
- **Login throttling**: 10 failed attempts within 5 minutes locks out further tries for that login.
- **Request verification**: signed-in writes (`POST`/`PUT`/`PATCH`/`DELETE`) must carry the `X-EHR-Request: 1` header and come from an allowed origin (CSRF protection).
- **Security headers** on every response: `Cache-Control: no-store`, `X-Content-Type-Options`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy`, and HSTS in production.
- **Role-based access control** on every endpoint through `dbo.RolePermissions`. Patient accounts are blocked from every staff router and can only reach `/auth` and `/portal`.
- **Note privacy rules** by note type (care team, author only, 42 CFR Part 2), signed notes locked, and changes only by addendum.
- **Audit trails**: every clinical note request goes to `dbo.NoteAccessLog`, and every DELETE goes to `dbo.DeletionAuditLog`, including refused requests.
- **Secrets** stay out of git (`.env` and `.env.*` are ignored; Render secrets are `sync: false`).

---

## Local development without Docker

**Backend** (needs the Microsoft ODBC Driver 18 for SQL Server installed locally; see `backend/Dockerfile`):

```bash
cd backend
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
export DB_PASSWORD=dev123 DB_SERVER=localhost DB_USER=dev
uvicorn app.main:app --reload
```

**Frontend:**

```bash
cd frontend
npm install
npm run dev
```

---


## Team

Group Members 
Emmanuel Saenz
Daniel J Marin
Jacob A Silva
Kinley T Wangyel
Zachary A Wittman

Course: CS 5389 Software Practicum, Fall 2026 · Instructor: Dr. Daniel Mejia

### API reference

Every endpoint is listed in the Swagger UI at http://localhost:8000/docs when running locally (hidden when `APP_ENV=production`).
