import os
import secrets
from fastapi import Header, HTTPException

def require_api_key(x_api_key: str | None = Header(default=None)):
    expected = os.getenv("MUSE_API_KEY", "").strip()
    if not expected:
        # Local development convenience only. Production must set MUSE_API_KEY
        # and terminate TLS in front of this service.
        return
    if not x_api_key or not secrets.compare_digest(x_api_key, expected):
        raise HTTPException(status_code=401, detail="Invalid or missing API key")
