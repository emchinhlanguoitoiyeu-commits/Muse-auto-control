# MUSE AI CONTROL

Android control panel + FastAPI backend for an 8-agent video-production studio.

> MVP status: functional project/task control plane with seeded agent profiles. Muse account automation is intentionally **not** implemented until an official, permitted integration is verified. No private endpoints, session-cookie extraction, identity spoofing, or quota bypass.

## What is included

- Android app: Kotlin, Jetpack Compose, Material 3.
- Backend: FastAPI + SQLAlchemy.
- Database: SQLite for local quick-start; PostgreSQL supported through `DATABASE_URL`.
- Eight seeded agent profiles: CEO + seven workers.
- Projects and task queue: create/list/update status.
- Audit event records for task creation/status changes.
- GitHub Actions workflow to build a debug APK.
- Docker Compose for local backend + PostgreSQL.

## Repository layout

```text
android/                 Android app
backend/                 FastAPI service and tests
database/                PostgreSQL schema
docs/                    Architecture, security, setup
.github/workflows/       CI build
docker-compose.yml
.env.example
```

## Quick start — backend (Windows PowerShell)

```powershell
cd backend
py -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item ..\.env.example .env
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

Open `http://127.0.0.1:8000/docs`.

For a local-only development server, leave `MUSE_API_KEY` empty. Before exposing the backend to the internet, set a long random key and use HTTPS. Never commit `.env`.

## Quick start — backend (Docker)

```bash
docker compose up --build
```

The API will be available at `http://localhost:8000`.

## Android

1. Install Android Studio and Android SDK Platform 37.
2. Open the `android/` folder in Android Studio.
3. Let Gradle sync and install missing SDK components if prompted.
4. Run the `app` configuration on an emulator or physical device.
5. For Android Emulator, API base URL is `http://10.0.2.2:8000`.
6. For a physical phone, use the Windows PC's LAN IP, e.g. `http://192.168.1.20:8000`, while both devices are on the same trusted Wi-Fi.

The debug manifest permits cleartext HTTP only in debug builds. Release builds require HTTPS. The app keeps the API key in memory only; it is not persisted.

## Build APK with GitHub Actions

Push this repository to a private GitHub repo. The workflow `.github/workflows/android.yml` runs on push and can be started manually. Download `app-debug.apk` from the successful workflow run's Artifacts section.

## First-run limitations

- The app starts in local demo mode. Configure API URL and optional API key, then tap **Connect**.
- The eight profiles are roles/configurations, not proof that eight Muse sessions are connected.
- `Muse adapter` is marked `NOT_AVAILABLE` until an official supported integration exists.
- No paid API or automatic purchase is enabled.
- No automatic video rendering is included in this first milestone.

## Next milestones

1. Owner authentication + proper RBAC.
2. Managed PostgreSQL (staging first), migrations, backups and restore test.
3. Write Gateway with idempotency, version checks and append-only events.
4. Queue workers, lease/heartbeat, bounded retry and dead-letter queue.
5. Verified AI engine adapters, QC pipeline, media storage and FFmpeg worker.
6. Production release signing and HTTPS deployment.

See `docs/` before deploying.
