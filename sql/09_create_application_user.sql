-- 09_create_application_user.sql - 应用连接账户（由数据库管理员执行）
-- 课程演示环境默认与 backend/application.yml 一致；实际部署前务必更换密码。
CREATE USER IF NOT EXISTS 'poetry_app'@'localhost' IDENTIFIED BY 'change_me';
ALTER USER 'poetry_app'@'localhost' IDENTIFIED BY 'change_me';

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE
ON poetry_db.* TO 'poetry_app'@'localhost';

FLUSH PRIVILEGES;
