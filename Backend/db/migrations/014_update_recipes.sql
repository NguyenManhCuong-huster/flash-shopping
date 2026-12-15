-- 1. Bổ sung thời gian nấu và khẩu phần cho recipes
ALTER TABLE recipes
    ADD COLUMN IF NOT EXISTS cooking_time_minutes INTEGER NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS servings INTEGER NOT NULL DEFAULT 1;

-- 2. Đổi tên cột meal_name thành meal_period
ALTER TABLE meal_plans
    RENAME COLUMN meal_name TO meal_period;

-- 3. Xóa CHECK constraint cũ
ALTER TABLE meal_plans
    DROP CONSTRAINT IF EXISTS meal_plans_meal_name_check;

-- 4. Tạo CHECK constraint mới
ALTER TABLE meal_plans
    ADD CONSTRAINT meal_plans_meal_period_check
    CHECK (
        meal_period IN ('breakfast', 'lunch', 'dinner')
    );

-- 5. Bổ sung cột date
ALTER TABLE meal_plans
    ADD COLUMN IF NOT EXISTS date DATE NOT NULL DEFAULT CURRENT_DATE;