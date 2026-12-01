-- Engine / Общие маршруты
-- MariaDB. Импортируйте файлы по имени в выбранную базу Aizberg.
SET NAMES utf8mb4;
SET @engine_saved_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@engine_saved_mode, ''), 'NO_BACKSLASH_ESCAPES');
START TRANSACTION;
SET @engine_id = (SELECT id FROM api_documentations WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine' AND deleted_at IS NULL FOR UPDATE);
SET @modules = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'modules');
-- Родитель обязателен. При нарушении порядка импорта сработает ограничение NOT NULL.
SET @engine_id = IF(@modules IS NULL, NULL, @engine_id);
INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @modules, 2, 100, 'module-core',
    '{"ru":"Общие маршруты"}',
    '[{"type":"text","content":{"ru":"Общие маршруты приложения: текущий пользователь стандартного API и получение каптчи для форм."}}]',
    NULL, NULL, NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
)
ON DUPLICATE KEY UPDATE
    parent_id = VALUES(parent_id),
    level = VALUES(level),
    position = VALUES(position),
    title = VALUES(title),
    description_blocks = VALUES(description_blocks),
    http_method = VALUES(http_method),
    endpoint_url = VALUES(endpoint_url),
    request_body_content_type = VALUES(request_body_content_type),
    request_body_schema = VALUES(request_body_schema),
    request_headers = VALUES(request_headers),
    request_parameters = VALUES(request_parameters),
    request_example = VALUES(request_example),
    responses = VALUES(responses),
    updated_at = VALUES(updated_at);

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-core');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'core-get-captcha-image',
    '{"ru":"Получить изображение каптчи"}',
    '[{"type":"text","content":{"ru":"Возвращает PNG и сохраняет ожидаемый код в cookie-сессии. Используйте cookie из ответа при отправке `/clients/registration` или `/clients/password-recovery/by-email/first-step`. Для обновления запрашивайте этот URL повторно; код одноразовый."}},{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"code","content":{"ru":"GET /captcha/image HTTP/1.1"},"language":"http"}]',
    'GET', '/captcha/image', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"}]',
    '[{"name":"_","required":false,"type":"string","description":{"ru":"Параметр для обхода кэша"},"location":"query","example":"1727514000000"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"PNG с одноразовым кодом каптчи."},"type":"string","content_type":"image/png","schema":{"type":"string","format":"binary"}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'core-get-captcha-image-tag',
    '{"ru":"Получить HTML-фрагмент каптчи"}',
    '[{"type":"text","content":{"ru":"HTML-фрагмент для встраивания изображения каптчи на страницу. Браузер загружает изображение с cookie той же сессии."}},{"type":"text","content":{"ru":"Предварительный вход не требуется."}}]',
    'GET', '/captcha/image_tag', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"HTML-представление."},"type":"string","content_type":"text/html","schema":{"type":"string"}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'core-get-api-user',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/user', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'core-get',
    '{"ru":"Стартовая страница"}',
    '[{"type":"text","content":{"ru":"Предварительный вход не требуется."}}]',
    'GET', '/', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Стартовая HTML-страница Laravel."},"type":"string","content_type":"text/html","schema":{"type":"string"}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
)
ON DUPLICATE KEY UPDATE
    parent_id = VALUES(parent_id),
    level = VALUES(level),
    position = VALUES(position),
    title = VALUES(title),
    description_blocks = VALUES(description_blocks),
    http_method = VALUES(http_method),
    endpoint_url = VALUES(endpoint_url),
    request_body_content_type = VALUES(request_body_content_type),
    request_body_schema = VALUES(request_body_schema),
    request_headers = VALUES(request_headers),
    request_parameters = VALUES(request_parameters),
    request_example = VALUES(request_example),
    responses = VALUES(responses),
    updated_at = VALUES(updated_at);

COMMIT;
SET SESSION sql_mode = @engine_saved_mode;
