-- Engine / MatrixType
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
    @engine_id, @modules, 2, 310, 'module-matrixtype',
    '{"ru":"MatrixType"}',
    '[{"type":"text","content":{"ru":"Ведёт справочник типов матриц и позволяет узнать тип матрицы по товару."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/MatrixType)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-matrixtype');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'matrixtype-get-api-matrix-type',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает сериализованную модель пользователя из провайдера users. В штатной миграции users нет колонки api_token: перед использованием этого token guard настройте хранение токенов на своём экземпляре."}},{"type":"text","content":{"ru":"Токен пользователя (auth:api)."}}]',
    'GET', '/api/matrix-type', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен провайдера users."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Текущий пользователь guard api. Скрытые поля модели исключены."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'matrixtype-get-matrix-type',
    '{"ru":"Тип матрицы · Список"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для MatrixType."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeController.php#L19)"}}]',
    'GET', '/matrix-type', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Массив записей. При пустой выборке возвращается []."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"margin_up_to_BP":{"type":"string"},"EXW_price":{"type":"string"},"weight_in_kg":{"type":"string"},"MRP_markup":{"type":"string"},"RRP_markup":{"type":"string"},"margin_up_to_P2":{"type":"string"},"margin_up_to_P3":{"type":"string"},"margin_up_to_P4":{"type":"string"},"mark_up_contract":{"type":"string"},"created_at":{}}}},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'matrixtype-get-matrix-type-matrix-id',
    '{"ru":"Тип матрицы · Карточка"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для MatrixType."}},{"type":"code","content":{"ru":"GET /matrix-type/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeController.php#L24)"}}]',
    'GET', '/matrix-type/{matrix_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"matrix_id","required":true,"type":"integer","description":{"ru":"Идентификатор типа матрицы."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{"type":"string"},"margin_up_to_BP":{"type":"string"},"EXW_price":{"type":"string"},"weight_in_kg":{"type":"string"},"MRP_markup":{"type":"string"},"RRP_markup":{"type":"string"},"margin_up_to_P2":{"type":"string"},"margin_up_to_P3":{"type":"string"},"margin_up_to_P4":{"type":"string"},"mark_up_contract":{"type":"string"},"created_at":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Тип матрицы не найден."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'matrixtype-post-matrix-type',
    '{"ru":"Тип матрицы · Создание"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для MatrixType."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeController.php#L29)"}}]',
    'POST', '/matrix-type', 'application/json',
    '{"type":"object","required":["name","margin_up_to_BP","EXW_price","weight_in_kg","MRP_markup","RRP_markup","margin_up_to_P2","margin_up_to_P3","margin_up_to_P4","mark_up_contract"],"properties":{"name":{"type":"string","maxLength":255,"description":"Название. required|string|max:255"},"margin_up_to_BP":{"type":"number","minimum":0,"description":"Маржа до BP. required|numeric|min:0"},"EXW_price":{"type":"number","minimum":0,"description":"Цена EXW. required|numeric|min:0"},"weight_in_kg":{"type":"number","minimum":0,"description":"Вес в кг. required|numeric|min:0"},"MRP_markup":{"type":"number","minimum":0,"description":"Наценка MRP. required|numeric|min:0"},"RRP_markup":{"type":"number","minimum":0,"description":"Наценка RRP. required|numeric|min:0"},"margin_up_to_P2":{"type":"number","minimum":0,"description":"Маржа до P2. required|numeric|min:0"},"margin_up_to_P3":{"type":"number","minimum":0,"description":"Маржа до P3. required|numeric|min:0"},"margin_up_to_P4":{"type":"number","minimum":0,"description":"Маржа до P4. required|numeric|min:0"},"mark_up_contract":{"type":"number","minimum":0,"description":"Наценка по договору. required|numeric|min:0"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"name":"Пример","margin_up_to_BP":1,"EXW_price":1,"weight_in_kg":1,"MRP_markup":1,"RRP_markup":1,"margin_up_to_P2":1,"margin_up_to_P3":1,"margin_up_to_P4":1,"mark_up_contract":1}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'matrixtype-put-matrix-type-matrix-id',
    '{"ru":"Тип матрицы · Изменение"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для MatrixType."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeController.php#L37)"}}]',
    'PUT', '/matrix-type/{matrix_id}', 'application/json',
    '{"type":"object","required":["name","margin_up_to_BP","EXW_price","weight_in_kg","MRP_markup","RRP_markup","margin_up_to_P2","margin_up_to_P3","margin_up_to_P4","mark_up_contract"],"properties":{"name":{"type":"string","maxLength":255,"description":"Название. required|string|max:255"},"margin_up_to_BP":{"type":"number","minimum":0,"description":"Маржа до BP. required|numeric|min:0"},"EXW_price":{"type":"number","minimum":0,"description":"Цена EXW. required|numeric|min:0"},"weight_in_kg":{"type":"number","minimum":0,"description":"Вес в кг. required|numeric|min:0"},"MRP_markup":{"type":"number","minimum":0,"description":"Наценка MRP. required|numeric|min:0"},"RRP_markup":{"type":"number","minimum":0,"description":"Наценка RRP. required|numeric|min:0"},"margin_up_to_P2":{"type":"number","minimum":0,"description":"Маржа до P2. required|numeric|min:0"},"margin_up_to_P3":{"type":"number","minimum":0,"description":"Маржа до P3. required|numeric|min:0"},"margin_up_to_P4":{"type":"number","minimum":0,"description":"Маржа до P4. required|numeric|min:0"},"mark_up_contract":{"type":"number","minimum":0,"description":"Наценка по договору. required|numeric|min:0"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"matrix_id","required":true,"type":"integer","description":{"ru":"Идентификатор типа матрицы."},"location":"path"}]',
    '{"name":"Пример","margin_up_to_BP":1,"EXW_price":1,"weight_in_kg":1,"MRP_markup":1,"RRP_markup":1,"margin_up_to_P2":1,"margin_up_to_P3":1,"margin_up_to_P4":1,"mark_up_contract":1}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Тип матрицы не найден."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'matrixtype-delete-matrix-type-matrix-id',
    '{"ru":"Тип матрицы · Удаление"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для MatrixType."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeController.php#L46)"}}]',
    'DELETE', '/matrix-type/{matrix_id}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"matrix_id","required":true,"type":"integer","description":{"ru":"Идентификатор типа матрицы."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"success"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'matrixtype-get-matrix-type-product-productid',
    '{"ru":"Узнать тип матрицы товара"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника."}},{"type":"code","content":{"ru":"GET /matrix-type/product/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/MatrixType/Http/Controllers/MatrixTypeProductController.php#L24)"}}]',
    'GET', '/matrix-type/product/{productId}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"productId","required":true,"type":"integer","description":{"ru":"Идентификатор товара."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Идентификатор типа матрицы или null при отсутствии связи."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"success":{"type":"boolean"},"data":{"type":"object","properties":{"matrix_type_id":{"type":"integer","nullable":true}}}}},"example":{"success":true,"data":{"matrix_type_id":null}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
