-- Engine / Документация
-- MariaDB. Импортируйте файлы по имени в выбранную базу Aizberg.
-- Перед повторным импортом сохраните резервную копию. Разделы с теми же slug будут обновлены.
-- Запускайте 00–99 по имени, без --force. Инструкции и проверки также приведены в 07-import.sql.
SET NAMES utf8mb4;
SET @engine_saved_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@engine_saved_mode, ''), 'NO_BACKSLASH_ESCAPES');
START TRANSACTION;
-- Для внешнего ключа уже должен существовать clients.id = 2.
-- Если id или slug занят другой документацией, INSERT завершится ошибкой уникальности.
INSERT INTO api_documentations
    (id, client_id, slug, name, short_description, tags, default_locale, is_published, created_at, updated_at)
SELECT 1, 2, 'engine', '{"ru":"Engine","en":"Engine"}', '{"ru":"Aizberg Engine API. Установка, вход, примеры запросов и ответов, параметры методов и разработка модулей.","en":"Aizberg Engine API reference with setup instructions, authentication, request examples and module development."}', '["Aizberg","Engine","API","Laravel","магазин","модули"]', 'ru', 1, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
WHERE NOT EXISTS (SELECT 1 FROM api_documentations WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine');

UPDATE api_documentations
SET name = '{"ru":"Engine","en":"Engine"}',
    short_description = '{"ru":"Aizberg Engine API. Установка, вход, примеры запросов и ответов, параметры методов и разработка модулей.","en":"Aizberg Engine API reference with setup instructions, authentication, request examples and module development."}',
    tags = '["Aizberg","Engine","API","Laravel","магазин","модули"]',
    default_locale = 'ru',
    is_published = 1, deleted_at = NULL, updated_at = CURRENT_TIMESTAMP
WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine';

COMMIT;
SET SESSION sql_mode = @engine_saved_mode;
