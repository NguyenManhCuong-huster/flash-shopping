-- Đổi tên shopping_lists -> shopping_sessions trước (DB cũ chưa chạy 011). DB mới tạo từ 001 thì bỏ qua.
DO $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_catalog.pg_class c
    JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
    WHERE c.relname = 'shopping_lists'
      AND c.relkind = 'r'
      AND n.nspname = 'public'
  ) THEN
    ALTER TABLE shopping_lists RENAME TO shopping_sessions;

    ALTER TABLE shopping_sessions RENAME CONSTRAINT shopping_lists_group_id_uq
      TO shopping_sessions_group_id_uq;
    ALTER INDEX IF EXISTS shopping_lists_group_date_idx
      RENAME TO shopping_sessions_group_date_idx;
    ALTER INDEX IF EXISTS shopping_lists_completed_at_idx
      RENAME TO shopping_sessions_completed_at_idx;
  END IF;
END $$;

-- Thêm cột completed_at cho shopping_sessions (thời điểm đơn mua hoàn tất)
ALTER TABLE shopping_sessions
ADD COLUMN completed_at TIMESTAMPTZ;

-- Cho phép shopping_date NULL vì sẽ thay thế bằng createdAt/completedAt
ALTER TABLE shopping_sessions ALTER COLUMN shopping_date DROP NOT NULL;

DROP INDEX IF EXISTS shopping_sessions_group_date_idx;

-- Index hỗ trợ truy vấn danh sách đã hoàn thành
CREATE INDEX shopping_sessions_completed_at_idx ON shopping_sessions (completed_at) WHERE completed_at IS NOT NULL;