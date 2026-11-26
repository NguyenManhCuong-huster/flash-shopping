-- 1. TẠO BẢNG recipe_steps: Lưu các bước thực hiện của công thức
CREATE TABLE recipe_steps (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    recipe_id   BIGINT NOT NULL,
    step_number INT NOT NULL,
    title       VARCHAR(150) NOT NULL DEFAULT '',
    description TEXT NOT NULL,
    FOREIGN KEY (recipe_id)
        REFERENCES recipes (id)
        ON DELETE CASCADE
);

CREATE INDEX recipe_steps_recipe_idx
    ON recipe_steps (recipe_id, step_number);


-- 2. XÓA KHÓA NGOẠI LIÊN QUAN ĐẾN food_id TRONG recipes
ALTER TABLE recipes
    DROP CONSTRAINT IF EXISTS recipes_group_id_food_id_fkey;


-- 3. XÓA CỘT food_id VÀ html_content TRONG recipes
ALTER TABLE recipes
    DROP COLUMN IF EXISTS food_id,
    DROP COLUMN IF EXISTS html_content;


-- 4. XÓA KHÓA NGOẠI LIÊN QUAN ĐẾN food_id TRONG meal_plans
ALTER TABLE meal_plans
    DROP CONSTRAINT IF EXISTS meal_plans_group_id_food_id_fkey;


-- 5. XÓA CỘT food_id TRONG meal_plans
ALTER TABLE meal_plans
    DROP COLUMN IF EXISTS food_id;


-- 6. THÊM CỘT is_main_ingredient TRONG recipe_ingredients
ALTER TABLE recipe_ingredients
    ADD COLUMN is_main_ingredient BOOLEAN NOT NULL DEFAULT FALSE;