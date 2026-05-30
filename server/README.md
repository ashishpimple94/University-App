# Study App API (Node.js)

REST API for the Flutter Student Learning App: **admin bulk PDF upload**, **MCQ CSV import**, **timed exams**, student attempts & analytics.

## Quick start

**1. Start MongoDB on localhost** (must be running):

```bash
# macOS (Homebrew)
brew services start mongodb-community

# or Docker
docker run -d -p 27017:27017 --name mongo mongo:7
```

**2. API:**

```bash
cd server
cp .env.example .env
npm install
npm run seed
npm run dev
```

Server: **http://localhost:3001**  
Database: **`mongodb://127.0.0.1:27017/study_app`** (override with `MONGODB_URI` in `.env`)

## Auth

| Role | Endpoint | Body |
|------|----------|------|
| Student | `POST /api/auth/student/login` | `{ "identifier": "9876543210" }` |
| Admin | `POST /api/auth/admin/login` | `{ "email": "admin@study.app", "password": "admin123" }` |

Use header: `Authorization: Bearer <token>`

## Admin workflow

### 1. Subjects
- `GET/POST /api/admin/subjects`

### 2. Bulk PDFs
`POST /api/admin/documents/bulk` (multipart)

- Field **`files`**: multiple PDFs (max 50)
- Fields: `subjectId`, `docType` (`notes`|`pyq`|`syllabus`), `isPremium` (`true`/`false`), `publish` (`true`/`false`)

```bash
curl -X POST http://localhost:3001/api/admin/documents/bulk \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -F "files=@paper1.pdf" \
  -F "files=@paper2.pdf" \
  -F "subjectId=..." \
  -F "docType=pyq" \
  -F "isPremium=true" \
  -F "publish=true"
```

### 3. Bulk MCQ (CSV)
`POST /api/admin/questions/import`  
Content-Type: `text/csv` or JSON `{ "csv": "..." }`

```csv
subject,topic,language,prompt,optionA,optionB,optionC,optionD,correct,difficulty
General Knowledge,India,en,Capital of India?,Mumbai,New Delhi,Kolkata,Chennai,b,medium
```

### 4. Create exam with timer
`POST /api/admin/exams`

```json
{
  "title": "Physics Major 50",
  "subjectId": "<uuid>",
  "questionCount": 50,
  "durationSeconds": 3600,
  "shuffleQuestions": true,
  "publish": true
}
```

Or pass fixed `questionIds: ["...", "..."]`.

- `PATCH /api/admin/exams/:id/publish` — `{ "published": true }`
- `GET /api/admin/stats/overview` — dashboard counts
- `GET /api/admin/stats/students` — student list + attempt counts

## Student workflow

1. `GET /api/student/exams` — published exams + **durationSeconds**
2. `POST /api/student/exams/:examId/start` — returns **endsAt**, **remainingSeconds**
3. `GET /api/student/exams/:examId/questions` — MCQ without answers
4. `POST /api/student/exams/attempts/:attemptId/submit` — `{ "answers": { "questionId": "a" } }`
5. `GET /api/student/analytics/summary` — scores & accuracy
6. `GET /api/student/documents` — published PDF list
7. `GET /api/student/documents/:id/file` — download PDF

### Flutter timer hook

Map exam id to quiz screen:

```
GET /api/student/exams/:examId/quiz
→ use durationSeconds for QuizScreen timer
```

Or after `start`, use `remainingSeconds` from attempt.

## Database

**MongoDB** on localhost (`study_app` database). Collections: `users`, `subjects`, `documents`, `questions`, `exams`, `examattempts`.

Health check: `GET /health` → `"mongodb": "connected"`.

## Project layout

```
server/
  src/
    index.js          # Express app
    db.js             # SQLite schema
    seed.js           # Sample data + demo exam
    routes/
      auth.js
      admin/          # documents, questions, exams, stats
      student/        # documents, exams, analytics
  uploads/            # PDF storage
```

## Connect Flutter

Set base URL (e.g. `http://10.0.2.2:3000` on Android emulator) and replace `AuthRepository` / `QuizRepository` with `http` calls to these endpoints.
