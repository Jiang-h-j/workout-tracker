-- MySQL 8.0.16+，在已选中的空数据库中执行。设计取舍见 docs/database-design.md。
SET NAMES utf8mb4;

CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    nickname VARCHAR(32) NOT NULL,
    account VARCHAR(64) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    `role` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 普通用户，1 管理员',
    token_version INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '登录和退出时递增，校验 JWT 时比对',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_users_account (account),
    CONSTRAINT chk_users_role CHECK (`role` IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户账户';

CREATE TABLE exercise_categories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(32) NOT NULL,
    UNIQUE KEY uk_exercise_categories_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='训练类别';

CREATE TABLE muscle_groups (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(32) NOT NULL,
    UNIQUE KEY uk_muscle_groups_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='目标肌群';

CREATE TABLE exercises (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(64) NOT NULL,
    description TEXT NOT NULL,
    category_id BIGINT,
    muscle_group_id BIGINT COMMENT '主要目标肌群',
    deleted_at DATETIME,
    UNIQUE KEY uk_exercises_name (name),
    KEY idx_exercises_category (category_id),
    KEY idx_exercises_muscle (muscle_group_id),
    CONSTRAINT fk_exercises_category FOREIGN KEY (category_id)
        REFERENCES exercise_categories (id) ON DELETE RESTRICT,
    CONSTRAINT fk_exercises_muscle FOREIGN KEY (muscle_group_id)
        REFERENCES muscle_groups (id) ON DELETE RESTRICT,
    CONSTRAINT chk_exercises_classification CHECK (category_id IS NOT NULL OR muscle_group_id IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='公共训练动作库';

CREATE TABLE workout_plans (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    name VARCHAR(64) NOT NULL,
    notes TEXT,
    deleted_at DATETIME,
    active_name VARCHAR(64) GENERATED ALWAYS AS (CASE WHEN deleted_at IS NULL THEN name END) VIRTUAL,
    UNIQUE KEY uk_plans_active_name (user_id, active_name),
    UNIQUE KEY uk_plans_owner (user_id, id),
    CONSTRAINT fk_plans_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='可重复使用的个人训练计划';

CREATE TABLE plan_exercises (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    plan_id BIGINT NOT NULL,
    exercise_id BIGINT NOT NULL,
    sort_order SMALLINT UNSIGNED NOT NULL COMMENT '计划内的执行顺序，从 1 开始',
    sets SMALLINT UNSIGNED COMMENT '目标组数',
    reps SMALLINT UNSIGNED COMMENT '每组目标次数',
    weight DECIMAL(6,2) COMMENT '目标负重（kg），0 表示无额外负重，NULL 表示未指定',
    UNIQUE KEY uk_plan_exercises_order (plan_id, sort_order),
    KEY idx_plan_exercises_exercise (exercise_id),
    CONSTRAINT fk_plan_exercises_plan FOREIGN KEY (plan_id)
        REFERENCES workout_plans (id) ON DELETE CASCADE,
    CONSTRAINT fk_plan_exercises_exercise FOREIGN KEY (exercise_id)
        REFERENCES exercises (id) ON DELETE RESTRICT,
    CONSTRAINT chk_plan_exercises_order CHECK (sort_order > 0),
    CONSTRAINT chk_plan_exercises_sets CHECK (sets > 0),
    CONSTRAINT chk_plan_exercises_reps CHECK (reps > 0),
    CONSTRAINT chk_plan_exercises_weight CHECK (weight >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='计划内的动作与可选训练目标';

CREATE TABLE workout_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL,
    plan_id BIGINT NOT NULL,
    scheduled_date DATE NOT NULL COMMENT '按业务时区确定的日历日期',
    status TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0 待训练，1 已练，2 未练',
    UNIQUE KEY uk_logs_user_date (user_id, scheduled_date),
    KEY idx_logs_owner_plan (user_id, plan_id),
    KEY idx_status_scheduled_date (status, scheduled_date),
    CONSTRAINT fk_logs_owner_plan FOREIGN KEY (user_id, plan_id)
        REFERENCES workout_plans (user_id, id) ON DELETE RESTRICT,
    CONSTRAINT chk_logs_status CHECK (status IN (0, 1, 2))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='个人日程与打卡记录，每人每天最多一条';

CREATE TABLE workout_sets (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    workout_log_id BIGINT NOT NULL,
    exercise_id BIGINT NOT NULL,
    set_no SMALLINT UNSIGNED NOT NULL COMMENT '当日同一动作从 1 连续编号，包括不同重量的组',
    reps SMALLINT UNSIGNED COMMENT '实际次数，NULL 表示未记录',
    weight DECIMAL(6,2) COMMENT '实际负重（kg），0 表示无额外负重，NULL 表示未记录',
    UNIQUE KEY uk_workout_sets_number (workout_log_id, exercise_id, set_no),
    KEY idx_workout_sets_exercise (exercise_id),
    CONSTRAINT fk_workout_sets_log FOREIGN KEY (workout_log_id)
        REFERENCES workout_logs (id) ON DELETE RESTRICT,
    CONSTRAINT fk_workout_sets_exercise FOREIGN KEY (exercise_id)
        REFERENCES exercises (id) ON DELETE RESTRICT,
    CONSTRAINT chk_workout_sets_number CHECK (set_no > 0),
    CONSTRAINT chk_workout_sets_reps CHECK (reps > 0),
    CONSTRAINT chk_workout_sets_weight CHECK (weight >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='打卡时确认的逐组训练数据';
