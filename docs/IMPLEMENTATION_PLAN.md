# Implementation plan

- [x] Stage 0: repository skeleton and technical boundaries.
- [x] Stage 1 MVP: Android dashboard, eight agent profiles, task creation/list, backend health and REST API.
- [x] Stage 1 backend: SQLAlchemy models, seed data, API key gate, audit events and tests.
- [ ] Stage 2: managed PostgreSQL staging, migration tool, Owner authentication and RBAC.
- [ ] Stage 3: Write Gateway, idempotency keys, optimistic version checks, append-only event stream.
- [ ] Stage 4: queue workers, lease timeout, heartbeat, bounded retry, dead-letter queue.
- [ ] Stage 5: official/verified AI adapters, quota snapshots and cost approval.
- [ ] Stage 6: three-round QC, asset storage, FFmpeg post-production worker.
- [ ] Stage 7: release signing, HTTPS deployment, backup/restore and device testing.
