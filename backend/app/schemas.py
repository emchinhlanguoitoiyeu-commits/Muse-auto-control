from datetime import datetime
from pydantic import BaseModel, Field, ConfigDict

class AgentOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    name: str
    role: str
    status: str
    integration_status: str

class TaskCreate(BaseModel):
    title: str = Field(min_length=2, max_length=240)
    assigned_to: str
    priority: str = Field(default="NORMAL", pattern="^(LOW|NORMAL|HIGH|URGENT)$")
    status: str = Field(default="QUEUED", pattern="^(DRAFT|QUEUED)$")

class TaskOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    title: str
    assigned_to: str
    priority: str
    status: str
    version: int
    created_at: datetime

class TaskStatusUpdate(BaseModel):
    status: str = Field(pattern="^(QUEUED|RUNNING|WAITING_QUOTA|RETRYING|QC_PENDING|NEEDS_REVISION|APPROVED|FAILED|CANCELLED)$")
    expected_version: int | None = Field(default=None, ge=1)

class ProjectCreate(BaseModel):
    name: str = Field(min_length=2, max_length=200)
    language: str = Field(default="vi", min_length=2, max_length=20)
    format: str = Field(default="9:16", pattern="^(9:16|16:9|1:1|4:5)$")

class ProjectOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    name: str
    language: str
    format: str
    status: str
    created_at: datetime
