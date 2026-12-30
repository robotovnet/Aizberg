-- Engine / Email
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
    @engine_id, @modules, 2, 220, 'module-email',
    '{"ru":"Email"}',
    '[{"type":"text","content":{"ru":"Доставляет письма через настроенный почтовый сервис. Отправку вызывают другие модули, например восстановление пароля и обратная связь."}},{"type":"card","content":{"ru":"Для обращения покупателя используйте /forms/feedback. Страница /email не принимает адрес и текст письма для отправки."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/Email)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-email');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'email-get-api-email',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает профиль пользователя из таблицы users по токену auth:api. Сессии клиентов и сотрудников работают отдельно."}},{"type":"important","content":{"ru":"В стандартной миграции users нет поля api_token. Настройте хранение токенов до использования этого метода. Для обычного входа выберите /clients/login-by-email или /staff/login-by-email."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  -H \"Authorization: Bearer $API_TOKEN\" \\\n  \"$API_BASE/api/email\""},"language":"bash"},{"type":"text","content":{"ru":"**Успешный ответ · HTTP 200**"}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле"}},{"key":"c1","title":{"ru":"Тип"}},{"key":"c2","title":{"ru":"Что означает"}},{"key":"c3","title":{"ru":"Возможные значения"}}],"rows":[{"cells":{"c0":{"ru":"id"},"c1":{"ru":"целое"},"c2":{"ru":"ID пользователя."},"c3":{"ru":"Например, 1"}}},{"cells":{"c0":{"ru":"name"},"c1":{"ru":"строка"},"c2":{"ru":"Имя авторизованного пользователя."},"c3":{"ru":"Например, \"Анна\""}}},{"cells":{"c0":{"ru":"email"},"c1":{"ru":"строка"},"c2":{"ru":"Адрес электронной почты пользователя."},"c3":{"ru":"Например, \"user@example.test\""}}},{"cells":{"c0":{"ru":"email_verified_at"},"c1":{"ru":"строка / null"},"c2":{"ru":"Время подтверждения адреса. До подтверждения возвращается null."},"c3":{"ru":"Например, \"2026-12-05T11:30:00Z\" или null"}}},{"cells":{"c0":{"ru":"created_at"},"c1":{"ru":"строка"},"c2":{"ru":"Дата и время регистрации пользователя."},"c3":{"ru":"Например, \"2026-12-05T11:30:00Z\""}}},{"cells":{"c0":{"ru":"updated_at"},"c1":{"ru":"строка"},"c2":{"ru":"Дата и время последнего изменения записи."},"c3":{"ru":"Например, \"2026-12-05T11:30:00Z\""}}}]},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле ошибки"}},{"key":"c1","title":{"ru":"HTTP"}},{"key":"c2","title":{"ru":"Тип"}},{"key":"c3","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"message"},"c1":{"ru":"401, 429, 500"},"c2":{"ru":"строка"},"c3":{"ru":"Пояснение причины отказа. Для обработки используйте HTTP-код."}}}]}]',
    'GET', '/api/email', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен пользователя из users. Подставьте значение после Bearer."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Профиль пользователя без скрытых полей модели. В примере показана часть полей. Поля и возможные значения см. в блоке «Успешный ответ · HTTP 200» в описании метода."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer","description":"ID пользователя."},"name":{"type":"string","description":"Имя авторизованного пользователя."},"email":{"type":"string","description":"Адрес электронной почты пользователя."},"email_verified_at":{"nullable":true,"type":"string","description":"Время подтверждения адреса. До подтверждения возвращается null."},"created_at":{"type":"string","description":"Дата и время регистрации пользователя."},"updated_at":{"type":"string","description":"Дата и время последнего изменения записи."}},"description":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"example":{"id":1,"name":"Анна","email":"user@example.test"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Проверьте токен в заголовке Authorization."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Причина отказа в авторизации. Проверьте данные для входа или сессию."}},"description":"Проверьте токен в заголовке Authorization."},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Сообщение о превышении частоты запросов."}},"description":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Сообщение о сбое на стороне сервера."}},"description":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'email-get-email',
    '{"ru":"Открыть страницу модуля Email"}',
    '[{"type":"text","content":{"ru":"Служебное HTML-представление модуля. Для отправки писем код приложения обращается к MailerService."}},{"type":"text","content":{"ru":"Вход не требуется."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  \"$API_BASE/email\""},"language":"bash"},{"type":"text","content":{"ru":"**Успешный ответ · HTTP 200**"}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле"}},{"key":"c1","title":{"ru":"Тип"}},{"key":"c2","title":{"ru":"Что означает"}},{"key":"c3","title":{"ru":"Возможные значения"}}],"rows":[{"cells":{"c0":{"ru":"Тело ответа"},"c1":{"ru":"HTML"},"c2":{"ru":"Служебная HTML-страница модуля электронной почты."},"c3":{"ru":"MIME-тип text/html"}}}]},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Email/Http/Controllers/EmailController.php#L15)"}}]',
    'GET', '/email', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"HTML-представление."},"type":"string","content_type":"text/html","schema":{"type":"string","description":"Служебная HTML-страница модуля электронной почты."}}]',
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
