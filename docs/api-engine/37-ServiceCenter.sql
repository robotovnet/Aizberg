-- Engine / ServiceCenter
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
    @engine_id, @modules, 2, 370, 'module-servicecenter',
    '{"ru":"ServiceCenter"}',
    '[{"type":"text","content":{"ru":"Хранит сервисные центры с привязкой к городам и выдаёт их контактные данные."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/ServiceCenter)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-servicecenter');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'servicecenter-get-api-servicecenter',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/servicecenter', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'servicecenter-post-service-centers-store',
    '{"ru":"Сервисный центр · Создание"}',
    '[{"type":"text","content":{"ru":"work_time и break_work_time — строки с JSON-объектами. Ключи дней: Mn, Tu, Wd, Th, Fr, Sa, Sn. Значение дня имеет формат ЧЧ:ММ-ЧЧ:ММ."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ServiceCenter."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L59)"}}]',
    'POST', '/service-centers/store', 'application/json',
    '{"type":"object","required":["name","country_id","city_id","address","phone","lat","lng","work_time","break_work_time"],"properties":{"name":{"type":"string","minLength":1,"maxLength":100,"description":"Название сервисного центра. required|string|min:1|max:100"},"country_id":{"type":"number","minimum":1,"description":"Страна. required|numeric|min:1|exists:countries,id"},"city_id":{"type":"number","minimum":1,"description":"Город. required|numeric|min:1|exists:cities,id"},"address":{"type":"string","minLength":1,"description":"Адрес. required|string|min:1"},"address_comment":{"type":"string","nullable":true,"description":"Комментарий к адресу. nullable|string"},"postal_code":{"type":"string","nullable":true,"description":"Почтовый индекс. nullable|digits_between:6,20"},"site":{"type":"string","format":"uri","nullable":true,"description":"Веб-сайт. nullable|url"},"phone":{"type":"string","description":"Телефон. required|digits_between:11,20"},"lat":{"type":"number","maximum":90,"description":"Широта. required|numeric|min:-90|max:90"},"lng":{"type":"number","maximum":180,"description":"Долгота. required|numeric|min:-180|max:180"},"metro_station":{"type":"string","nullable":true,"minLength":1,"maxLength":100,"description":"Ближайшее метро. nullable|string|min:1|max:100"},"work_time":{"type":"string","description":"График работы. required|json"},"break_work_time":{"type":"string","description":"Перерыв в работе. required|json"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"name":"Пример","country_id":1,"city_id":1,"address":"Пример","phone":"79991234567","lat":1,"lng":1,"work_time":"{\"Mn\":\"09:00-18:00\"}","break_work_time":"{\"Mn\":\"13:00-14:00\"}"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"message":{"type":"string"}}},"example":{"id":42,"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Некорректно заполнен график работы"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","properties":{"break_work_time":{"type":"array","items":{"type":"string"}}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'servicecenter-patch-service-centers-service-center-id',
    '{"ru":"Сервисный центр · Изменение"}',
    '[{"type":"text","content":{"ru":"work_time и break_work_time — строки с JSON-объектами. Ключи дней: Mn, Tu, Wd, Th, Fr, Sa, Sn. Значение дня имеет формат ЧЧ:ММ-ЧЧ:ММ."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ServiceCenter."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L80)"}}]',
    'PATCH', '/service-centers/{service_center_id}', 'application/json',
    '{"type":"object","required":["name","country_id","city_id","address","phone","lat","lng","work_time","break_work_time"],"properties":{"name":{"type":"string","minLength":1,"maxLength":100,"description":"Название сервисного центра. required|string|min:1|max:100"},"country_id":{"type":"number","minimum":1,"description":"Страна. required|numeric|min:1|exists:countries,id"},"city_id":{"type":"number","minimum":1,"description":"Город. required|numeric|min:1|exists:cities,id"},"address":{"type":"string","minLength":1,"description":"Адрес. required|string|min:1"},"address_comment":{"type":"string","nullable":true,"description":"Комментарий к адресу. nullable|string"},"postal_code":{"type":"string","nullable":true,"description":"Почтовый индекс. nullable|digits_between:6,20"},"site":{"type":"string","format":"uri","nullable":true,"description":"Веб-сайт. nullable|url"},"phone":{"type":"string","description":"Телефон. required|digits_between:11,20"},"lat":{"type":"number","maximum":90,"description":"Широта. required|numeric|min:-90|max:90"},"lng":{"type":"number","maximum":180,"description":"Долгота. required|numeric|min:-180|max:180"},"metro_station":{"type":"string","nullable":true,"minLength":1,"maxLength":100,"description":"Ближайшее метро. nullable|string|min:1|max:100"},"work_time":{"type":"string","description":"График работы. required|json"},"break_work_time":{"type":"string","description":"Перерыв в работе. required|json"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"service_center_id","required":true,"type":"integer","description":{"ru":"Идентификатор сервисного центра. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"name":"Пример","country_id":1,"city_id":1,"address":"Пример","phone":"79991234567","lat":1,"lng":1,"work_time":"{\"Mn\":\"09:00-18:00\"}","break_work_time":"{\"Mn\":\"13:00-14:00\"}"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Некорректно заполнен график работы"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","properties":{"break_work_time":{"type":"array","items":{"type":"string"}}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'servicecenter-delete-service-centers-service-center-id',
    '{"ru":"Сервисный центр · Удаление"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ServiceCenter."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L92)"}}]',
    'DELETE', '/service-centers/{service_center_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"service_center_id","required":true,"type":"integer","description":{"ru":"Идентификатор сервисного центра. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'servicecenter-get-service-centers-service-center-id',
    '{"ru":"Сервисный центр · Карточка"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для ServiceCenter."}},{"type":"code","content":{"ru":"GET /service-centers/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L72)"}}]',
    'GET', '/service-centers/{service_center_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"service_center_id","required":true,"type":"integer","description":{"ru":"Идентификатор сервисного центра. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"name":{"type":"string"},"id":{"type":"integer"},"address":{"type":"string"},"address_comment":{"type":"string","nullable":true},"country_id":{"type":"integer"},"city_id":{"type":"integer"},"postal_code":{"type":"string","nullable":true},"phone":{},"site":{"type":"string","nullable":true},"lat":{"type":"string"},"lng":{"type":"string"},"metro_station":{"type":"string","nullable":true},"work_time":{},"break_work_time":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'servicecenter-get-service-centers-all',
    '{"ru":"Сервисный центр · Список"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для ServiceCenter."}},{"type":"code","content":{"ru":"GET /service-centers/all?page=1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L46)"}}]',
    'GET', '/service-centers/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"page","required":false,"type":"integer","description":{"ru":"Номер страницы, начиная с 1. По умолчанию 1."},"location":"query"},{"name":"city_id","required":false,"type":"integer","description":{"ru":"Идентификатор города. По умолчанию 0."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"name":{"type":"string"},"id":{"type":"integer"},"address":{"type":"string"},"address_comment":{"type":"string","nullable":true},"country_id":{"type":"integer"},"city_id":{"type":"integer"},"postal_code":{"type":"string","nullable":true},"phone":{},"site":{"type":"string","nullable":true},"lat":{"type":"string"},"lng":{"type":"string"},"metro_station":{"type":"string","nullable":true},"work_time":{},"break_work_time":{},"city":{},"country":{}}}},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'servicecenter-get-service-centers-total',
    '{"ru":"Сервисный центр · Количество записей"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника."}},{"type":"code","content":{"ru":"GET /service-centers/total HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L102)"}}]',
    'GET', '/service-centers/total', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"city_id","required":false,"type":"integer","description":{"ru":"Идентификатор города. По умолчанию 0."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"total_amount":{"type":"integer"},"total_per_page":{"type":"integer"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 80, 'servicecenter-get-service-centers-cities',
    '{"ru":"Сервисный центр · Получить города присутствия"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ServiceCenter/Http/Controllers/ServiceCenterController.php#L115)"}}]',
    'GET', '/service-centers/cities', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"country_code":{},"timezone":{},"is_default":{}}}},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
