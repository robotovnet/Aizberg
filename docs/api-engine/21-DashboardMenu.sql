-- Engine / DashboardMenu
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
    @engine_id, @modules, 2, 210, 'module-dashboardmenu',
    '{"ru":"DashboardMenu"}',
    '[{"type":"text","content":{"ru":"Собирает дерево пунктов меню сотрудника с учётом его прав."}},{"type":"card","content":{"ru":"Войдите как сотрудник и запросите /dashboard-menu/all. Обновляйте меню после изменения групп. Сервер отдельно проверяет доступ к операциям."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/DashboardMenu)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-dashboardmenu');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'dashboardmenu-get-api-dashboardmenu',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает профиль пользователя из таблицы users по токену auth:api. Сессии клиентов и сотрудников работают отдельно."}},{"type":"important","content":{"ru":"В стандартной миграции users нет поля api_token. Настройте хранение токенов до использования этого метода. Для обычного входа выберите /clients/login-by-email или /staff/login-by-email."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  -H \"Authorization: Bearer $API_TOKEN\" \\\n  \"$API_BASE/api/dashboardmenu\""},"language":"bash"},{"type":"table","columns":[{"key":"c0","title":{"ru":"Ответ 200"}},{"key":"c1","title":{"ru":"Тип"}},{"key":"c2","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"id"},"c1":{"ru":"целое"},"c2":{"ru":"ID пользователя."}}},{"cells":{"c0":{"ru":"name"},"c1":{"ru":"строка"},"c2":{"ru":"Имя авторизованного пользователя."}}},{"cells":{"c0":{"ru":"email"},"c1":{"ru":"строка"},"c2":{"ru":"Адрес электронной почты пользователя."}}},{"cells":{"c0":{"ru":"email_verified_at"},"c1":{"ru":"строка / null"},"c2":{"ru":"Время подтверждения адреса. До подтверждения возвращается null."}}},{"cells":{"c0":{"ru":"created_at"},"c1":{"ru":"строка"},"c2":{"ru":"Дата и время регистрации пользователя."}}},{"cells":{"c0":{"ru":"updated_at"},"c1":{"ru":"строка"},"c2":{"ru":"Дата и время последнего изменения записи."}}}]},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле ошибки"}},{"key":"c1","title":{"ru":"HTTP"}},{"key":"c2","title":{"ru":"Тип"}},{"key":"c3","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"message"},"c1":{"ru":"401, 429, 500"},"c2":{"ru":"строка"},"c3":{"ru":"Пояснение причины отказа. Для обработки используйте HTTP-код."}}}]}]',
    'GET', '/api/dashboardmenu', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен пользователя из users. Подставьте значение после Bearer."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer","description":"ID пользователя."},"name":{"type":"string","description":"Имя авторизованного пользователя."},"email":{"type":"string","description":"Адрес электронной почты пользователя."},"email_verified_at":{"nullable":true,"type":"string","description":"Время подтверждения адреса. До подтверждения возвращается null."},"created_at":{"type":"string","description":"Дата и время регистрации пользователя."},"updated_at":{"type":"string","description":"Дата и время последнего изменения записи."}},"description":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"example":{"id":1,"name":"Анна","email":"user@example.test"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Проверьте токен в заголовке Authorization."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Причина отказа в авторизации. Проверьте данные для входа или сессию."}},"description":"Проверьте токен в заголовке Authorization."},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Сообщение о превышении частоты запросов."}},"description":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Сообщение о сбое на стороне сервера."}},"description":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'dashboardmenu-get-dashboard-menu-all',
    '{"ru":"Получить меню сотрудника"}',
    '[{"type":"text","content":{"ru":"Возвращает доступные сотруднику пункты меню. Для построения вложенного меню учитывайте parent и order."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/dashboard-menu/all\""},"language":"bash"},{"type":"table","columns":[{"key":"c0","title":{"ru":"Ответ 200"}},{"key":"c1","title":{"ru":"Тип"}},{"key":"c2","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"[].name"},"c1":{"ru":"строка"},"c2":{"ru":"Название пункта меню."}}},{"cells":{"c0":{"ru":"[].code"},"c1":{"ru":"строка"},"c2":{"ru":"Символьный код пункта меню."}}},{"cells":{"c0":{"ru":"[].parent"},"c1":{"ru":"строка / null"},"c2":{"ru":"Код родительского пункта меню."}}},{"cells":{"c0":{"ru":"[].href"},"c1":{"ru":"строка / null"},"c2":{"ru":"Адрес страницы, открываемой из меню."}}},{"cells":{"c0":{"ru":"[].image_src"},"c1":{"ru":"строка / null"},"c2":{"ru":"Путь к изображению пункта меню."}}},{"cells":{"c0":{"ru":"[].image_inline"},"c1":{"ru":"строка / null"},"c2":{"ru":"Встроенное изображение пункта меню."}}},{"cells":{"c0":{"ru":"[].symbol"},"c1":{"ru":"строка / null"},"c2":{"ru":"Символ, используемый в пункте меню."}}},{"cells":{"c0":{"ru":"[].order"},"c1":{"ru":"целое"},"c2":{"ru":"Позиция при сортировке записей."}}},{"cells":{"c0":{"ru":"[].policy"},"c1":{"ru":"строка / null"},"c2":{"ru":"Код права, необходимого для доступа."}}},{"cells":{"c0":{"ru":"[].level"},"c1":{"ru":"целое"},"c2":{"ru":"Уровень вложенности пункта меню."}}},{"cells":{"c0":{"ru":"[].children"},"c1":{"ru":"массив объектов"},"c2":{"ru":"Пункты следующего уровня меню."}}},{"cells":{"c0":{"ru":"[].children[].name"},"c1":{"ru":"строка"},"c2":{"ru":"Название пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].code"},"c1":{"ru":"строка"},"c2":{"ru":"Символьный код пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].parent"},"c1":{"ru":"строка"},"c2":{"ru":"Код родительского пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].href"},"c1":{"ru":"строка"},"c2":{"ru":"Адрес страницы, открываемой из меню."}}},{"cells":{"c0":{"ru":"[].children[].image_src"},"c1":{"ru":"строка"},"c2":{"ru":"Путь к изображению пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].image_inline"},"c1":{"ru":"строка"},"c2":{"ru":"Встроенное изображение пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].symbol"},"c1":{"ru":"строка"},"c2":{"ru":"Символ, используемый в пункте меню."}}},{"cells":{"c0":{"ru":"[].children[].order"},"c1":{"ru":"целое"},"c2":{"ru":"Позиция при сортировке записей."}}},{"cells":{"c0":{"ru":"[].children[].policy"},"c1":{"ru":"строка"},"c2":{"ru":"Код права, необходимого для доступа."}}},{"cells":{"c0":{"ru":"[].children[].level"},"c1":{"ru":"целое"},"c2":{"ru":"Уровень вложенности пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children"},"c1":{"ru":"массив объектов"},"c2":{"ru":"Пункты следующего уровня меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].name"},"c1":{"ru":"строка"},"c2":{"ru":"Название пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].code"},"c1":{"ru":"строка"},"c2":{"ru":"Символьный код пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].parent"},"c1":{"ru":"строка"},"c2":{"ru":"Код родительского пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].href"},"c1":{"ru":"строка"},"c2":{"ru":"Адрес страницы, открываемой из меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].image_src"},"c1":{"ru":"строка"},"c2":{"ru":"Путь к изображению пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].image_inline"},"c1":{"ru":"строка"},"c2":{"ru":"Встроенное изображение пункта меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].symbol"},"c1":{"ru":"строка"},"c2":{"ru":"Символ, используемый в пункте меню."}}},{"cells":{"c0":{"ru":"[].children[].children[].order"},"c1":{"ru":"целое"},"c2":{"ru":"Позиция при сортировке записей."}}},{"cells":{"c0":{"ru":"[].children[].children[].policy"},"c1":{"ru":"строка"},"c2":{"ru":"Код права, необходимого для доступа."}}},{"cells":{"c0":{"ru":"[].children[].children[].level"},"c1":{"ru":"целое"},"c2":{"ru":"Уровень вложенности пункта меню."}}}]},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле ошибки"}},{"key":"c1","title":{"ru":"HTTP"}},{"key":"c2","title":{"ru":"Тип"}},{"key":"c3","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"message"},"c1":{"ru":"401"},"c2":{"ru":"строка"},"c3":{"ru":"Причина отказа в авторизации. Проверьте данные для входа или сессию."}}}]},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/DashboardMenu/Http/Controllers/DashboardMenuController.php#L31)"}}]',
    'GET', '/dashboard-menu/all', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Возвращает доступные сотруднику пункты меню. Пример показывает пустую выборку."},"type":"array","content_type":"application/json","schema":{"type":"array","items":{"type":"object","properties":{"name":{"type":"string","description":"Название пункта меню."},"code":{"type":"string","description":"Символьный код пункта меню."},"parent":{"type":"string","nullable":true,"description":"Код родительского пункта меню."},"href":{"type":"string","nullable":true,"description":"Адрес страницы, открываемой из меню."},"image_src":{"type":"string","nullable":true,"description":"Путь к изображению пункта меню."},"image_inline":{"type":"string","nullable":true,"description":"Встроенное изображение пункта меню."},"symbol":{"type":"string","nullable":true,"description":"Символ, используемый в пункте меню."},"order":{"type":"integer","description":"Позиция при сортировке записей."},"policy":{"type":"string","nullable":true,"description":"Код права, необходимого для доступа."},"level":{"type":"integer","description":"Уровень вложенности пункта меню."},"children":{"type":"array","items":{"type":"object","properties":{"name":{"type":"string","description":"Название пункта меню."},"code":{"type":"string","description":"Символьный код пункта меню."},"parent":{"type":"string","description":"Код родительского пункта меню."},"href":{"type":"string","description":"Адрес страницы, открываемой из меню."},"image_src":{"type":"string","description":"Путь к изображению пункта меню."},"image_inline":{"type":"string","description":"Встроенное изображение пункта меню."},"symbol":{"type":"string","description":"Символ, используемый в пункте меню."},"order":{"type":"integer","description":"Позиция при сортировке записей."},"policy":{"type":"string","description":"Код права, необходимого для доступа."},"level":{"type":"integer","description":"Уровень вложенности пункта меню."},"children":{"type":"array","items":{"type":"object","properties":{"name":{"type":"string","description":"Название пункта меню."},"code":{"type":"string","description":"Символьный код пункта меню."},"parent":{"type":"string","description":"Код родительского пункта меню."},"href":{"type":"string","description":"Адрес страницы, открываемой из меню."},"image_src":{"type":"string","description":"Путь к изображению пункта меню."},"image_inline":{"type":"string","description":"Встроенное изображение пункта меню."},"symbol":{"type":"string","description":"Символ, используемый в пункте меню."},"order":{"type":"integer","description":"Позиция при сортировке записей."},"policy":{"type":"string","description":"Код права, необходимого для доступа."},"level":{"type":"integer","description":"Уровень вложенности пункта меню."}},"description":"Дочерний узел с полями родительского узла."},"description":"Пункты следующего уровня меню."}},"description":"Дочерний узел с полями родительского узла."},"description":"Пункты следующего уровня меню."}},"description":"Данные пункта меню."},"description":"Возвращает доступные сотруднику пункты меню. Пример показывает пустую выборку."},"example":[]},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Причина отказа в авторизации. Проверьте данные для входа или сессию."}},"description":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"example":{"message":"Unauthenticated."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
