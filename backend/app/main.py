from contextlib import asynccontextmanager
from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import select
from .db import Base, engine, get_db
from .models import Agent, Project, Task, TaskEvent
from .schemas import AgentOut, ProjectCreate, ProjectOut, TaskCreate, TaskOut, TaskStatusUpdate
from .security import require_api_key

AGENTS = [
    ("MUSE-CEO", "Muse CEO", "CEO / Điều phối"),
    ("MUSE-02", "Muse 02", "Script / Kịch bản"),
    ("MUSE-03", "Muse 03", "Storyboard / Phân cảnh"),
    ("MUSE-04", "Muse 04", "Prompt / Chuẩn hóa prompt"),
    ("MUSE-05", "Muse 05", "Production A"),
    ("MUSE-06", "Muse 06", "Production B"),
    ("MUSE-07", "Muse 07", "QC / Kiểm tra chất lượng"),
    ("MUSE-08", "Muse 08", "Post-production / Hậu kỳ"),
]

@asynccontextmanager
async def lifespan(app: FastAPI):
    Base.metadata.create_all(bind=engine)
    with Session(engine) as db:
        for agent_id, name, role in AGENTS:
            if db.get(Agent, agent_id) is None:
                db.add(Agent(id=agent_id, name=name, role=role, status="CONFIGURED",
                             integration_status="NOT_AVAILABLE"))
        db.commit()
    yield

app = FastAPI(title="MUSE AI CONTROL API", version="0.1.0", lifespan=lifespan)

@app.get("/health")
def health():
    return {"status": "ok", "service": "muse-ai-control-api", "integration": "control-plane-only"}

@app.get("/api/v1/agents", response_model=list[AgentOut], dependencies=[Depends(require_api_key)])
def list_agents(db: Session = Depends(get_db)):
    return db.scalars(select(Agent).order_by(Agent.id)).all()

@app.get("/api/v1/projects", response_model=list[ProjectOut], dependencies=[Depends(require_api_key)])
def list_projects(db: Session = Depends(get_db)):
    return db.scalars(select(Project).order_by(Project.created_at.desc())).all()

@app.post("/api/v1/projects", response_model=ProjectOut, status_code=201, dependencies=[Depends(require_api_key)])
def create_project(payload: ProjectCreate, db: Session = Depends(get_db)):
    project = Project(**payload.model_dump())
    db.add(project); db.commit(); db.refresh(project)
    return project

@app.get("/api/v1/tasks", response_model=list[TaskOut], dependencies=[Depends(require_api_key)])
def list_tasks(db: Session = Depends(get_db)):
    return db.scalars(select(Task).order_by(Task.created_at.desc())).all()

@app.post("/api/v1/tasks", response_model=TaskOut, status_code=201, dependencies=[Depends(require_api_key)])
def create_task(payload: TaskCreate, db: Session = Depends(get_db)):
    agent = db.get(Agent, payload.assigned_to)
    if agent is None:
        raise HTTPException(status_code=400, detail="Unknown assigned_to agent")
    if agent.id == "MUSE-CEO":
        raise HTTPException(status_code=400, detail="CEO coordinates; assign execution tasks to a worker")
    task = Task(title=payload.title, assigned_to=payload.assigned_to,
                priority=payload.priority, status=payload.status)
    db.add(task)
    db.flush()
    db.add(TaskEvent(task_id=task.id, event_type="TASK_CREATED", actor="OWNER",
                     details=f"Assigned to {payload.assigned_to}"))
    db.commit()
    db.refresh(task)
    return task

@app.patch("/api/v1/tasks/{task_id}/status", response_model=TaskOut, dependencies=[Depends(require_api_key)])
def update_task_status(task_id: str, payload: TaskStatusUpdate, db: Session = Depends(get_db)):
    task = db.get(Task, task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    if payload.expected_version is not None and payload.expected_version != task.version:
        raise HTTPException(status_code=409, detail="Task version conflict; reload before updating")
    previous = task.status
    task.status = payload.status
    task.version += 1
    db.add(TaskEvent(task_id=task.id, event_type="STATUS_CHANGED", actor="OWNER",
                     details=f"{previous} -> {payload.status}"))
    db.commit()
    db.refresh(task)
    return task

@app.get("/api/v1/tasks/{task_id}/events", dependencies=[Depends(require_api_key)])
def task_events(task_id: str, db: Session = Depends(get_db)):
    if db.get(Task, task_id) is None:
        raise HTTPException(status_code=404, detail="Task not found")
    events = db.scalars(select(TaskEvent).where(TaskEvent.task_id == task_id).order_by(TaskEvent.created_at)).all()
    return [{"id": e.id, "event_type": e.event_type, "actor": e.actor,
             "details": e.details, "created_at": e.created_at.isoformat()} for e in events]
