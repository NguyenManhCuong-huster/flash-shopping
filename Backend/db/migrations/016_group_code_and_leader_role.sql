-- 1. Mã nhóm (6-8 ký tự A-Z/2-9, duy nhất) để người dùng khác tham gia nhóm
ALTER TABLE groups ADD COLUMN IF NOT EXISTS group_code VARCHAR(8);

DO $$
DECLARE
  r RECORD;
  c TEXT;
  alphabet CONSTANT TEXT := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
BEGIN
  FOR r IN SELECT id FROM groups WHERE group_code IS NULL LOOP
    LOOP
      c := (SELECT string_agg(substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1), '')
              FROM generate_series(1, 8));
      EXIT WHEN NOT EXISTS (SELECT 1 FROM groups WHERE group_code = c);
    END LOOP;
    UPDATE groups SET group_code = c WHERE id = r.id;
  END LOOP;
END $$;

ALTER TABLE groups ALTER COLUMN group_code SET NOT NULL;
ALTER TABLE groups ADD CONSTRAINT groups_group_code_format_check CHECK (group_code ~ '^[A-Z0-9]{6,8}$');
CREATE UNIQUE INDEX groups_group_code_uq ON groups (group_code);

-- 2. Vai trò trong nhóm: admin -> leader (system_role = admin của users giữ nguyên)
ALTER TABLE group_members DROP CONSTRAINT IF EXISTS group_members_role_check;
DROP INDEX IF EXISTS group_members_one_admin_uq;
UPDATE group_members SET role = 'leader' WHERE role = 'admin';
ALTER TABLE group_members ADD CONSTRAINT group_members_role_check CHECK (role IN ('leader', 'member'));
CREATE UNIQUE INDEX group_members_one_leader_uq ON group_members (group_id) WHERE role = 'leader';
