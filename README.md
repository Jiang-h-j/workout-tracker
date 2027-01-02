# Workout Tracker

Workout Tracker 是一个基于 Spring Boot 的健身训练追踪 API，旨在帮助用户制定训练计划、按日安排训练，并通过历史记录了解自己的训练进展。

## 开发进度

- [x] 搭建 Spring Boot 项目骨架，添加应用启动类和基础测试。
- [x] 完成 8 张表的设计，整理[实体关系、字段说明与设计取舍](docs/database-design.md)。
- [x] 编写适用于 MySQL 8.0.16+ 的[建表脚本](db/schema.sql)，在 MySQL 8.0.32 空库中验证建表和关键约束。
- [x] 编写[动作库初始化脚本](db/seed.sql)，包含 3 个训练类别、8 个目标肌群和 30 个常用动作。
- [x] 集成 MyBatis 与 MySQL，通过[训练类别查询集成测试](src/test/java/jianghj/practice/workouttracker/exercise/mapper/ExerciseCategoryMapperTest.java)验证 XML 映射和数据读取。
- [ ] 实现用户认证、训练计划、日历打卡和历史报告等业务接口。

## 功能规划

### 训练动作库

- [x] 提供带有名称、动作说明、训练类别和主要目标肌群的初始动作数据。
- [ ] 提供动作库查询接口，供用户制定训练计划时选择动作。

### 用户认证与权限控制

- [ ] 支持用户注册、登录和退出登录。
- [ ] 使用 JWT（JSON Web Token）验证用户身份。
- [ ] 仅允许已登录用户创建训练计划，且每位用户只能查看、修改或删除自己的计划。

### 训练计划与日程

- [ ] 创建包含至少一个动作的训练计划，可为动作设置组数、每组次数和训练重量。
- [ ] 查看、修改或删除训练计划，并为计划添加备注。
- [ ] 在日历上为每天选择一个计划，支持打卡和补打卡。默认按计划完成，只需填写有变化的训练数据。

### 训练报告

- [ ] 根据历史训练记录生成报告，帮助用户回顾已完成的训练并跟踪进度。

## 本地开发

### 初始化数据库

[application.yaml](src/main/resources/application.yaml) 默认连接 `jdbc:mysql://localhost:3306/workout_tracker`。首次使用时，在项目根目录启动 MySQL 命令行客户端，用有建库权限的账号执行：

```sql
CREATE DATABASE workout_tracker CHARACTER SET utf8mb4;
USE workout_tracker;
SOURCE db/schema.sql;
SOURCE db/seed.sql;
```

如果已创建空库，跳过 `CREATE DATABASE`；如果已建表，选中该库后只执行 `SOURCE db/seed.sql;`。初始化脚本按名称补齐缺失数据，不覆盖同名记录，也不恢复已逻辑删除的动作。若手动改名，重跑时原名称会被视为缺失。

### 配置数据库连接

在运行应用或测试的环境中设置 `DB_USERNAME`（MySQL 用户名）和 `DB_PASSWORD`（对应密码）。使用 IntelliJ IDEA 时，分别在 Spring Boot 和 JUnit 运行配置中设置这两个变量。不要将真实密码提交到仓库。

`ExerciseCategoryMapperTest` 会查询实际连接的数据库，要求 `exercise_categories` 表中至少有一条记录。

### 启动与测试

项目使用 Java 17 和 Spring Boot 4.2.1。安装 JDK 17 后，在项目根目录执行以下命令。项目自带 Maven Wrapper，无需单独安装 Maven，首次运行时需联网下载 Maven 和项目依赖。

| 操作 | Windows（PowerShell） | macOS / Linux |
| --- | --- | --- |
| 启动应用 | `.\mvnw.cmd spring-boot:run` | `./mvnw spring-boot:run` |
| 运行测试 | `.\mvnw.cmd test` | `./mvnw test` |

应用默认监听 `8080` 端口，可在 [application.yaml](src/main/resources/application.yaml) 中修改 `server.port`。
