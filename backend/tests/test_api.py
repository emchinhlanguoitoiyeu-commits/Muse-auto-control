import os
os.environ["DATABASE_URL"] = "sqlite:///./test_muse.db"
os.environ["MUSE_API_KEY"] = ""
from fastapi.testclient import TestClient
from app.main import app

def test_health():
    with TestClient(app) as client:
        r = client.get("/health")
        assert r.status_code == 200
        assert r.json()["status"] == "ok"

def test_agents_seeded():
    with TestClient(app) as client:
        r = client.get("/api/v1/agents")
        assert r.status_code == 200
        assert len(r.json()) == 8

def test_create_task_for_worker():
    with TestClient(app) as client:
        r = client.post("/api/v1/tasks", json={
            "title": "Write a short script",
            "assigned_to": "MUSE-02",
            "priority": "NORMAL",
            "status": "QUEUED"
        })
        assert r.status_code == 201
        assert r.json()["assigned_to"] == "MUSE-02"

def test_project_and_version_conflict():
    with TestClient(app) as client:
        p = client.post("/api/v1/projects", json={"name": "Episode 001", "language": "vi", "format": "9:16"})
        assert p.status_code == 201
        assert client.get("/api/v1/projects").status_code == 200
        t = client.post("/api/v1/tasks", json={"title": "QC episode", "assigned_to": "MUSE-07"}).json()
        ok = client.patch(f"/api/v1/tasks/{t['id']}/status", json={"status": "RUNNING", "expected_version": t["version"]})
        assert ok.status_code == 200 and ok.json()["version"] == t["version"] + 1
        conflict = client.patch(f"/api/v1/tasks/{t['id']}/status", json={"status": "QC_PENDING", "expected_version": t["version"]})
        assert conflict.status_code == 409
        assert client.get(f"/api/v1/tasks/{t['id']}/events").status_code == 200
