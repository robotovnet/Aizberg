-- Engine / YandexWordstat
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
    @engine_id, @modules, 2, 450, 'module-yandexwordstat',
    '{"ru":"YandexWordstat"}',
    '[{"type":"text","content":{"ru":"Принимает Excel с артикулами, P/N и моделями. Ставит получение статистики поисковых фраз в очередь wordstat, показывает прогресс и выгружает результат."}},{"type":"card","content":{"ru":"Проверьте баланс, загрузите XLSX и отслеживайте очередь через /yandex-wordstat/tasksInWork. Выгрузите результат перед очисткой. Запросы clearStat и clearJobs меняют данные."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/YandexWordstat)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-yandexwordstat');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'yandexwordstat-get-api-yandex-wordstat',
    '{"ru":"Получить пользователя по API-токену"}',
    '[{"type":"text","content":{"ru":"Возвращает профиль пользователя из таблицы users по токену auth:api. Сессии клиентов и сотрудников работают отдельно."}},{"type":"important","content":{"ru":"В стандартной миграции users нет поля api_token. Настройте хранение токенов до использования этого метода. Для обычного входа выберите /clients/login-by-email или /staff/login-by-email."}},{"type":"code","content":{"ru":"curl -sS \\\n  -H ''Accept: application/json'' \\\n  -H \"Authorization: Bearer $API_TOKEN\" \\\n  \"$API_BASE/api/yandex-wordstat\""},"language":"bash"}]',
    'GET', '/api/yandex-wordstat', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Authorization","required":true,"type":"string","description":{"ru":"Токен пользователя из users. Подставьте значение после Bearer."},"example":"Bearer <api_token>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Профиль пользователя без скрытых полей модели. В примере показана часть полей."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"id":{"type":"integer"},"name":{},"email":{},"email_verified_at":{},"created_at":{},"updated_at":{}}},"example":{"id":1,"name":"Анна","email":"user@example.test"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Проверьте токен в заголовке Authorization."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"429","name":{"ru":"Превышен лимит"},"description":{"ru":"Превышен лимит запросов. Время ожидания смотрите в Retry-After."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Если токен передан, а у таблицы users отсутствует колонка api_token, драйвер БД вернёт ошибку."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'yandexwordstat-post-yandex-wordstat-uploadexcel',
    '{"ru":"Поставить в очередь фразы из Excel"}',
    '[{"type":"text","content":{"ru":"Добавляет фразы в очередь. Загрузите XLSX до 20 МиБ. В трёх первых столбцах укажите артикул, совместимые P/N и модели. Несколько номеров или моделей разделите запятыми."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для YandexWordstat."}},{"type":"text","content":{"ru":"В примере @ обозначает путь к файлу на вашем компьютере. Подставьте свой файл."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля формы"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"excel"},"c1":{"ru":"файл *"},"c2":{"ru":"Файл XLSX с артикулами, номерами деталей и моделями. До 20480 КиБ."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -F ''excel=@excel.xlsx'' \\\n  \"$API_BASE/yandex-wordstat/uploadExcel\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L15)"}}]',
    'POST', '/yandex-wordstat/uploadExcel', 'multipart/form-data',
    '{"type":"object","required":["excel"],"properties":{"excel":{"type":"string","format":"binary","description":"Файл XLSX с артикулами, номерами деталей и моделями. До 20480 КиБ."}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"При загрузке файлов клиент сам добавляет boundary. В cURL достаточно параметра -F."},"example":"multipart/form-data"}]',
    '[]',
    '{"excel":"@excel.xlsx"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Задания поставлены в очередь."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"success":{"type":"boolean"}}},"example":{"success":true}},{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Парсер SimpleXLSX выводит текст ошибки чтения."},"type":"string","content_type":"text/html","schema":{"type":"string"}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Файл не загружен"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"error":{"type":"string"}}},"example":{"error":"Файл не загружен"}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Файл не является excel"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"error":{"type":"string"}}},"example":{"error":"Файл не является excel"}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Файл слишком большой"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"error":{"type":"string"}}},"example":{"error":"Файл слишком большой"}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Файл пустой"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"error":{"type":"string"}}},"example":{"error":"Файл пустой"}},{"status_code":"400","name":{"ru":"Ошибка запроса"},"description":{"ru":"Файл поврежден"},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"error":{"type":"string"}}},"example":{"error":"Файл поврежден"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'yandexwordstat-get-yandex-wordstat-balance',
    '{"ru":"Получить баланс XMLRiver"}',
    '[{"type":"text","content":{"ru":"Возвращает баланс XMLRiver. Перед обработкой большой таблицы проверьте, достаточно ли средств для запросов."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для YandexWordstat."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/yandex-wordstat/balance\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L44)"}}]',
    'GET', '/yandex-wordstat/balance', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Остаток средств на счёте XMLRiver в поле balance."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"balance":{}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'yandexwordstat-get-yandex-wordstat-clearstat',
    '{"ru":"Очистить собранную статистику Wordstat"}',
    '[{"type":"important","content":{"ru":"Удаляет накопленную статистику Wordstat. Сначала скачайте результаты. Этот GET нельзя вызывать при автоматическом обновлении страницы."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для YandexWordstat."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/yandex-wordstat/clearStat\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L53)"}}]',
    'GET', '/yandex-wordstat/clearStat', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Статистика очищена. Поле success равно true."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"success":{"type":"boolean"}}},"example":{"success":true}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'yandexwordstat-get-yandex-wordstat-tasksinwork',
    '{"ru":"Проверить очередь и количество обработанных фраз"}',
    '[{"type":"text","content":{"ru":"Возвращает tasksInWork и totalPhrases. Используйте их для отслеживания обработки после загрузки XLSX."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для YandexWordstat."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/yandex-wordstat/tasksInWork\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L60)"}}]',
    'GET', '/yandex-wordstat/tasksInWork', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"В ответе поля tasksInWork, totalPhrases."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"tasksInWork":{"type":"integer"},"totalPhrases":{"type":"integer"}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'yandexwordstat-get-yandex-wordstat-downloadexcel',
    '{"ru":"Скачать статистику поисковых фраз в Excel"}',
    '[{"type":"text","content":{"ru":"Выгружает собранные данные в Excel. Перед скачиванием проверьте состояние очереди, чтобы получить полный результат."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право view для YandexWordstat."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -o wordstat.xlsx \\\n  \"$API_BASE/yandex-wordstat/downloadExcel\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L71)"}}]',
    'GET', '/yandex-wordstat/downloadExcel', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"XLSX со статистикой Wordstat."},"type":"string","content_type":"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet","schema":{"type":"string","format":"binary"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'yandexwordstat-get-yandex-wordstat-clearjobs',
    '{"ru":"Удалить задания из очереди Wordstat"}',
    '[{"type":"important","content":{"ru":"Удаляет задания Wordstat из очереди. Сначала проверьте tasksInWork. Этот GET прерывает обработку ожидающих заданий."}},{"type":"text","content":{"ru":"Нужна сессия сотрудника. Сервер проверяет право management для YandexWordstat."}},{"type":"code","content":{"ru":"curl -sS \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  \"$API_BASE/yandex-wordstat/clearJobs\""},"language":"bash"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/YandexWordstat/Http/Controllers/WordstatController.php#L76)"}}]',
    'GET', '/yandex-wordstat/clearJobs', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Cookie сессии сотрудника после входа. Сохраняйте обновления из Set-Cookie."},"example":"<имя cookie>=<значение сессии>"}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Задания удалены из очереди. Поле success равно true."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"success":{"type":"boolean"}}},"example":{"success":true}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Сессия отсутствует или истекла. Выполните вход сотрудника и повторите запрос с обновлёнными cookie."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"У сотрудника нет права на это действие. Проверьте права его группы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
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
