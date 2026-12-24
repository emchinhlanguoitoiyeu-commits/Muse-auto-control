# Deployment

## Local Docker
1. Copy `.env.example` to `.env`; set a long random `POSTGRES_PASSWORD` and `MUSE_API_KEY`. Never commit `.env`.
2. Run `docker compose up --build`.
3. Verify `GET http://localhost:8000/health`, then use `X-API-Key` for `/api/v1/*`.

## Production boundary
This MVP is a control plane only. Before internet exposure: terminate HTTPS at a reverse proxy, restrict ingress, use managed PostgreSQL with backups/restore drills, replace the shared API key with owner authentication/RBAC, add rate limiting and secret rotation. Muse automation remains `NOT_AVAILABLE` until an official permitted integration is verified; no private endpoints, cookies, identity spoofing, or quota bypass.
