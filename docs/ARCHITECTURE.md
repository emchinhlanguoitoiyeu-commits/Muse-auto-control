# Architecture

## Components

- Android app: dashboard, agent roster, projects/tasks, connection settings.
- FastAPI: authenticated REST API, validation, task orchestration boundary.
- PostgreSQL: durable production source of truth. SQLite is for local development only.
- Worker service (future): claims queued jobs using leases, heartbeat and bounded retries.
- Object storage (future): video/audio/image binaries; database stores metadata and checksums.

## Agent roster

| ID | Name | Role | Authority |
|---|---|---|---|
| MUSE-CEO | Muse CEO | CEO | Plan, assign, monitor, exception reporting |
| MUSE-02 | Muse 02 | Script | Script and dialogue |
| MUSE-03 | Muse 03 | Storyboard | Scene breakdown |
| MUSE-04 | Muse 04 | Prompt | Prompt preparation |
| MUSE-05 | Muse 05 | Production A | Generate assigned scenes through verified engines |
| MUSE-06 | Muse 06 | Production B | Backup/parallel assigned production |
| MUSE-07 | Muse 07 | QC | Inspect and record QC; cannot approve own production |
| MUSE-08 | Muse 08 | Post-production | Edit, subtitles, audio and export |

Workers do not delegate or self-approve. Owner remains the only top-level authority.

## Task lifecycle

`DRAFT -> QUEUED -> RUNNING -> QC_PENDING -> APPROVED`

Alternative states: `WAITING_QUOTA`, `RETRYING`, `NEEDS_REVISION`, `FAILED`, `CANCELLED`.

Quota values must include source and observation time. Unknown quota is displayed as unknown, never guessed.

## Integration boundary

The Muse adapter is deliberately a placeholder until an official, documented, permitted integration is confirmed. A UI profile is not a live account connection. Engine adapters must expose actual capabilities and return `NOT_SUPPORTED` where appropriate.
