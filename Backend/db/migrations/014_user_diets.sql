-- Chế độ ăn đặc biệt của từng người dùng (ăn chay, tiểu đường, ...).
-- Mã chế độ ăn (profiles) lấy từ skill Backend/skills/diet/profiles/*.json, được kiểm tra ở tầng ứng dụng
-- nên không có khóa ngoại. Chế độ ăn gắn với NGƯỜI (đi theo người khi đổi nhóm); thành viên cùng nhóm xem được.
CREATE TABLE IF NOT EXISTS user_diets (
  user_id    BIGINT PRIMARY KEY REFERENCES users (id) ON DELETE CASCADE,
  profiles   TEXT[] NOT NULL DEFAULT '{}',
  note       TEXT CHECK (note IS NULL OR length(note) <= 500),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
