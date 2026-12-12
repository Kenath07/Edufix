# EduFix — University Support Desk

EduFix is a ticket system for a university. A student sends a problem, the right
team gets it, and the student follows every reply in one place. Six roles share
one application: student, lecturer, support staff, administrative staff,
management and system administrator.

![EduFix landing page](docs/screenshots/01-landing.png)

---

## Contents

- [Main features](#main-features)
- [Roles and demo accounts](#roles-and-demo-accounts)
- [Screenshots](#screenshots)
- [AI ticket helper](#ai-ticket-helper-fixy)
- [Lecture materials](#lecture-materials)
- [PDF report for management](#pdf-report-for-management)
- [Tech stack](#tech-stack)
- [Getting started](#getting-started)
- [Deployment](#deployment)
- [Project structure](#project-structure)
- [Tests](#tests)
- [Troubleshooting](#troubleshooting)

---

## Main features

| Area | What it does |
| --- | --- |
| Accounts | Register, sign in, email verification, password change |
| Tickets | Create, view, edit, reply, attach a file, close |
| Search and filters | Search text, status, category, priority, date range, 10 per page |
| Dashboards | One dashboard for each role, built from real ticket data |
| Assignment | Support staff picks an unassigned ticket, admin and lecturer can assign |
| Analytics | Status, category, monthly and staff numbers, resolution rate |
| Management report | Full PDF report for a chosen date range, signed by the Founder and CEO |
| AI helper (Fixy) | Ticket-only chat helper on the landing page, for guests |
| Lecture materials | Lecturers publish videos, PDFs, articles and blogs. Anyone can search and read |
| Theme | Light and dark mode with a sweep transition, saved in the browser |
| Language | English only, flat editorial design |

---

## Roles and demo accounts

Every demo account uses the password `pass1234`.

| Role | Username | What the role can do |
| --- | --- | --- |
| Student | `testui` | Create and track own tickets, reply, close own resolved ticket |
| Lecturer | `lecturerui` | See assigned tickets, reply, change status, publish lecture materials |
| Support staff | `supportui` | Take unassigned tickets, reply, resolve |
| Administrative staff | `adminui` | All tickets, users, assignment, templates |
| Management | `managementui` | Dashboards, analytics, PDF report, no ticket changes |
| System administrator | `sysadminui` | Accounts, roles, enable and disable users |

The step-by-step guide for a demo is in [STAKEHOLDER_GUIDE.md](STAKEHOLDER_GUIDE.md).

### Ticket life cycle

```
Open  ->  In progress  ->  Resolved  ->  Closed
```

A new ticket starts as **Open**. Assignment moves it to **In progress**. Support
staff or a lecturer marks it **Resolved**. The student can then close it.

---

## Screenshots

All screenshots are from the running application with the demo accounts.

### Guest pages

**Landing page.** Short product story, the four steps, and the AI helper button.

![Landing page](docs/screenshots/01-landing.png)

**AI ticket helper.** The guest asks a common question and gets a short answer.

![AI helper](docs/screenshots/02-ai-helper.png)

**Sign in.** Live username check, password check on submit, clear field states.

![Login page](docs/screenshots/03-login.png)

**Create account.** Student sign-up with validation messages.

![Register page](docs/screenshots/04-register.png)

**Lectures.** Public lecture materials with search and type filters. No sign-in is needed to read. The demo copy ships with IT topics: DevOps (Docker, Kubernetes, GitHub Actions), programming (Python, JavaScript), web security (OWASP Top 10) and vibe coding.

![Lectures list](docs/screenshots/21-lectures-list.png)

![Lectures with IT topics](docs/screenshots/26-lectures-it-topics.png)

Search matches the title, subject, keywords, description or lecturer name.

![Lecture search](docs/screenshots/24-lectures-search.png)

**Lecture detail.** The article text, video player, PDF button, lecturer name, subject and keywords.

![Lecture detail](docs/screenshots/25-lecture-detail.png)

### Student — `testui`

![Student dashboard](docs/screenshots/05-student-dashboard.png)

![My tickets](docs/screenshots/06-my-tickets.png)

![New ticket](docs/screenshots/07-new-ticket.png)

![Ticket detail](docs/screenshots/08-ticket-detail.png)

![Help centre](docs/screenshots/09-help-centre.png)

### Lecturer — `lecturerui`

![Lecturer dashboard](docs/screenshots/10-lecturer-dashboard.png)

**My lecture materials.** Create, edit and delete materials from the lecturer dashboard.

![Lecturer materials](docs/screenshots/22-lecturer-materials.png)

**New material form.** Pick a type: video link, PDF upload, article text or blog link.

![New lecture material](docs/screenshots/23-lecturer-material-form.png)

### Support staff — `supportui`

Unassigned tickets in the queue can be taken with one click.

![Support dashboard](docs/screenshots/11-support-dashboard.png)

### Administrative staff — `adminui`

![Admin dashboard](docs/screenshots/12-admin-dashboard.png)

![Admin tickets](docs/screenshots/13-admin-tickets.png)

![Admin users](docs/screenshots/14-admin-users.png)

### Management — `managementui`

The dashboard holds the report box. Pick two dates, then download the PDF.

![Management dashboard](docs/screenshots/15-management-dashboard.png)

![Management reports](docs/screenshots/16-management-reports.png)

### System administrator — `sysadminui`

![System admin dashboard](docs/screenshots/17-system-admin.png)

### Dark mode

![Landing page in dark mode](docs/screenshots/18-landing-dark.png)

---

## AI ticket helper (Fixy)

A small **Ask Fixy** button sits in the bottom right corner of the home page.
It opens a chat panel for guests and for signed-in users.

- It greets the visitor with **Good morning**, **Good afternoon** or
  **Good evening**, based on the local time.
- It shows eight common questions as buttons, and answers any typed question.
- It answers only questions about EduFix tickets and support. Any other question
  gets one line: *"Sorry, I can only help with ticket related questions. I do
  not know about other things."*
- It cannot see account data, so it never gives ticket numbers or names.
- The face blinks, bobs, and sends up a small heart. Motion turns off when the
  system asks for reduced motion.

The browser calls `POST /api/ai/chat`. The server adds the system prompt and
calls the Groq chat API. The key is not sent to the browser.

Settings live in `src/main/resources/application.properties`:

```properties
groq.api.url=https://api.groq.com/openai/v1/chat/completions
groq.api.key=
groq.api.model=qwen/qwen3.8-27b
```

**Changing the key (admin only).** Sign in as `adminui` and open the admin
dashboard or the Settings page. The **AI Helper Settings** card shows the
current key in masked form. Click **Show** to see the full key. Paste a new key
and click **Replace API key**. The new key is saved in the database
(`app_settings` table) and Fixy uses it for the next answer at once. No code
edit and no restart are needed. The properties value above is only a fallback
when no key is saved in the database.

If the key is empty, the helper says it is not configured and asks the user to
send a ticket instead. The endpoint is public, rate limited per IP, and takes at
most the last ten messages.

---

## Lecture materials

Lecturers share learning material with students from their dashboard.

- A lecturer signs in and opens **My materials** (top menu or dashboard link).
- **New material** opens a form: type (video, PDF, article or blog), title,
  subject, keywords, and a link, a PDF upload or the article text.
- The lecturer can edit or delete own materials. Delete asks for confirmation.
  Other lecturers, students and guests cannot change them.
- Everyone, even guests without an account, can open **Lectures** from the
  top menu. The page has a search bar and type filters (All, Video, PDF,
  Article, Blog). Search matches title, subject, keywords, description and
  lecturer name.
- Each card shows the type, title, subject, lecturer name, date and keywords.
  The detail page plays a YouTube video inside the page, opens a PDF in the
  browser or downloads it, links to a blog post, or shows the article text.
- Uploaded PDFs are stored in `uploads/materials/` on the server. The table is
  `lecture_materials`, created by Flyway migration on the first start.

Endpoints: `GET /lectures`, `GET /lectures/{id}`, `GET /lectures/{id}/file`
(public, read only) and `/lecturer/materials` (lecturer only, create, edit,
delete).

---

## PDF report for management

`managementui` picks a **from date** and a **to date** on the dashboard or on the
reports page, then clicks **Download PDF**.

The file has six parts, all counted inside the chosen period:

1. Summary: total, open and in progress, resolved and closed, resolution rate,
   average resolution time, staff with tickets
2. Tickets by status
3. Tickets by category
4. Tickets by month
5. Staff performance
6. Every ticket of the period

Each page has a coloured header band with the period. The last page carries the
approval note and the **EduFix Founder and CEO** signature line.

![PDF management report](docs/screenshots/19-report-pdf.png)

The endpoint is `GET /management/reports/pdf?from=YYYY-MM-DD&to=YYYY-MM-DD`.
Only the management role can open it. Missing or invalid dates fall back to the
current month.

---

## Tech stack

| Layer | Choice |
| --- | --- |
| Language | Java 17 |
| Framework | Spring Boot 2.7.13 (Spring MVC, Spring Security, Spring Data JPA) |
| Views | JSP with JSTL 1.2 |
| Database | MySQL 8 |
| Styling | Tailwind CSS (CDN) and a local design system in `theme.css` |
| PDF | OpenPDF 1.3.30 |
| AI | Groq chat completions API |
| Build | Maven wrapper (`mvnw`), WAR package |

---

## Getting started

### What you need

- JDK 17 or newer
- MySQL 8 running on `localhost:3306`
- A Groq API key (only needed for the AI helper)

### 1. Create the database

```sql
CREATE DATABASE edufix_db CHARACTER SET utf8mb4;
```

Tables are created by Flyway on the first start, and never changed afterwards.
Hibernate only checks the schema (`ddl-auto=validate`).

### 2. Set your values

Secrets are never written in code files. Set them as environment variables.
See [.env.example](.env.example) for the full list. For local development you
can set only the database password:

```bash
export DB_PASSWORD=your_mysql_password
```

On Windows (Git Bash), use the same export line before you run the app.

The Groq key is not needed in code. Sign in as `adminui` and save the key
in the **AI Helper Settings** card on the admin dashboard, or in Settings.
The app saves it in the database and uses it at once.

### 3. Run the application

```bash
./mvnw spring-boot:run
```

Open **http://localhost:8080**.

### 4. Build the WAR

```bash
./mvnw clean package
```

The file is written to `target/edufix.war`.

### 5. Make the demo accounts

Register a student account on `/register`, then verify the address. To get the
other roles, set the role in the database:

```sql
UPDATE users
SET role = 'MANAGEMENT', email_verification_status = 'VERIFIED'
WHERE username = 'managementui';
```

The demo passwords in this README are set for this copy of the database only.

---

## Deployment

The app builds one WAR file: `target/edufix.war`. No passwords are inside it.
The server supplies secrets as environment variables (see `.env.example`).

| Variable | Meaning | Local default |
| --- | --- | --- |
| `DB_URL` / `DB_USERNAME` / `DB_PASSWORD` | MySQL connection | `localhost:3306/edufix_db`, `root`, empty |
| `PORT` | Server port (Render, Railway, etc.) | `8080` |
| `SPRING_PROFILES_ACTIVE` | Set to `prod` on the server | local dev mode |
| `UPLOAD_DIR` | Persistent folder for ticket files and lecture PDFs | `uploads` |
| `APP_BASE_URL` | Public URL used in email links | `http://localhost:8080` |
| `MAIL_USERNAME` / `MAIL_PASSWORD` | Real mail account for verify emails | empty (no mail sent) |
| `GROQ_API_KEY` | Optional fallback key for Fixy | empty (admin saves it in Settings) |

**Production profile** (`application-prod.properties`): database schema is
checked, never auto-changed (`ddl-auto=validate`); SQL logging is off; logs
are WARN level; the app trusts the reverse proxy in front of it (Nginx), so
HTTPS handling works behind it.

**Run with Docker (app + MySQL + Nginx HTTPS):**

```bash
cp .env.example .env     # set DB_PASSWORD, DB_ROOT_PASSWORD and real values
# put TLS cert/key in ./certs/fullchain.pem and ./certs/privkey.pem
#   (replace your-domain.com in nginx/edufix.conf)
docker compose up -d --build
```

- `Dockerfile` builds the WAR and runs it as a non-root user.
- `docker-compose.yml` runs MySQL, the app and Nginx. Uploads live in the
  `app-uploads` volume, database data in `db-data`.
- `nginx/edufix.conf` redirects HTTP to HTTPS and proxies to the app.
  Free certificates: Certbot / Let's Encrypt (command in the config file).
- Empty database is fine: Flyway migration `V1__baseline_schema.sql` creates
  all tables on the first start, in `prod` mode too. No manual step.
- Existing database: Flyway records the baseline as applied and touches
  nothing. Data stays as it is.

**Local development:** the app loads the project `.env` file through
Spring's standard `spring.config.import` (optional file import in
`application.properties`). Real environment variables always win over
the file, so server deployment is unchanged. Keep your local values in
`.env` (see `.env.example`), then just run:

```bash
./mvnw spring-boot:run
```

The IDE run button works the same way. To set values in the shell instead:

```bash
set -a; source .env; set +a
./mvnw spring-boot:run
```

On Windows PowerShell use the bundled script: `.\dev.ps1`
(with argument `war` to run the packaged WAR).

**Run on a server:**

```bash
./mvnw clean package
SPRING_PROFILES_ACTIVE=prod DB_PASSWORD=secret UPLOAD_DIR=/data/uploads java -jar target/edufix.war
```

**Fresh database:** the first start creates all tables through Flyway,
whether you run local mode or `prod`. Older demo databases that stored
short role values (`ADMIN`, `SYSADMIN`, `SUPPORT`) are normalized by the
`V2` migration on the next start; no user row is added, removed, or
renamed. If the users table is empty, the app
also creates the first admin account automatically (`ADMIN_SEED_USERNAME`,
`ADMIN_SEED_EMAIL`, `ADMIN_SEED_PASSWORD`; local defaults: `adminui` /
`adminui@edufix.local` / `pass1234`). That account is a system
administrator and can also use every administrative-staff page, including
the Groq API key card, so one setup account can configure the whole app.
Sign in with it, change the password, then save the Groq key in Settings.
Point `UPLOAD_DIR` at a mounted disk so uploaded files survive restarts.

> Spring Boot 2.7 is past its support window. It works, but plan an upgrade
> to a supported version when time allows.

---

## Project structure

```
edufix/
├── docs/screenshots/            README images
├── src/main/java/com/sliit/edufix/
│   ├── config/                  Spring Security setup
│   ├── controller/              One controller per role, AI chat, lectures, login
│   ├── model/                   User, Ticket, LectureMaterial, enums, replies, attachments
│   ├── repository/              Spring Data JPA interfaces
│   └── service/                 Ticket, user, dashboard, email, PDF, AI
├── src/main/resources/
│   ├── application.properties   Env-var based settings (no secrets in code)
│   ├── application-prod.properties  Production profile (validate schema, quiet logs)
│   └── static/                  theme.css, chatbot.js, images
├── .env.example                 Server environment variable names (copy, never commit real values)
├── Dockerfile                   App image: build WAR, run as non-root user
├── docker-compose.yml           App + MySQL + Nginx stack
├── nginx/edufix.conf            HTTPS redirect + reverse proxy config
├── dev.ps1                      Windows helper: load .env and run locally
├── src/main/webapp/WEB-INF/views/
│   ├── auth/                    Login and register
│   ├── dashboard/               One dashboard per role
│   ├── fragments/               Header, navigation, footer, AI chat
│   ├── lecturer/                Tickets, materials list and form
│   ├── lectures/                Public lectures list and detail
│   ├── management/              Analytics and reports
│   └── tickets/                 List, create, detail, edit
├── src/test/java/               Controller and service tests
├── STAKEHOLDER_GUIDE.md         Demo guide with accounts and steps
└── pom.xml
```

![Admin AI helper settings](docs/screenshots/20-admin-ai-settings.png)

---

## Tests

```bash
./mvnw test
```

The tests cover the role dashboards, access rules, ticket filters and the
ticket actions.

---

## Troubleshooting

| Problem | Reason | Fix |
| --- | --- | --- |
| "Invalid username or password, or your email address is not verified yet." | The account is not verified | Set `email_verification_status = 'VERIFIED'`, or use the admin Verify button |
| No email arrives | Mail settings are empty | Set `MAIL_USERNAME` and `MAIL_PASSWORD`, or verify users by hand |
| App fails to start on server | Database env vars missing | Set `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`. Tables are created by Flyway on an empty database |
| Ask Fixy says "cannot answer right now" | Groq key, model or network problem | As admin, replace the key in AI Helper Settings. Check `groq.api.model` |
| Dates look wrong in a table | Old rows | Create a new ticket and check the format |
| Port 8080 is busy | Another copy is running | Stop it, or start with `--server.port=8081` |

---

## Documents

- [STAKEHOLDER_GUIDE.md](STAKEHOLDER_GUIDE.md) — demo accounts, per-role steps,
  a 10 minute demo script and common problems.

---

© 2026 EduFix. Built for a university support desk.
