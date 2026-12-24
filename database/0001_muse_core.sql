-- PostgreSQL initial schema. Apply to a private schema/database after review.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS agents (
  id text PRIMARY KEY,
  name text NOT NULL,
  role text NOT NULL,
  status text NOT NULL DEFAULT 'CONFIGURED',
  integration_status text NOT NULL DEFAULT 'NOT_AVAILABLE',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  language text NOT NULL DEFAULT 'vi',
  format text NOT NULL DEFAULT '9:16',
  status text NOT NULL DEFAULT 'ACTIVE',
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  assigned_to text NOT NULL REFERENCES agents(id),
  priority text NOT NULL DEFAULT 'NORMAL',
  status text NOT NULL DEFAULT 'QUEUED',
  version integer NOT NULL DEFAULT 1,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_tasks_status_created ON tasks(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_tasks_assigned_to ON tasks(assigned_to);

CREATE TABLE IF NOT EXISTS task_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  task_id uuid NOT NULL REFERENCES tasks(id),
  event_type text NOT NULL,
  actor text NOT NULL DEFAULT 'OWNER',
  details text NOT NULL DEFAULT '',
  created_at timestamptz NOT NULL DEFAULT now()
);

INSERT INTO agents (id, name, role) VALUES
('MUSE-CEO','Muse CEO','CEO / Điều phối'),
('MUSE-02','Muse 02','Script / Kịch bản'),
('MUSE-03','Muse 03','Storyboard / Phân cảnh'),
('MUSE-04','Muse 04','Prompt / Chuẩn hóa prompt'),
('MUSE-05','Muse 05','Production A'),
('MUSE-06','Muse 06','Production B'),
('MUSE-07','Muse 07','QC / Kiểm tra chất lượng'),
('MUSE-08','Muse 08','Post-production / Hậu kỳ')
ON CONFLICT (id) DO NOTHING;
