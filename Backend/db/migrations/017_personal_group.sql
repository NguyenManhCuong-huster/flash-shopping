-- =====================================================================
-- [Hướng 2: Personal Group ngầm]
-- Mỗi user luôn có ít nhất một nhóm để dùng Tủ lạnh, Mua sắm, Bữa ăn,...
-- Nếu chưa có nhóm gia đình thực sự, hệ thống sẽ gán một "nhóm cá nhân"
-- (is_personal = true) ngay khi xác minh email / đăng nhập.
-- =====================================================================

-- 1. Thêm cột phân loại nhóm
ALTER TABLE groups ADD COLUMN IF NOT EXISTS is_personal BOOLEAN NOT NULL DEFAULT FALSE;

-- 2. Backfill: tạo nhóm cá nhân ngầm cho mọi user đã có tài khoản nhưng
--    chưa tham gia nhóm nào (dữ liệu tồn tại trước migration này).
DO $$
DECLARE
  rec RECORD;
  new_group_id BIGINT;
BEGIN
  FOR rec IN
    SELECT us.id, us.name
    FROM users us
    WHERE NOT EXISTS (SELECT 1 FROM group_members gm WHERE gm.user_id = us.id)
  LOOP
    INSERT INTO groups (name, group_code, is_personal)
    VALUES (('Nhóm cá nhân của ' || rec.name)::varchar(100), ('P' || lpad(rec.id::text, 7, '0')), true)
    RETURNING id INTO new_group_id;

    INSERT INTO group_members (group_id, user_id, role)
    VALUES (new_group_id, rec.id, 'leader');
  END LOOP;
END $$;
