# API contract

All `/api/v1/*` endpoints accept `X-API-Key` when `MUSE_API_KEY` is configured.

- `GET /health` — liveness check.
- `GET /api/v1/agents` — eight seeded agent profiles.
- `GET /api/v1/tasks` — tasks newest first.
- `POST /api/v1/tasks` — create task for a worker.
- `PATCH /api/v1/tasks/{id}/status` — update task status.
- `GET /api/v1/tasks/{id}/events` — audit events for a task.

Example create payload:

```json
{
  "title": "Write script for episode 001",
  "assigned_to": "MUSE-02",
  "priority": "NORMAL",
  "status": "QUEUED"
}
```
- `GET /api/v1/projects` — projects newest first.
- `POST /api/v1/projects` — create project (`name`, `language`, `format`).
- Task status updates accept optional `expected_version`; stale versions return HTTP 409.
