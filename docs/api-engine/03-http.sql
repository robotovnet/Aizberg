-- Engine / Как работать с HTTP API
-- MariaDB. Импортируйте файлы по имени в выбранную базу Aizberg.
SET NAMES utf8mb4;
SET @engine_saved_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@engine_saved_mode, ''), 'NO_BACKSLASH_ESCAPES');
START TRANSACTION;
SET @engine_id = (SELECT id FROM api_documentations WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine' AND deleted_at IS NULL FOR UPDATE);

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, NULL, 1, 30, 'http',
    '{"ru":"Как работать с HTTP API"}',
    '[{"type":"text","content":{"ru":"Берите HTTP-метод и полный путь из карточки. У публичных и служебных методов встречаются как /api/…, так и пути без этого префикса. Подставляйте значения вместо {id}. Сегмент с ? необязателен. Для GET Laravel также поддерживает HEAD без тела ответа."}},{"type":"table","columns":[{"key":"a","title":{"ru":"Доступ"}},{"key":"b","title":{"ru":"Что передать"}}],"rows":[{"cells":{"a":{"ru":"Публичное чтение"},"b":{"ru":"Accept: application/json. Для маршрутов с ajax обязателен X-Requested-With: XMLHttpRequest."}}},{"cells":{"a":{"ru":"auth:client / auth:staff"},"b":{"ru":"Cookie той же Laravel-сессии после входа клиентом или сотрудником. Сохраняйте cookie из каждого ответа. Для запросов браузера между разрешёнными origin включите credentials."}}},{"cells":{"a":{"ru":"Политика can"},"b":{"ru":"У сотрудника должно быть право действия по указанной политике. Сервер проверяет его до выполнения контроллера."}}},{"cells":{"a":{"ru":"auth:api"},"b":{"ru":"Стандартный токен Laravel для провайдера users. Служебные GET-методы модулей с этим guard возвращают текущего User. Выпуск токенов должен быть настроен на экземпляре."}}},{"cells":{"a":{"ru":"CSRF"},"b":{"ru":"В production для изменяющих web-запросов передайте X-XSRF-TOKEN (URL-декодированное значение cookie XSRF-TOKEN) или X-CSRF-TOKEN с токеном той же сессии. Исключения учтены в карточках."}}}]},{"type":"card","content":{"ru":"Сначала выполните GET через web middleware, например /countries/all с заголовком AJAX. Сохраните cookie. При входе передайте CSRF и тот же cookie jar. После входа используйте обновлённые cookie."},"title":{"ru":"Сессия на практике"},"variant":"accent"},{"type":"code","content":{"ru":"curl -fsS -c cookies.txt -H \"Accept: application/json\" -H \"X-Requested-With: XMLHttpRequest\" \"$API_BASE/countries/all\"\n# XSRF — URL-декодированное значение XSRF-TOKEN из cookies.txt\ncurl -sS -b cookies.txt -c cookies.txt -H \"Accept: application/json\" -H \"X-Requested-With: XMLHttpRequest\" -H \"X-XSRF-TOKEN: $XSRF\" -H \"Content-Type: application/json\" --data ''{\"email\":\"user@example.test\",\"password\":\"example123\"}'' \"$API_BASE/clients/login-by-email\""},"language":"bash"},{"type":"text","content":{"ru":"Передавайте JSON с Content-Type: application/json. Для файлов используйте multipart/form-data с boundary, который формирует HTTP-клиент. Для загрузок PATCH через PHP доступна отправка multipart методом POST с полем _method=PATCH. Для списков смотрите параметры конкретного метода: некоторые отдают массив, другие — страницу с метаданными."}},{"type":"important","content":{"ru":"У части исторических маршрутов GET меняет состояние, например добавляет похожий товар. Проверяйте назначение перед автоматическим обходом ссылок."}},{"type":"table","columns":[{"key":"a","title":{"ru":"Состояние"}},{"key":"b","title":{"ru":"Как обработать"}}],"rows":[{"cells":{"a":{"ru":"400 / 422"},"b":{"ru":"Смотрите тело ответа. Бизнес-ошибка может находиться в message, errors или error. FormRequest обычно возвращает 422 с массивами сообщений по именам полей."}}},{"cells":{"a":{"ru":"401 / 403"},"b":{"ru":"Восстановите нужную сессию либо проверьте право действия. Без Accept: application/json обработка запроса может переходить в HTML-режим."}}},{"cells":{"a":{"ru":"404 / 405"},"b":{"ru":"Проверьте путь, форму параметра и наличие записи. Middleware ajax также возвращает пустой ответ 405 при отсутствии заголовка AJAX."}}},{"cells":{"a":{"ru":"419 / 429"},"b":{"ru":"Обновите CSRF-токен той же сессии либо дождитесь снятия лимита. Группа api допускает 60 запросов в минуту на пользователя или IP."}}},{"cells":{"a":{"ru":"413 / 500 / 503"},"b":{"ru":"Лимит размера запроса может сработать до валидации. Для ошибок сервера и режима обслуживания проверьте журналы приложения и Nginx."}}}]}]',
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

COMMIT;
SET SESSION sql_mode = @engine_saved_mode;
