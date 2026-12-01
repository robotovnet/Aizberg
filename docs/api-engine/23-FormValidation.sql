-- Engine / FormValidation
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
    @engine_id, @modules, 2, 230, 'module-formvalidation',
    '{"ru":"FormValidation"}',
    '[{"type":"text","content":{"ru":"Возвращает правила Laravel, сообщения, названия полей и доступные маски для построения форм."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/FormValidation)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-formvalidation');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'formvalidation-get-api-formvalidation',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/formvalidation', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'formvalidation-get-form-validation-staff-staffprofile',
    '{"ru":"Получить правила редактирования карточки сотрудника"}',
    '[{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/FormValidation/Http/Controllers/FormValidationController.php#L88)"}}]',
    'GET', '/form-validation/staff/staffProfile', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","additionalProperties":{"type":"object","properties":{"rules":{},"attributes":{},"messages":{},"language":{"type":"string"},"masks":{}}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'formvalidation-get-form-validation-staff-profile',
    '{"ru":"Получить правила редактирования собственного профиля"}',
    '[{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/FormValidation/Http/Controllers/FormValidationController.php#L54)"}}]',
    'GET', '/form-validation/staff/profile', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","additionalProperties":{"type":"object","properties":{"rules":{},"attributes":{},"messages":{},"language":{"type":"string"},"masks":{}}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'formvalidation-get-form-validation-transportcompany-createorupdate',
    '{"ru":"Получить правила формы перевозчика"}',
    '[{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/FormValidation/Http/Controllers/FormValidationController.php#L120)"}}]',
    'GET', '/form-validation/transportCompany/createOrUpdate', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","additionalProperties":{"type":"object","properties":{"rules":{},"attributes":{},"messages":{},"language":{"type":"string"},"masks":{}}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'formvalidation-get-form-validation-entity-request',
    '{"ru":"Получить правила по имени модуля и формы"}',
    '[{"type":"text","content":{"ru":"В пути укажите модуль и имя FormRequest без суффикса Request. Сервер возвращает rules, messages, attributes и language, а при наличии телефонной маски — masks."}},{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"code","content":{"ru":"GET /form-validation/city/CreateOrUpdateCity HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/FormValidation/Http/Controllers/FormValidationController.php#L31)"}}]',
    'GET', '/form-validation/{entity}/{request}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"}]',
    '[{"name":"entity","required":true,"type":"string","description":{"ru":"Имя модуля для поиска формы."},"location":"path"},{"name":"request","required":true,"type":"string","description":{"ru":"Имя класса формы без суффикса Request, например CreateOrUpdateCity."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"rules":{},"attributes":{},"messages":{},"language":{"type":"string"},"masks":{}}}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Класс запроса не найден."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"The given data was invalid."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
