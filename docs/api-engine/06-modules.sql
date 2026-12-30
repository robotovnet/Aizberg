-- Engine / Справочник модулей и методов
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
    @engine_id, NULL, 1, 40, 'modules',
    '{"ru":"Справочник модулей и методов"}',
    '[{"type":"text","content":{"ru":"Нажмите на название модуля, чтобы открыть его раздел со списком методов. Для проверки примеров cURL сначала задайте API_BASE и подготовьте сессию в разделе подключения к API. Значения ID, контакты и имена файлов в примерах замените своими. Для запросов с телом звёздочкой отмечены обязательные поля. Ограничения размеров файлов указаны в КиБ.\n\n[Скачать спецификацию OpenAPI 3.2.1](https://raw.githubusercontent.com/robotovnet/Aizberg/refs/heads/main/app/src/public/open_api/openapi.yaml)"}}]',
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
    -- Вступление обновляется отдельно от списка, который собирает 99-navigation.sql.
    description_blocks = JSON_SET(COALESCE(description_blocks, JSON_ARRAY()), '$[0]', JSON_EXTRACT(VALUES(description_blocks), '$[0]')),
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
