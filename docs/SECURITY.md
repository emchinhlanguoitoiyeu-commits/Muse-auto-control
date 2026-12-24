# Security checklist

## Local development
- Keep the backend bound to a trusted network only.
- Do not commit `.env`, API keys, passwords, cookies or session tokens.
- The Android app holds the entered API key in memory only.
- Debug Android builds allow HTTP for local testing only.

## Before internet deployment
- Set `MUSE_API_KEY` to a long random secret (or replace this MVP key with proper user authentication).
- Put the API behind HTTPS/TLS.
- Restrict network ingress; do not expose PostgreSQL publicly.
- Use a secret manager for production secrets.
- Add owner accounts, MFA, RBAC, rate limiting, audit retention and key rotation.
- Configure managed database backups and perform a restore test.
- Use object storage for media, with private buckets and signed URLs.
- Review dependency vulnerabilities and pin deployment images.

This MVP's shared API key is a bootstrap gate, not enterprise-grade multi-user authentication. Do not treat it as the final production security model.
