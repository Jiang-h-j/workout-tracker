-- 在已执行 schema.sql 的 MySQL 8.0.16+ 数据库中，使用同一连接运行整个脚本。
SET NAMES utf8mb4;

CREATE TEMPORARY TABLE seed_workout_exercises (
    name VARCHAR(64) PRIMARY KEY,
    description TEXT NOT NULL,
    category_name VARCHAR(32) NOT NULL,
    muscle_name VARCHAR(32) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO seed_workout_exercises (name, description, category_name, muscle_name) VALUES
    ('杠铃卧推', '仰卧于平凳，双脚踩稳，控制杠铃下落至胸前，再向上推起。', '力量训练', '胸部'),
    ('哑铃卧推', '仰卧于平凳，双手将哑铃从胸部两侧推起，再缓慢下放。', '力量训练', '胸部'),
    ('上斜哑铃卧推', '仰卧于上斜凳，将哑铃从上胸两侧推向上方，控制下放。', '力量训练', '胸部'),
    ('哑铃飞鸟', '仰卧持铃，保持肘部微屈，双臂向两侧打开至舒适幅度，再沿弧线合拢。', '力量训练', '胸部'),
    ('俯卧撑', '双手撑地，保持躯干平直，屈肘下降后推起身体。', '力量训练', '胸部'),

    ('引体向上', '双手握杠，收紧背部，将身体拉向单杠，再控制下降。', '力量训练', '背部'),
    ('高位下拉', '坐稳并固定大腿，将横杆拉向上胸，缓慢向上还原。', '力量训练', '背部'),
    ('杠铃划船', '屈髋俯身并保持背部稳定，将杠铃拉向腹部，再缓慢下放。', '力量训练', '背部'),
    ('坐姿划船', '坐姿握住把手，保持躯干稳定，向腹部拉动把手后控制还原。', '力量训练', '背部'),

    ('杠铃深蹲', '将杠铃稳放在上背部，屈髋屈膝下蹲，膝盖与脚尖同向，再蹬地站起。', '力量训练', '腿部'),
    ('腿举', '背部贴靠座椅，双脚踩稳踏板，屈膝回收后蹬出，避免膝关节过伸。', '力量训练', '腿部'),
    ('腿屈伸', '坐姿将小腿置于滚垫后方，伸膝抬起滚垫，再控制放下。', '力量训练', '腿部'),
    ('腿弯举', '俯卧于腿弯举机，屈膝将滚垫向臀部带动，再缓慢伸膝还原。', '力量训练', '腿部'),

    ('哑铃推举', '坐姿或站姿将哑铃从肩部两侧推至头顶，再控制下放。', '力量训练', '肩部'),
    ('哑铃侧平举', '双手持铃置于体侧，肘部微屈，向两侧抬至接近肩高后缓慢下放。', '力量训练', '肩部'),
    ('哑铃反向飞鸟', '屈髋俯身并保持躯干稳定，双臂向两侧展开，再缓慢收回。', '力量训练', '肩部'),

    ('杠铃弯举', '掌心向上握杠，上臂贴近躯干，屈肘举起杠铃后缓慢放下。', '力量训练', '肱二头肌'),
    ('哑铃弯举', '双手持铃，保持上臂稳定，掌心向上屈肘举起哑铃，再缓慢还原。', '力量训练', '肱二头肌'),
    ('锤式弯举', '双手掌心相对持铃，保持握姿不变，屈肘上举后控制下放。', '力量训练', '肱二头肌'),
    ('绳索下压', '面向高位绳索站立，上臂贴近身体，伸肘下压绳索，再缓慢屈肘还原。', '力量训练', '肱三头肌'),
    ('仰卧臂屈伸', '仰卧持铃，上臂保持稳定，屈肘将哑铃放至头部两侧，再伸肘推起。', '力量训练', '肱三头肌'),

    ('卷腹', '仰卧屈膝，收紧腹部使肩胛骨离地，再缓慢还原。', '力量训练', '核心'),
    ('仰卧举腿', '仰卧并保持腰背稳定，抬起双腿，再缓慢放至腰部不拱起的位置。', '力量训练', '核心'),
    ('俄罗斯转体', '坐姿屈膝，躯干略向后倾，向左右两侧转动上身，左右各转一次计一次。', '力量训练', '核心'),
    ('杠铃臀推', '上背靠凳，杠铃垫稳于髋部，双脚蹬地伸髋抬起臀部，再控制下放。', '力量训练', '臀部'),
    ('臀桥', '仰卧屈膝，双脚踩地，收紧臀部抬髋至躯干与大腿成直线，再缓慢还原。', '力量训练', '臀部'),

    ('跳绳', '手腕带动跳绳，前脚掌轻柔落地，每跳过绳一次计一次。', '有氧训练', '腿部'),
    ('原地高抬腿', '保持上身直立，交替抬膝并配合摆臂，左右膝各抬一次计一次。', '有氧训练', '腿部'),
    ('肩部绕环', '双臂向两侧伸展，在舒适范围内缓慢画圆，每绕一圈计一次。', '柔韧性训练', '肩部'),
    ('站姿前后摆腿', '扶稳支撑物，保持躯干直立，单腿在舒适范围内前后摆动，往返计一次。', '柔韧性训练', '腿部');

START TRANSACTION;

INSERT INTO exercise_categories (name)
SELECT DISTINCT s.category_name
FROM seed_workout_exercises s
LEFT JOIN exercise_categories c ON c.name = s.category_name
WHERE c.id IS NULL;

INSERT INTO muscle_groups (name)
SELECT DISTINCT s.muscle_name
FROM seed_workout_exercises s
LEFT JOIN muscle_groups m ON m.name = s.muscle_name
WHERE m.id IS NULL;

-- 已逻辑删除的动作仍占用名称，重新初始化不能将它恢复。
INSERT INTO exercises (name, description, category_id, muscle_group_id)
SELECT s.name, s.description, c.id, m.id
FROM seed_workout_exercises s
JOIN exercise_categories c ON c.name = s.category_name
JOIN muscle_groups m ON m.name = s.muscle_name
LEFT JOIN exercises e ON e.name = s.name
WHERE e.id IS NULL;

COMMIT;
DROP TEMPORARY TABLE seed_workout_exercises;
