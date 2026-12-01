-- Engine / Country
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
    @engine_id, @modules, 2, 190, 'module-country',
    '{"ru":"Country"}',
    '[{"type":"text","content":{"ru":"Хранит коды и переводы названий стран. Используется при регистрации и выборе города."}},{"type":"text","content":{"ru":"Зависимости, объявленные в module.json: Settings, Client."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/Country)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-country');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'country-get-countries-all',
    '{"ru":"Получить страны"}',
    '[{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"code","content":{"ru":"GET /countries/all HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Country/Http/Controllers/CountryController.php#L34)"}}]',
    'GET', '/countries/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"}]',
    '[{"name":"withcities","required":false,"type":"string","description":{"ru":"Значение `Y` включает города"},"location":"query","example":"N"},{"name":"search","required":false,"type":"string","description":{"ru":"Поиск по справочнику"},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей справочника в активной локали."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"code":{"type":"string"},"language":{"type":"string"},"is_default":{"type":"string"}}}},"example":[]},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'country-post-countries-store',
    '{"ru":"Страна · Создание"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Country."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Country/Http/Controllers/CountryController.php#L45)"}}]',
    'POST', '/countries/store', 'application/json',
    '{"type":"object","required":["names","language","is_default","code"],"properties":{"names":{"description":"Название страны. required","type":"array","items":{"type":"object","required":["lang","value"],"properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":2,"maxLength":60,"description":"Название страны. required|string|between:2,60"}}}},"language":{"type":"string","minLength":2,"maxLength":2,"description":"Язык страны. required|string|size:2|exists:languages,code"},"is_default":{"type":"string","enum":["Y","N"],"description":"Страна по умолчанию. required|in:Y,N"},"code":{"type":"string","minLength":2,"maxLength":2,"description":"Код страны. required|string|size:2|unique:countries,code,store,id,deleted_at,NULL"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"names":[{"lang":"ru","value":"Пример"}],"language":"ru","is_default":"Y","code":"ru"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"message":{"type":"string"}}},"example":{"id":42,"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'country-patch-countries-country-id',
    '{"ru":"Страна · Изменение"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Country."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Country/Http/Controllers/CountryController.php#L67)"}}]',
    'PATCH', '/countries/{country_id}', 'application/json',
    '{"type":"object","required":["names","language","is_default","code"],"properties":{"names":{"description":"Название страны. required","type":"array","items":{"type":"object","required":["lang","value"],"properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":2,"maxLength":60,"description":"Название страны. required|string|between:2,60"}}}},"language":{"type":"string","minLength":2,"maxLength":2,"description":"Язык страны. required|string|size:2|exists:languages,code"},"is_default":{"type":"string","enum":["Y","N"],"description":"Страна по умолчанию. required|in:Y,N"},"code":{"type":"string","minLength":2,"maxLength":2,"description":"Код страны. required|string|size:2|unique:countries,code,{id},id,deleted_at,NULL"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"country_id","required":true,"type":"integer","description":{"ru":"Идентификатор страны. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"names":[{"lang":"ru","value":"Пример"}],"language":"ru","is_default":"Y","code":"ru"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'country-delete-countries-country-id',
    '{"ru":"Страна · Удаление"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Country."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Country/Http/Controllers/CountryController.php#L78)"}}]',
    'DELETE', '/countries/{country_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"country_id","required":true,"type":"integer","description":{"ru":"Идентификатор страны. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'country-get-countries-country-id',
    '{"ru":"Страна · Карточка"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Country."}},{"type":"code","content":{"ru":"GET /countries/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Country/Http/Controllers/CountryController.php#L59)"}}]',
    'GET', '/countries/{country_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"country_id","required":true,"type":"integer","description":{"ru":"Идентификатор страны. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"code":{"type":"string"},"language":{"type":"string"},"is_default":{"type":"string"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
