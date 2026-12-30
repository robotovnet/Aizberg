-- Engine / OrderOneClick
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
    @engine_id, @modules, 2, 330, 'module-orderoneclick',
    '{"ru":"OrderOneClick"}',
    '[{"type":"text","content":{"ru":"Ведёт заявки на заказ в один клик, список получателей уведомлений и разделы каталога, в которых доступна эта форма заказа."}},{"type":"card","content":{"ru":"Укажите разделы и получателей уведомлений. Для работы оператора запрашивайте only_completed=N, после звонка измените is_completed. Это отдельная очередь заявок."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/OrderOneClick)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-orderoneclick');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'orderoneclick-get-api-orderoneclick',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает профиль пользователя из таблицы users по токену auth:api. Сессии клиентов и сотрудников работают отдельно."}},{"type":"important","content":{"ru":"В стандартной миграции users нет поля api_token. Настройте хранение токенов до использования этого метода. Для обычного входа выберите /clients/login-by-email или /staff/login-by-email."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  -H \"Authorization: Bearer $API_TOKEN\" \\\n  \"$API_BASE/api/orderoneclick\""},"language":"bash"}]',
    'GET', '/api/orderoneclick', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен пользователя из users. Подставьте значение после Bearer."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}},"example":{"id":1,"name":"Анна","email":"user@example.test"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Проверьте токен в заголовке Authorization."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'orderoneclick-post-order-one-click-subscribers',
    '{"ru":"Заменить получателей уведомлений"}',
    '[{"type":"text","content":{"ru":"Заменяет список получателей уведомлений. Передайте все нужные адреса, включая тех, кто должен продолжить получать письма."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для OneClickOrder."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"subscribers"},"c1":{"ru":"массив *"},"c2":{"ru":"Адреса электронной почты получателей новых заявок. Нужен хотя бы один элемент."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\"subscribers\": [\"sales@example.test\"]}'' \\\n  \"$API_BASE/order-one-click/subscribers\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L64)"}}]',
    'POST', '/order-one-click/subscribers', 'application/json',
    '{"type":"object","required":["subscribers"],"properties":{"subscribers":{"type":"array","items":{"type":"string","format":"email","description":"Электронная почта получателя."},"description":"Адреса электронной почты получателей новых заявок. Нужен хотя бы один элемент.","minItems":1}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[]',
    '{"subscribers":["sales@example.test"]}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Список получателей обновлён."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'orderoneclick-post-order-one-click-completed',
    '{"ru":"Отметить состояние обработки заявки"}',
    '[{"type":"text","content":{"ru":"Меняет отметку обработки заявки. Передайте Y для завершения, N для возврата в работу. ID возьмите из заявок в один клик."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для OneClickOrder."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"is_completed"},"c1":{"ru":"строка"},"c2":{"ru":"Y отмечает заявку обработанной. Любое другое значение или пропуск поля возвращает её в работу."}}},{"cells":{"c0":{"ru":"order_id"},"c1":{"ru":"целое *"},"c2":{"ru":"ID заявки из /order-one-click/all."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\"order_id\": 1, \"is_completed\": \"Y\"}'' \\\n  \"$API_BASE/order-one-click/completed\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L74)"}}]',
    'POST', '/order-one-click/completed', 'application/json',
    '{"type":"object","properties":{"is_completed":{"type":"string","description":"Y отмечает заявку обработанной. Любое другое значение или пропуск поля возвращает её в работу.","default":"N"},"order_id":{"type":"integer","description":"ID заявки из /order-one-click/all."}},"required":["order_id"]}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[]',
    '{"order_id":1,"is_completed":"Y"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Отметка обработки заявки сохранена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'orderoneclick-post-order-one-click-catalog-sections',
    '{"ru":"Задать разделы с заказом в один клик"}',
    '[{"type":"text","content":{"ru":"Пустой массив catalog_sections отключает заказ в один клик для всех разделов."}},{"type":"text","content":{"ru":"Передайте массив catalog_sections с идентификаторами разделов. Значения должны существовать в каталоге."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для OneClickOrder."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"catalog_sections"},"c1":{"ru":"массив *"},"c2":{"ru":"ID разделов, где доступен заказ в один клик. Пустой массив отключает его везде."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\"catalog_sections\": [1]}'' \\\n  \"$API_BASE/order-one-click/catalog-sections\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L54)"}}]',
    'POST', '/order-one-click/catalog-sections', 'application/json',
    '{"type":"object","required":["catalog_sections"],"properties":{"catalog_sections":{"type":"array","items":{"type":"integer","minimum":1,"description":"ID раздела."},"description":"ID разделов, где доступен заказ в один клик. Пустой массив отключает его везде."}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[]',
    '{"catalog_sections":[1]}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Список доступных разделов обновлён."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'orderoneclick-get-order-one-click-subscribers',
    '{"ru":"Получить получателей уведомлений"}',
    '[{"type":"text","content":{"ru":"Возвращает текущих получателей писем о заявках. Для обновления соберите адреса из поля email."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для OneClickOrder."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/order-one-click/subscribers\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L38)"}}]',
    'GET', '/order-one-click/subscribers', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Возвращает текущих получателей писем о заявках. При отсутствии совпадений вернётся []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"email":{}}}},"example":[{"email":"sales@example.test"}]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'orderoneclick-get-order-one-click-catalog-sections',
    '{"ru":"Получить разделы с заказом в один клик"}',
    '[{"type":"text","content":{"ru":"Возвращает разделы с доступным заказом в один клик. Для замены списка используйте значения catalog_section_id."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для OneClickOrder."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/order-one-click/catalog-sections\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L46)"}}]',
    'GET', '/order-one-click/catalog-sections', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Возвращает разделы с доступным заказом в один клик. При отсутствии совпадений вернётся []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"catalog_section_id":{"type":"integer"}}}},"example":[{"catalog_section_id":1}]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'orderoneclick-get-order-one-click-all',
    '{"ru":"Получить заявки на заказ в один клик"}',
    '[{"type":"text","content":{"ru":"Показывает заявки за период. По умолчанию выбраны сегодняшние заявки. Для очереди необработанных задайте only_completed=N, для их числа добавьте onlyCount=1."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для OneClickOrder."}},{"type":"code","content":{"ru":"curl -sS -G \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  --data-urlencode ''only_completed=N'' \\\n  --data-urlencode ''page=1'' \\\n  \"$API_BASE/order-one-click/all\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/OrderOneClick/Http/Controllers/OrderOneClickController.php#L24)"}}]',
    'GET', '/order-one-click/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[{"name":"onlyCount","required":false,"type":"string","description":{"ru":"Передайте 1 для подсчёта совпадений. Для получения списка полностью уберите параметр."},"location":"query","example":"1"},{"name":"only_completed","required":false,"type":"string","description":{"ru":"N — в работе, Y — обработанные, ALL — все заявки. По умолчанию ALL."},"location":"query","example":"N"},{"name":"page","required":false,"type":"integer","description":{"ru":"Номер страницы от 1 до 1000. По умолчанию 1."},"location":"query","example":1},{"name":"date_from","required":false,"type":"string","description":{"ru":"Первый день выборки в формате ДД/ММ/ГГГГ. По умолчанию сегодня."},"location":"query","example":"01/12/2026"},{"name":"date_to","required":false,"type":"string","description":{"ru":"Последний день выборки в формате ДД/ММ/ГГГГ. По умолчанию сегодня."},"location":"query","example":"31/12/2026"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Показывает заявки за период. Пример показывает пустую выборку."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"is_completed":{"type":"string"},"product_id":{"type":"integer"},"client_phone":{"type":"string"},"client_email":{"type":"string"},"created_at":{},"product":{}}}},"example":[]},{"status_code":"200","name":{"ru":"Количество записей"},"description":{"ru":"При onlyCount=1 сервер возвращает число записей в total."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"total":{"type":"integer"}}},"example":{"total":0}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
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
