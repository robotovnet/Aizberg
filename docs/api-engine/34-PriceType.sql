-- Engine / PriceType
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
    @engine_id, @modules, 2, 340, 'module-pricetype',
    '{"ru":"PriceType"}',
    '[{"type":"text","content":{"ru":"Хранит имена и коды видов цен. Цена товара в каталоге ссылается на тип цены по идентификатору."}},{"type":"card","content":{"ru":"Выберите тип цены перед заполнением prices у товара. Один и тот же ID используется при назначении типа клиента и сортировке товаров по цене."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"Для работы модуля подключите зависимости из module.json — Staff."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/PriceType)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-pricetype');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'pricetype-get-api-pricetype',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает профиль пользователя из таблицы users по токену auth:api. Сессии клиентов и сотрудников работают отдельно."}},{"type":"important","content":{"ru":"В стандартной миграции users нет поля api_token. Настройте хранение токенов до использования этого метода. Для обычного входа выберите /clients/login-by-email или /staff/login-by-email."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  -H \"Authorization: Bearer $API_TOKEN\" \\\n  \"$API_BASE/api/pricetype\""},"language":"bash"}]',
    'GET', '/api/pricetype', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен пользователя из users. Подставьте значение после Bearer."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}},"example":{"id":1,"name":"Анна","email":"user@example.test"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Проверьте токен в заголовке Authorization."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'pricetype-get-price-types-all',
    '{"ru":"Список типов цен"}',
    '[{"type":"text","content":{"ru":"Возвращает справочник типов цен. Для заполнения prices у товара используйте числовое поле id. Название типа отображайте рядом с ценой."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/price-types/all\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/PriceType/Http/Controllers/PriceTypeController.php#L47)"}}]',
    'GET', '/price-types/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Возвращает список типов цен. При отсутствии совпадений вернётся []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"code":{"type":"string"}}}},"example":[{"id":1,"name":"Розничная цена","code":"retail"}]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'pricetype-get-price-types-price-type-id',
    '{"ru":"Получить данные типа цены"}',
    '[{"type":"text","content":{"ru":"Возвращает данные типа цены по price_type_id. Используйте код для обмена данными и id для поля prices[].price_type_id в карточке товара."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для PriceType."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/price-types/1\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/PriceType/Http/Controllers/PriceTypeController.php#L55)"}}]',
    'GET', '/price-types/{price_type_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[{"name":"price_type_id","required":true,"type":"integer","description":{"ru":"Тип цены для by_price. По умолчанию 1. Если передан filters[price_type_id], используется он."},"location":"path","example":1}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"В ответе поля id, name, code."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"code":{"type":"string"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Сверьте ID и адрес. Записи может не быть, либо параметр пути не соответствует формату."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'pricetype-post-price-types-store',
    '{"ru":"Создать тип цены"}',
    '[{"type":"text","content":{"ru":"Создаёт тип цены. Используйте код для обмена данными и id для поля prices[].price_type_id в карточке товара."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для PriceType."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"names"},"c1":{"ru":"массив *"},"c2":{"ru":"Названия на разных языках. Добавьте перевод на основном языке магазина."}}},{"cells":{"c0":{"ru":"names[].lang"},"c1":{"ru":"строка *"},"c2":{"ru":"Двухбуквенный код языка из справочника, например ru."}}},{"cells":{"c0":{"ru":"names[].value"},"c1":{"ru":"строка *"},"c2":{"ru":"название типа цены. От 2 до 60 символов."}}},{"cells":{"c0":{"ru":"code"},"c1":{"ru":"строка *"},"c2":{"ru":"Код типа цены, например retail. Значение должно быть уникальным. До 20 символов."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\n  \"names\": [\n    {\n      \"lang\": \"ru\",\n      \"value\": \"Розничная цена\"\n    }\n  ],\n  \"code\": \"retail\"\n}'' \\\n  \"$API_BASE/price-types/store\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/PriceType/Http/Controllers/PriceTypeController.php#L33)"}}]',
    'POST', '/price-types/store', 'application/json',
    '{"type":"object","required":["names","code"],"properties":{"names":{"description":"Названия на разных языках. Добавьте перевод на основном языке магазина.","type":"array","items":{"type":"object","required":["lang","value"],"properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"Двухбуквенный код языка из справочника, например ru."},"value":{"type":"string","minLength":2,"maxLength":60,"description":"название типа цены. От 2 до 60 символов."}},"description":"Один элемент списка names."}},"code":{"type":"string","maxLength":20,"description":"Код типа цены, например retail. Значение должно быть уникальным. До 20 символов."}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[]',
    '{"names":[{"lang":"ru","value":"Розничная цена"}],"code":"retail"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Запись создана. Сохраните id для дальнейших запросов."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"message":{"type":"string"}}},"example":{"id":42,"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'pricetype-patch-price-types-update-price-type-id',
    '{"ru":"Изменить тип цены"}',
    '[{"type":"text","content":{"ru":"Обновляет тип цены. Используйте код для обмена данными и id для поля prices[].price_type_id в карточке товара."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для PriceType."}},{"type":"text","content":{"ru":"При изменении передайте все обязательные поля, в том числе те, которые остались прежними."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"names"},"c1":{"ru":"массив *"},"c2":{"ru":"Названия на разных языках. Добавьте перевод на основном языке магазина."}}},{"cells":{"c0":{"ru":"names[].lang"},"c1":{"ru":"строка *"},"c2":{"ru":"Двухбуквенный код языка из справочника, например ru."}}},{"cells":{"c0":{"ru":"names[].value"},"c1":{"ru":"строка *"},"c2":{"ru":"название типа цены. От 2 до 60 символов."}}},{"cells":{"c0":{"ru":"code"},"c1":{"ru":"строка *"},"c2":{"ru":"Код типа цены, например retail. Значение должно быть уникальным. До 20 символов."}}}]},{"type":"code","content":{"ru":"curl -sS -X PATCH \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\n  \"names\": [\n    {\n      \"lang\": \"ru\",\n      \"value\": \"Розничная цена\"\n    }\n  ],\n  \"code\": \"retail\"\n}'' \\\n  \"$API_BASE/price-types/update/1\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/PriceType/Http/Controllers/PriceTypeController.php#L60)"}}]',
    'PATCH', '/price-types/update/{price_type_id}', 'application/json',
    '{"type":"object","required":["names","code"],"properties":{"names":{"description":"Названия на разных языках. Добавьте перевод на основном языке магазина.","type":"array","items":{"type":"object","required":["lang","value"],"properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"Двухбуквенный код языка из справочника, например ru."},"value":{"type":"string","minLength":2,"maxLength":60,"description":"название типа цены. От 2 до 60 символов."}},"description":"Один элемент списка names."}},"code":{"type":"string","maxLength":20,"description":"Код типа цены, например retail. Значение должно быть уникальным. До 20 символов."}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[{"name":"price_type_id","required":true,"type":"integer","description":{"ru":"Тип цены для by_price. По умолчанию 1. Если передан filters[price_type_id], используется он."},"location":"path","example":1}]',
    '{"names":[{"lang":"ru","value":"Розничная цена"}],"code":"retail"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Изменения сохранены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Сверьте ID и адрес. Записи может не быть, либо параметр пути не соответствует формату."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'pricetype-delete-price-types-price-type-id',
    '{"ru":"Удалить тип цены"}',
    '[{"type":"text","content":{"ru":"Удаляет тип цены. Перед удалением проверьте price_type_id по карточке типа цены и убедитесь, что запись больше не используется."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для PriceType."}},{"type":"code","content":{"ru":"curl -sS -X DELETE \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  \"$API_BASE/price-types/1\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/PriceType/Http/Controllers/PriceTypeController.php#L69)"}}]',
    'DELETE', '/price-types/{price_type_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"}]',
    '[{"name":"price_type_id","required":true,"type":"integer","description":{"ru":"Тип цены для by_price. По умолчанию 1. Если передан filters[price_type_id], используется он."},"location":"path","example":1}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Запись удалена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Сверьте ID и адрес. Записи может не быть, либо параметр пути не соответствует формату."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Тип цены используется типом клиентов."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","properties":{"delete":{"type":"array","items":{"type":"string"}}}}}}}]',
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
