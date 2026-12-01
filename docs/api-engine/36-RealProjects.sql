-- Engine / RealProjects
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
    @engine_id, @modules, 2, 360, 'module-realprojects',
    '{"ru":"RealProjects"}',
    '[{"type":"text","content":{"ru":"Публикует примеры действующих проектов с названием, ссылкой и баннером. Сотрудник управляет записями справочника."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/RealProjects)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-realprojects');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'realprojects-get-api-real-projects',
    '{"ru":"Проекты на Aizberg"}',
    '[{"type":"text","content":{"ru":"Данные для блока «В реальных проектах»."}},{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/PublicRealProjectController.php#L28)"}}]',
    'GET', '/api/real-projects', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Список проектов"},"type":"object","content_type":"application/json","schema":{"type":"object","required":["items"],"properties":{"items":{"type":"array","items":{"type":"object","required":["name","banner_url","url"],"properties":{"name":{"type":"string","example":"Example Shop"},"banner_url":{"type":"string","description":"Абсолютный URL баннера (хост из API_HOST)","example":"https://api.aizberg.ru/storage/real-projects/example-shop.svg"},"url":{"type":"string","format":"uri","example":"https://example-shop.com"}}}}}},"example":{"items":[{"name":"Example Shop","banner_url":"https://api.aizberg.ru/storage/real-projects/example-shop.svg","url":"https://example-shop.com"},{"name":"Example Blog","banner_url":"https://api.aizberg.ru/storage/real-projects/example-blog.svg","url":"https://example-blog.com"}]}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'realprojects-get-real-projects',
    '{"ru":"Список проектов (админка)"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для RealProject."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L31)"}}]',
    'GET', '/real-projects', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Список проектов"},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","required":["id","name","url","sort","banner_url"],"properties":{"id":{"type":"integer","example":1},"name":{"type":"string","example":"Example Shop"},"url":{"type":"string","format":"uri","example":"https://example-shop.com"},"sort":{"type":"integer","example":500},"banner_url":{"type":"string","example":"https://api.aizberg.ru/storage/real-projects/example-shop.svg"}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.view"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'realprojects-get-real-projects-id',
    '{"ru":"Проект по ID"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для RealProject."}},{"type":"code","content":{"ru":"GET /real-projects/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L41)"}}]',
    'GET', '/real-projects/{id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"id","required":true,"type":"integer","description":{"ru":"Идентификатор записи, с которой выполняется операция. Шаблон маршрута: [0-9]+."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Проект"},"type":"object","content_type":"application/json","schema":{"type":"object","required":["id","name","url","sort","banner_url"],"properties":{"id":{"type":"integer","example":1},"name":{"type":"string","example":"Example Shop"},"url":{"type":"string","format":"uri","example":"https://example-shop.com"},"sort":{"type":"integer","example":500},"banner_url":{"type":"string","example":"https://api.aizberg.ru/storage/real-projects/example-shop.svg"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.view"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Проект не найден"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'realprojects-post-real-projects',
    '{"ru":"Добавить проект"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для RealProject."}},{"type":"text","content":{"ru":"В примере тела значения файлов обозначают вложения. Отправляйте содержимое файла в соответствующей части формы."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L46)"}}]',
    'POST', '/real-projects', 'multipart/form-data',
    '{"allOf":[{"allOf":[{"type":"object","required":["name","url"],"properties":{"name":{"type":"string","maxLength":255},"url":{"type":"string","format":"uri","maxLength":2048,"description":"Ссылка на сайт","только http:// или https://":null},"sort":{"type":"integer","minimum":0,"maximum":1000000,"nullable":true,"default":500,"description":"Порядок вывода, по возрастанию; пустое значение — 500"}}},{"type":"object","properties":{"banner":{"type":"string","format":"binary","description":"Баннер SVG, PNG, JPG или WEBP, до 4096 КБ"}}}]},{"type":"object","required":["banner"]}]}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"name":"Пример","url":"https://example.test/","banner":"<файл>"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Проект добавлен"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","example":"success"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.management"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Ошибка валидации"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'realprojects-post-real-projects-id',
    '{"ru":"Изменить проект (с заменой баннера)"}',
    '[{"type":"text","content":{"ru":"Если поле `banner` не передано, текущий баннер сохраняется. Старый файл баннера удаляется после замены."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для RealProject."}},{"type":"text","content":{"ru":"В примере тела значения файлов обозначают вложения. Отправляйте содержимое файла в соответствующей части формы."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L65)"}}]',
    'POST', '/real-projects/{id}', 'multipart/form-data',
    '{"allOf":[{"type":"object","required":["name","url"],"properties":{"name":{"type":"string","maxLength":255},"url":{"type":"string","format":"uri","maxLength":2048,"description":"Ссылка на сайт","только http:// или https://":null},"sort":{"type":"integer","minimum":0,"maximum":1000000,"nullable":true,"default":500,"description":"Порядок вывода, по возрастанию; пустое значение — 500"}}},{"type":"object","properties":{"banner":{"type":"string","format":"binary","description":"Баннер SVG, PNG, JPG или WEBP, до 4096 КБ"}}}]}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"id","required":true,"type":"integer","description":{"ru":"Идентификатор записи, с которой выполняется операция. Шаблон маршрута: [0-9]+."},"location":"path"}]',
    '{"name":"Пример","url":"https://example.test/","banner":"<файл>"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Проект изменён"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","example":"success"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.management"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Проект не найден"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Ошибка валидации"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'realprojects-put-real-projects-id',
    '{"ru":"Изменить проект без замены баннера"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для RealProject."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L65)"}}]',
    'PUT', '/real-projects/{id}', 'application/json',
    '{"type":"object","required":["name","url"],"properties":{"name":{"type":"string","maxLength":255,"description":"Название проекта. required|string|max:255"},"url":{"type":"string","format":"uri","maxLength":2048,"description":"Ссылка на сайт","только http:// или https://":null},"sort":{"type":"integer","minimum":0,"maximum":1000000,"nullable":true,"default":500,"description":"Порядок вывода, по возрастанию; пустое значение — 500"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"id","required":true,"type":"integer","description":{"ru":"Идентификатор записи, с которой выполняется операция. Шаблон маршрута: [0-9]+."},"location":"path"}]',
    '{"name":"Пример","url":"https://example.test/"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Проект изменён"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","example":"success"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.management"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Проект не найден"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Ошибка валидации"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'realprojects-delete-real-projects-id',
    '{"ru":"Удалить проект"}',
    '[{"type":"text","content":{"ru":"Удаляет проект и файл его баннера."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для RealProject."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/RealProjects/Http/Controllers/RealProjectController.php#L90)"}}]',
    'DELETE', '/real-projects/{id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"id","required":true,"type":"integer","description":{"ru":"Идентификатор записи, с которой выполняется операция. Шаблон маршрута: [0-9]+."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Проект удалён"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","example":"success"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Нет права realprojects.management"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Проект не найден"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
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
