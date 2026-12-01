-- Engine / Material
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
    @engine_id, @modules, 2, 300, 'module-material',
    '{"ru":"Material"}',
    '[{"type":"text","content":{"ru":"Хранит тексты для шаблонов и самостоятельные страницы. Публичный метод выбирает активную страницу по магазину и slug."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/Material)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-material');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'material-get-api-material',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/material', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'material-get-api-pages-slug',
    '{"ru":"Получить страницу магазина по slug"}',
    '[{"type":"text","content":{"ru":"Для выбора магазина передайте положительный shop_id в строке запроса."}},{"type":"text","content":{"ru":"Выбирает активный материал типа page. Если страницы нет у запрошенного магазина, повторяет поиск в магазине 1. Название и содержимое локализуются."}},{"type":"text","content":{"ru":"Предварительный вход не требуется."}},{"type":"code","content":{"ru":"GET /api/pages/example HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/PublicPageController.php#L32)"}}]',
    'GET', '/api/pages/{slug}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"}]',
    '[{"name":"slug","required":true,"type":"string","description":{"ru":"Строковый идентификатор ресурса. Шаблон маршрута: [A-Za-z0-9_\\-]+."},"location":"path"},{"name":"shop_id","required":false,"type":"integer","description":{"ru":"Идентификатор магазина. По умолчанию 1. По умолчанию 1."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"shop_id":{"type":"integer"},"name":{"type":"string"},"url_slug":{"type":"string","nullable":true},"code":{"type":"string"},"section_name":{"type":"string"},"type":{"type":"string"},"is_active":{"type":"string"},"meta_keywords":{"type":"string","nullable":true},"meta_description":{"type":"string","nullable":true},"content":{"type":"string","nullable":true}}}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Параметр shop_id не прошёл проверку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Page not found"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Page not found"}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'material-post-materials-store',
    '{"ru":"Материал · Создание"}',
    '[{"type":"text","content":{"ru":"Поля name и content принимают также строку: сервер преобразует её в перевод на активном языке."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Material."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L51)"}}]',
    'POST', '/materials/store', 'application/json',
    '{"type":"object","required":["shop_id","name","url_slug","code","section_name","type","is_active"],"properties":{"shop_id":{"description":"Магазин. required|min:1|exists:shops,id"},"name":{"oneOf":[{"type":"string"},{"type":"array","items":{"type":"object","properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required_with:name|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":1,"maxLength":255,"description":"Название. required_with:name|string|between:1,255"}}},"minItems":1,"description":"Название. required|array|min:1"}]},"url_slug":{"type":"string","minLength":1,"maxLength":160,"description":"Slug. required|string|between:1,160"},"code":{"type":"string","minLength":1,"maxLength":60,"description":"Code. required|string|between:1,60|unique:materials,code,store,id,deleted_at,NULL"},"section_name":{"type":"string","minLength":1,"maxLength":60,"description":"Раздел. required|string|between:1,60"},"type":{"type":"string","enum":["page","block"],"description":"Тип материала. required|in:page,block"},"is_active":{"type":"string","enum":["Y","N"],"description":"Активировать. required|in:Y,N"},"meta_keywords":{"type":"string","nullable":true,"minLength":1,"description":"Keywords. nullable|string|min:1"},"meta_description":{"type":"string","nullable":true,"minLength":1,"description":"Description. nullable|string|min:1"},"content":{"oneOf":[{"type":"string"},{"type":"array","items":{"type":"object","properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required_with:content|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":1,"description":"Контент. required_with:content|string|min:1"}}},"nullable":true,"minItems":1,"description":"Контент. nullable|array|min:1"}]}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"shop_id":1,"name":[{"lang":"ru","value":"Пример"}],"url_slug":"delivery","code":"delivery","section_name":"Пример","type":"page","is_active":"Y","content":[{"lang":"ru","value":"Условия доставки"}]}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"message":{"type":"string"}}},"example":{"id":42,"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'material-get-materials-all',
    '{"ru":"Материал · Список"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Material."}},{"type":"code","content":{"ru":"GET /materials/all HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L33)"}}]',
    'GET', '/materials/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"search","required":false,"type":"string","description":{"ru":"Строка для поиска."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"shop_id":{"type":"integer"},"name":{"type":"string"},"url_slug":{"type":"string","nullable":true},"code":{"type":"string"},"section_name":{"type":"string"},"type":{"type":"string"},"is_active":{"type":"string"},"meta_keywords":{"type":"string","nullable":true},"meta_description":{"type":"string","nullable":true},"content":{"type":"string","nullable":true}}}},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'material-get-materials-sections',
    '{"ru":"Получить разделы материалов"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Material."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L43)"}}]',
    'GET', '/materials/sections', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"section_name":{"type":"string"}}}},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'material-patch-materials-material-id',
    '{"ru":"Материал · Изменение"}',
    '[{"type":"text","content":{"ru":"Поля name и content принимают также строку: сервер преобразует её в перевод на активном языке."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Material."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L72)"}}]',
    'PATCH', '/materials/{material_id}', 'application/json',
    '{"type":"object","required":["shop_id","name","url_slug","code","section_name","type","is_active"],"properties":{"shop_id":{"description":"Магазин. required|min:1|exists:shops,id"},"name":{"oneOf":[{"type":"string"},{"type":"array","items":{"type":"object","properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required_with:name|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":1,"maxLength":255,"description":"Название. required_with:name|string|between:1,255"}}},"minItems":1,"description":"Название. required|array|min:1"}]},"url_slug":{"type":"string","minLength":1,"maxLength":160,"description":"Slug. required|string|between:1,160"},"code":{"type":"string","minLength":1,"maxLength":60,"description":"Code. required|string|between:1,60|unique:materials,code,{id},id,deleted_at,NULL"},"section_name":{"type":"string","minLength":1,"maxLength":60,"description":"Раздел. required|string|between:1,60"},"type":{"type":"string","enum":["page","block"],"description":"Тип материала. required|in:page,block"},"is_active":{"type":"string","enum":["Y","N"],"description":"Активировать. required|in:Y,N"},"meta_keywords":{"type":"string","nullable":true,"minLength":1,"description":"Keywords. nullable|string|min:1"},"meta_description":{"type":"string","nullable":true,"minLength":1,"description":"Description. nullable|string|min:1"},"content":{"oneOf":[{"type":"string"},{"type":"array","items":{"type":"object","properties":{"lang":{"type":"string","minLength":2,"maxLength":2,"description":"required_with:content|string|size:2|exists:languages,code"},"value":{"type":"string","minLength":1,"description":"Контент. required_with:content|string|min:1"}}},"nullable":true,"minItems":1,"description":"Контент. nullable|array|min:1"}]}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"material_id","required":true,"type":"integer","description":{"ru":"Идентификатор материала. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"shop_id":1,"name":[{"lang":"ru","value":"Пример"}],"url_slug":"delivery","code":"delivery","section_name":"Пример","type":"page","is_active":"Y","content":[{"lang":"ru","value":"Условия доставки"}]}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'material-delete-materials-material-id',
    '{"ru":"Материал · Удаление"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Material."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L84)"}}]',
    'DELETE', '/materials/{material_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"material_id","required":true,"type":"integer","description":{"ru":"Идентификатор материала. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 80, 'material-get-materials-material-id',
    '{"ru":"Материал · Карточка"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Material."}},{"type":"code","content":{"ru":"GET /materials/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Material/Http/Controllers/MaterialController.php#L64)"}}]',
    'GET', '/materials/{material_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"material_id","required":true,"type":"integer","description":{"ru":"Идентификатор материала. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"shop_id":{"type":"integer"},"name":{"type":"string"},"url_slug":{"type":"string","nullable":true},"code":{"type":"string"},"section_name":{"type":"string"},"type":{"type":"string"},"is_active":{"type":"string"},"meta_keywords":{"type":"string","nullable":true},"meta_description":{"type":"string","nullable":true},"content":{"type":"string","nullable":true}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
