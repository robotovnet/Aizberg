-- Engine / Order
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
    @engine_id, @modules, 2, 320, 'module-order',
    '{"ru":"Order"}',
    '[{"type":"text","content":{"ru":"Создаёт заказы с позициями, доставкой и оплатой. Сотрудники ищут заказы, меняют статус, способ оплаты и трек-номер, выгружают отчёт о продажах."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/Order)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-order');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'order-get-api-order',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/order', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'order-get-orders-all',
    '{"ru":"Заказ · Список"}',
    '[{"type":"text","content":{"ru":"Флаг filters[unviewed] отбирает непросмотренные заказы."}},{"type":"text","content":{"ru":"filters поддерживает order_status, payment_method_id, transport_company_id, shop_id, payment_status, delivery_point_type, city_id, staff_id, dateFrom, dateTo. Даты фильтра передавайте в формате ДД/ММ/ГГГГ. Для количества передайте onlyCount."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Order."}},{"type":"code","content":{"ru":"GET /orders/all?page=1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L34)"}}]',
    'GET', '/orders/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"search","required":false,"type":"string","description":{"ru":"Строка для поиска. По умолчанию \"\"."},"location":"query"},{"name":"page","required":false,"type":"integer","description":{"ru":"Номер страницы, начиная с 1. По умолчанию 1."},"location":"query"},{"name":"filters","required":false,"type":"array","description":{"ru":"Набор вложенных фильтров."},"location":"query"},{"name":"onlyCount","required":false,"type":"string","description":{"ru":"Для получения сводки передайте непустое значение."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"client_id":{"type":"integer"},"staff_id":{"type":"integer"},"order_status":{"type":"string"},"shop_id":{"type":"integer"},"city_id":{"type":"integer"},"payment_method_id":{"type":"integer"},"payment_status":{"type":"string"},"transport_company_id":{"type":"integer"},"delivery_point_type":{"type":"string"},"delivery_point_id":{"type":"integer"},"track_number":{"type":"string","nullable":true},"delivery_cost":{"type":"integer"},"total_products_cost":{"type":"integer"},"total_order_cost":{"type":"integer"},"address_comment":{"type":"string","nullable":true},"order_comment":{"type":"string","nullable":true},"delivery_address":{"type":"string"},"is_mobile_order":{"type":"string"},"completed_at":{"type":"string","nullable":true},"viewed":{"type":"string"},"client_email":{"type":"string"},"client_phone":{"type":"string"},"client_phone_add":{"type":"string"},"client_name":{"type":"string"},"client_surname":{"type":"string"},"referrer":{"type":"string","nullable":true},"created_at":{},"client":{},"staff":{},"shop":{},"city":{},"payment_method":{},"transport_company":{},"domain":{}}}},"example":[]},{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"При заданном onlyCount — количество совпадений."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"total":{"type":"integer"},"per_page":{"type":"integer"},"total_page":{"type":"integer"}}},"example":{"total":0,"per_page":20,"total_page":0}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'order-get-orders-reports-productsinorders-from-date-to-date',
    '{"ru":"Выгрузить продажи товаров за период"}',
    '[{"type":"text","content":{"ru":"Суммирует проданное количество и стоимость по товару за период по московскому времени. Отменённые заказы исключаются."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Order."}},{"type":"code","content":{"ru":"GET /orders/reports/productsInOrders/2026-12-01/2026-12-02 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/ReportsController.php#L17)"}}]',
    'GET', '/orders/reports/productsInOrders/{from_date}/{to_date}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"from_date","required":true,"type":"string","description":{"ru":"Начальная дата отчёта, например 2026-12-01."},"location":"path"},{"name":"to_date","required":true,"type":"string","description":{"ru":"Конечная дата отчёта включительно."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"XLSX с отчётом по продажам."},"type":"string","content_type":"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet","schema":{"type":"string","format":"binary"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'order-get-orders-details-order-id',
    '{"ru":"Получить заказ с позициями и данными доставки"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для Order."}},{"type":"code","content":{"ru":"GET /orders/details/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L49)"}}]',
    'GET', '/orders/details/{order_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"order_id","required":true,"type":"integer","description":{"ru":"Идентификатор заказа. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"client_id":{"type":"integer"},"staff_id":{"type":"integer"},"order_status":{"type":"string"},"shop_id":{"type":"integer"},"city_id":{"type":"integer"},"payment_method_id":{"type":"integer"},"payment_status":{"type":"string"},"transport_company_id":{"type":"integer"},"delivery_point_type":{"type":"string"},"delivery_point_id":{"type":"integer"},"track_number":{"type":"string","nullable":true},"delivery_cost":{"type":"integer"},"total_products_cost":{"type":"integer"},"total_order_cost":{"type":"integer"},"address_comment":{"type":"string","nullable":true},"order_comment":{"type":"string","nullable":true},"delivery_address":{"type":"string"},"is_mobile_order":{"type":"string"},"completed_at":{"type":"string","nullable":true},"viewed":{"type":"string"},"client_email":{"type":"string"},"client_phone":{"type":"string"},"client_phone_add":{"type":"string"},"client_name":{"type":"string"},"client_surname":{"type":"string"},"referrer":{"type":"string","nullable":true},"created_at":{},"client":{},"staff":{},"shop":{},"city":{},"payment_method":{},"transport_company":{},"delivery_point":{},"domain":{},"items":{"type":"array","items":{"type":"object","properties":{"id":{},"product_id":{},"quantity":{},"price":{},"total_cost":{},"product":{}}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'order-get-orders-thanks-feedback-order-id',
    '{"ru":"Поблагодарить покупателя за обратную связь"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Order."}},{"type":"code","content":{"ru":"GET /orders/thanks-feedback/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L57)"}}]',
    'GET', '/orders/thanks-feedback/{order_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"order_id","required":true,"type":"integer","description":{"ru":"Идентификатор заказа. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'order-post-orders-change-status-order-id',
    '{"ru":"Изменить статус заказа"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Order."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L69)"}}]',
    'POST', '/orders/change-status/{order_id}', 'application/json',
    '{"type":"object","required":["status"],"properties":{"status":{"type":"string","enum":["new","confirm","delivered","ready","1c_err","return","cancel","duplicate","non_call","complete"],"description":"required|in:new,confirm,delivered,ready,1c_err,return,cancel,duplicate,non_call,complete"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"order_id","required":true,"type":"integer","description":{"ru":"Идентификатор заказа. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"status":"new"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'order-post-orders-change-method-pay-order-id',
    '{"ru":"Изменить способ оплаты заказа"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Order."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L82)"}}]',
    'POST', '/orders/change-method-pay/{order_id}', 'application/json',
    '{"type":"object","required":["payment_method_id"],"properties":{"payment_method_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:payment_methods,id"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"order_id","required":true,"type":"integer","description":{"ru":"Идентификатор заказа. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"payment_method_id":1}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 80, 'order-post-orders-create',
    '{"ru":"Создать заказ с позициями"}',
    '[{"type":"text","content":{"ru":"У заказа четыре поля читаются репозиторием по ключу: order_comment, referrer, bank_transfer_details и postcode. Передайте их вместе с позициями. Стоимость заказа равна сумме delivery_cost и total_products_cost."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Order."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L108)"}}]',
    'POST', '/orders/create', 'application/json',
    '{"type":"object","required":["client_id","shop_id","city_id","payment_method_id","transport_company_id","delivery_point_type","delivery_point_id","delivery_cost","total_products_cost","delivery_address","email","phone","client_name","client_surname","is_mobile_order","products","order_comment","bank_transfer_details","referrer","postcode"],"properties":{"client_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:clients,id"},"shop_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:shops,id"},"city_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:cities,id"},"payment_method_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:payment_methods,id"},"transport_company_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:transport_companies,id"},"delivery_point_type":{"type":"string","enum":["postamat","courier_city","pickup"],"description":"required|string|in:postamat,courier_city,pickup"},"delivery_point_id":{"type":"integer","minimum":0,"description":"required|int|min:0"},"delivery_cost":{"type":"number","minimum":0,"description":"required|numeric|min:0"},"total_products_cost":{"type":"number","minimum":0,"description":"required|numeric|min:0"},"order_comment":{"type":"string","nullable":true,"maxLength":4000,"description":"nullable|string|max:4000"},"delivery_address":{"type":"string","maxLength":4000,"description":"required|string|max:4000"},"email":{"type":"string","format":"email","maxLength":255,"description":"required|email|max:255"},"phone":{"type":"string","description":"required|string|regex:/^\\d\\d{3}\\d{3}\\d{2}\\d{2}$/"},"client_name":{"type":"string","maxLength":60,"description":"required|string|max:60"},"client_surname":{"type":"string","maxLength":60,"description":"required|string|max:60"},"is_mobile_order":{"type":"string","enum":["Y","N"],"description":"required|in:Y,N"},"referrer":{"type":"string","nullable":true,"maxLength":255,"description":"nullable|string|max:255"},"bank_transfer_details":{"type":"string","nullable":true,"maxLength":4000,"description":"nullable|string|max:4000"},"postcode":{"type":"string","nullable":true,"maxLength":20,"description":"nullable|string|max:20"},"products":{"type":"array","items":{"type":"object","required":["product_id","quantity","price"],"properties":{"product_id":{"type":"integer","minimum":1,"description":"required|int|min:1|exists:products,id"},"quantity":{"type":"integer","minimum":1,"description":"required|int|min:1"},"price":{"type":"number","minimum":0,"description":"required|numeric|min:0"}}},"description":"required|array"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"client_id":1,"shop_id":1,"city_id":1,"payment_method_id":1,"transport_company_id":1,"delivery_point_type":"postamat","delivery_point_id":1,"delivery_cost":300,"total_products_cost":1500,"delivery_address":"ул. Примерная, 1","email":"user@example.test","phone":"79991234567","client_name":"Иван","client_surname":"Иванов","is_mobile_order":"Y","products":[{"product_id":1,"quantity":1,"price":1500}],"order_comment":"Доставить после 15:00","bank_transfer_details":null,"referrer":null,"postcode":"101000"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"orderId":{"type":"integer"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 90, 'order-post-orders-change-tracknumber-order-id',
    '{"ru":"Записать трек-номер отправления"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для Order."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Order/Http/Controllers/OrderController.php#L95)"}}]',
    'POST', '/orders/change-tracknumber/{order_id}', 'application/json',
    '{"type":"object","required":["tracknumber"],"properties":{"tracknumber":{"type":"string","minLength":2,"description":"required|string|min:2"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"order_id","required":true,"type":"integer","description":{"ru":"Идентификатор заказа. Шаблон маршрута: ^[0-9]+$."},"location":"path"}]',
    '{"tracknumber":"Пример"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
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
