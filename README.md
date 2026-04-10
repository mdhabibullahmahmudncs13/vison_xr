# ShikkhaSathi — AI-Powered Adaptive Learning Platform

**শিক্ষাসাথী** | Study Companion for Bangladeshi Students (Grades 6–12)

An AI-powered adaptive learning platform built with 100% local inference (no external APIs), featuring multilingual support (Bangla + English), image-to-question solving, voice interaction, and offline-first PWA architecture.

## Features

✅ **AI Chat Tutor** (Text & Voice)  
✅ **📸 Image-to-Question Solver** — Take a photo, get instant AI solution  
✅ **Adaptive Quizzes** — Difficulty adjusts to student's level  
✅ **Gamification** — XP, badges, streaks, leaderboards  
✅ **100% Offline Support** — Works without internet (PWA + IndexedDB)  
✅ **NCTB Curriculum** — Bangladesh National Curriculum embedded  
✅ **Bangla-First** — Bilingual UI with Bangla as default  
✅ **Multi-Role** — Student, Teacher, Parent dashboards  

## Quick Start

### Prerequisites
- Docker & Docker Compose
- 8GB+ RAM, 4GB+ free disk (Ollama models)
- Linux, macOS, or WSL2

### One-Command Setup

```bash
bash setup.sh
```

This will:
1. Start all 7 Docker services (frontend, backend, PostgreSQL, MongoDB, Redis, ChromaDB, Ollama)
2. Download required AI models (llama3.2:1b, llava:7b)
3. Run database migrations
4. Load NCTB curriculum data
5. Open http://localhost:5173

### Manual Setup

```bash
# Start services
docker-compose -f assets/docker-compose.yml up -d

# Pull AI models
docker exec shikkhasathi-ollama ollama pull llama3.2:1b
docker exec shikkhasathi-ollama ollama pull llava:7b

# Migrations & curriculum
cd backend && alembic upgrade head && python scripts/load_curriculum.py
cd ../frontend && npm install && npm run dev
```

## Access Points After Setup

| Service | URL | Purpose |
|---------|-----|---------|
| **Frontend** | http://localhost:5173 | React app (student, teacher, parent interfaces) |
| **Backend API** | http://localhost:8000 | FastAPI + Uvicorn |
| **API Documentation** | http://localhost:8000/docs | Swagger/OpenAPI |
| **ChromaDB UI** | http://localhost:8001 | Vector DB browser |
| **MongoDB** | mongodb://localhost:27017 | Document database |
| **PostgreSQL** | postgresql://localhost:5432 | Main relational database |
| **Redis** | redis://localhost:6379 | Cache & sessions |

## Tech Stack

### Frontend
- **Framework:** React 18 + TypeScript
- **Build:** Vite
- **Styling:** Tailwind CSS
- **Offline:** Service Worker + Dexie.js (IndexedDB)
- **i18n:** i18next (Bangla/English)
- **HTTP:** Axios
- **Routing:** React Router v6

### Backend
- **Framework:** FastAPI + Uvicorn
- **Language:** Python 3.11+
- **ORM:** SQLAlchemy 2.0 + Alembic migrations
- **Validation:** Pydantic v2
- **Auth:** JWT (python-jose) + bcrypt
- **Testing:** pytest (130+ tests, 85%+ coverage)

### AI/ML (100% Local)
- **Text LLM:** Ollama + llama3.2:1b (2–5s inference)
- **Vision:** Ollama + llava:7b (15–45s inference, 3–8s on GPU)
- **Embeddings:** paraphrase-multilingual-MiniLM-L12-v2 (384-dim)
- **Vector DB:** ChromaDB (4,296 NCTB curriculum chunks)
- **Speech-to-Text:** Whisper small (5–10s)
- **Text-to-Speech:** Coqui TTS (Bengali + English models)

### Databases
- **PostgreSQL 16** — Users, progress, quizzes, learning data (13 tables)
- **MongoDB 7** — Chat history, curriculum documents, image uploads
- **Redis 7** — Sessions, caching, rate limiting, notifications

### Infrastructure
- **Docker Compose** — 7 microservices with health checks
- **HTTPS/TLS** — Production-ready security
- **RBAC** — Role-based access control (student/teacher/parent/admin)

## Project Structure

```
vison_xr/
├── backend/
│   ├── app/
│   │   ├── main.py                 # FastAPI app entry
│   │   ├── routes/                 # API endpoints
│   │   ├── models/                 # SQLAlchemy ORM models
│   │   ├── services/               # Business logic (vision, RAG, etc.)
│   │   ├── middleware/             # Auth, CORS, logging
│   │   ├── db/                     # Database connection, session
│   │   └── utils/                  # Helpers (JWT, hashing, etc.)
│   ├── tests/                      # 130+ test files
│   ├── alembic/                    # Database migrations
│   ├── scripts/                    # load_curriculum.py, etc.
│   ├── Dockerfile
│   ├── requirements.txt
│   └── .env
├── frontend/
│   ├── src/
│   │   ├── components/             # React components
│   │   ├── pages/                  # Page components (student, teacher, parent)
│   │   ├── hooks/                  # Custom React hooks
│   │   ├── api/                    # API calls (Axios)
│   │   ├── db/                     # Dexie.js IndexedDB
│   │   ├── i18n/                   # i18next config
│   │   └── styles/                 # Global CSS + Tailwind
│   ├── public/
│   │   ├── locales/                # i18n translations
│   │   │   ├── en/
│   │   │   └── bn/
│   │   ├── manifest.json           # PWA manifest
│   │   └── sw.js                   # Service Worker
│   ├── Dockerfile
│   ├── package.json
│   ├── vite.config.ts
│   └── tsconfig.json
├── assets/
│   ├── docker-compose.yml          # 7 services
│   ├── env.example                 # Environment variables
│   └── setup.sh                    # One-command setup
├── data/                           # NCTB curriculum, fixtures
├── .copilot-instructions.md        # GitHub Copilot workspace config
├── .env                            # Local env vars (git-ignored)
├── .gitignore
└── README.md (this file)
```

## Development Workflow

### Backend Development
```bash
cd backend
pip install -r requirements.txt
python -m uvicorn app.main:app --reload --port 8000
```

### Frontend Development
```bash
cd frontend
npm install
npm run dev  # Vite dev server on port 5173
```

### Running Tests
```bash
cd backend
pytest -v                    # All tests
pytest --cov=app           # Coverage report
pytest -k image_solver     # Only image solver tests (20 tests)
```

### Database Migrations
```bash
cd backend
alembic upgrade head       # Apply migrations
alembic revision --autogenerate -m "Add feature"  # Create new migration
alembic downgrade -1       # Revert last migration
```

### Load Updated Curriculum
```bash
cd backend
python scripts/load_curriculum.py --batch-size 128 --retry-failed
```

## Key Development Conventions

### Critical Rules (Never Violate!)
1. **No External AI APIs** — Use Ollama only (never OpenAI, Anthropic, etc.)
2. **JWT on Every Endpoint** — Auth required, role-based access
3. **Bangla-First i18n** — All text via i18next keys, never hardcoded
4. **Image Security** — MIME + magic bytes validation, max 10MB, 20/hour rate limit
5. **SQLAlchemy Only** — No raw SQL queries
6. **Offline-First PWA** — Service Worker + IndexedDB mandatory
7. **bcrypt Cost 12** — Always use for password hashing
8. **130+ Tests Required** — 85%+ coverage before commit
9. **Alembic Migrations** — Never modify schema directly
10. **Debug=false in Production** — Security critical

### Image Solver Feature (NEW)
- See `.copilot-instructions.md` → references/image-solver.md
- Input: image (JPEG/PNG/WEBP/GIF, <10MB)
- Output: extracted question + step-by-step solution + NCTB sources
- Backend: POST /api/v1/chat/solve-image (VisionService + LLaVA)
- Frontend: ImageUploadButton + ImageAnswerCard components
- Offline: IndexedDB queue with auto-sync

## Architecture

**System Overview:**
```
┌─────────────────────┐
│   React Frontend    │
│  (Student/Teacher/  │
│  Parent Dashboards) │
└──────────┬──────────┘
           │ HTTPS/JWT
┌──────────▼──────────┐
│   FastAPI Gateway   │
│  (Port 8000)        │
└──────────┬──────────┘
           │
    ┌──────┴──────────────────────┐
    │                             │
┌───▼────────────┐     ┌─────────▼──────────┐
│ PostgreSQL     │     │  AI/ML Services    │
│ (Users,        │     │  ├─ Ollama         │
│  Progress,     │     │  ├─ ChromaDB       │
│  Quizzes)      │     │  └─ LLaVA/Whisper/│
└────────────────┘     │    Coqui TTS       │
                       └────────────────────┘
                       
┌────────────────┐     ┌────────────────────┐
│   MongoDB      │     │   Redis            │
│ (Chat, Images,│     │ (Sessions, Cache,  │
│  Curriculum)  │     │  Rate Limit)       │
└────────────────┘     └────────────────────┘
```

For detailed architecture, see [.copilot-instructions.md](.copilot-instructions.md) → references/architecture.md

## Testing

**Test Coverage:** 130+ tests across 9 test files
- auth (20), chat (15), image_solver (20), quiz (25), gamification (15), RAG (15), voice (10), teacher (10), parent (10)

**Coverage Target:** 85%+ overall, 100% for critical modules (auth, vision)

**Run Tests:**
```bash
pytest                      # All tests
pytest --cov=app          # Coverage report
pytest -v --tb=short     # Verbose with short traceback
pytest -k image_solver   # Only image solver tests
```

## Deployment

### Production Checklist
- [ ] All tests passing (pytest --cov=app ≥85%)
- [ ] Environment variables updated (`.env` production values)
- [ ] CORS origins whitelist updated
- [ ] JWT_SECRET_KEY regenerated (NOT the default)
- [ ] Database backups configured
- [ ] Ollama models pre-pulled
- [ ] HTTPS/TLS certificates configured
- [ ] Email/SMS credentials updated
- [ ] Monitoring (Sentry/DataDog) configured
- [ ] Health checks verified

## Common Commands

```bash
# Services
docker-compose -f assets/docker-compose.yml up -d    # Start
docker-compose down                                   # Stop
docker-compose logs -f backend                       # Logs
docker-compose ps                                    # Status

# Backend
cd backend && python -m uvicorn app.main:app --reload
cd backend && pytest -v --cov=app
cd backend && alembic upgrade head

# Frontend
cd frontend && npm run dev
cd frontend && npm run build
cd frontend && npm run lint

# Database
psql postgresql://shikkhasathi_user:shikkhasathi_pass@localhost:5432/shikkhasathi
mongosh mongodb://shikkhasathi_user:shikkhasathi_pass@localhost:27017/shikkhasathi
redis-cli -a shikkhasathi_redis_pass

# Ollama models
docker exec shikkhasathi-ollama ollama list
docker exec shikkhasathi-ollama ollama pull llama3.2:1b
```

## Documentation

All architecture decisions, code patterns, and implementation details are in `.copilot-instructions.md`:

- **Full Architecture** → references/architecture.md
- **Image Solver Feature** → references/image-solver.md (most detailed)
- **Database Design** → references/database-schema.md
- **AI Pipelines** → references/ai-pipeline.md
- **Frontend Patterns** → references/frontend-components.md
- **Gamification System** → references/gamification.md
- **Offline PWA** → references/offline-pwa.md
- **Testing Guide** → references/testing.md
- **Development Setup** → .copilot-instructions.md (Workspace Development Guide)

## Support

For development guidance, GitHub Copilot Chat will reference `.copilot-instructions.md` automatically when you ask questions about the project.

**Example Copilot prompts:**
- "How do I add a new API endpoint?"
- "Help me debug the image solver"
- "What are the database migrations?"
- "Show me the testing patterns"

## License

Open Source — Built for Bangladesh Education

---

**Version:** 0.1.0 (MVP)  
**Last Updated:** April 2026  
**Team:** AI Education Lab
