-- Engine / Разработка и установка модуля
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
    @engine_id, NULL, 1, 50, 'developers',
    '{"ru":"Разработка и установка модуля"}',
    '[{"type":"text","content":{"ru":"Ниже — пример модуля Example с публичным GET /api/example/status. Код хранится в app/src/Modules/Example. Composer уже загружает пространство имён Modules через PSR-4. Выполните команду в каталоге проекта."}},{"type":"code","content":{"ru":"docker compose exec app php artisan module:make Example"},"language":"bash"},{"type":"text","content":{"ru":"Проверьте module.json: name должен совпадать с именем каталога, providers должен содержать Modules\\Example\\Providers\\ExampleServiceProvider. В requires перечислите модули, от которых зависит код. Генератор создаёт сервис-провайдер и RouteServiceProvider. Провайдер маршрутов должен регистрировать Routes/api.php с префиксом api и группой api."}},{"type":"code","content":{"ru":"<?php\n// Modules/Example/Http/Controllers/StatusController.php\nnamespace Modules\\Example\\Http\\Controllers;\n\nuse Illuminate\\Http\\JsonResponse;\n\nclass StatusController\n{\n    public function show(): JsonResponse\n    {\n        return response()->json([''status'' => ''ok'']);\n    }\n}"},"language":"php"},{"type":"code","content":{"ru":"<?php\n// Modules/Example/Routes/api.php\nuse Illuminate\\Support\\Facades\\Route;\nuse Modules\\Example\\Http\\Controllers\\StatusController;\n\nRoute::get(''example/status'', [StatusController::class, ''show'']);"},"language":"php"},{"type":"text","content":{"ru":"Для записи данных создайте FormRequest с rules(), модели в Entities, миграции в Database/Migrations и сидер ExampleDatabaseSeeder. Подключите миграции через loadMigrationsFrom в boot() провайдера. Зависимости сервисов связывайте в register(). Для клиентской сессии подключите web и auth:client. Для служебных операций добавьте auth:staff и политику can. Примеры регистрации прав и меню находятся в Database/Seeders модуля Catalog."}},{"type":"card","content":{"ru":"В Modules/Example/openapi.yaml укажите путь, доступ, поля и ответы. В ApiDocumentation создайте раздел внутри модуля, заполните endpoint, request_headers, request_parameters и responses. Для тела добавьте request_body и request_example. Разделы методов находятся на третьем уровне. При повторном импорте SQL используйте прежний slug раздела."},"variant":"accent","title":{"ru":"Как описать новый метод"}},{"type":"text","content":{"ru":"Для установки готового расширения доставьте каталог Example на сервер в app/src/Modules, проверьте совместимость PHP и зависимости requires. Если нужны новые Composer-пакеты, добавьте их в composer.json приложения, обновите lock-файл при сборке и установите зависимости на сервере. Затем включите модуль и примените его миграции и сидеры."}},{"type":"code","content":{"ru":"docker compose exec app php artisan module:enable Example\ndocker compose exec app php artisan module:migrate Example --force\n# Если модуль поставляется с сидером:\ndocker compose exec app php artisan module:seed Example --force\ndocker compose exec app php artisan route:clear\ndocker compose exec app php artisan route:list --path=api/example\ncurl -fsS -H \"Accept: application/json\" \"$API_BASE/api/example/status\""},"language":"bash"},{"type":"text","content":{"ru":"Ожидаемый ответ примера — {\"status\":\"ok\"}. Состояние активации хранится в app/src/modules_statuses.json. Для отключения выполните module:disable Example и очистите кеш маршрутов. Данные и конфигурацию учитывайте отдельно при обновлении или удалении расширения."}},{"type":"text","content":{"ru":"Проверьте метод без входа, под нужной ролью и без требуемого права. Для формы проверьте пропущенное поле, минимальное допустимое значение и пустой массив. Сверьте статус и форму ответа с примерами, включая ошибки."}}]',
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
