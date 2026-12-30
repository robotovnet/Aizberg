-- Engine / Импорт справочника Engine
-- MariaDB. Импортируйте файлы по имени в выбранную базу Aizberg.
SET NAMES utf8mb4;
SET @engine_saved_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@engine_saved_mode, ''), 'NO_BACKSLASH_ESCAPES');
START TRANSACTION;
SET @engine_id = (SELECT id FROM api_documentations WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine' AND deleted_at IS NULL FOR UPDATE);

SET @operations = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'operations');
SET @engine_id = IF(@operations IS NULL, NULL, @engine_id);
INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @operations, 2, 10, 'import-engine',
    '{"ru":"Импорт справочника Engine"}',
    '[{"type":"text","content":{"ru":"Файлы из docs/api-engine загружаются в MariaDB после миграций ApiDocumentation. До импорта сделайте копию базы. Проверьте, что владелец с clients.id=2 существует и документ с id=1 или slug=engine не занят другим проектом."}},{"type":"code","content":{"ru":"SELECT id FROM clients WHERE id = 2;\nSELECT id, client_id, slug, deleted_at\nFROM api_documentations\nWHERE id = 1 OR slug = ''engine'';"},"language":"sql"},{"type":"text","content":{"ru":"Для первой установки второй запрос должен вернуть пустой набор. Для обновления ожидается одна запись с id=1, client_id=2, slug=engine. Если значения отличаются, остановитесь и согласуйте идентификаторы во всех файлах набора."}},{"type":"important","content":{"ru":"Повторная загрузка обновляет разделы по slug, заменяет вручную отредактированные тексты этих разделов и публикует документ, в том числе ранее скрытый или помеченный удалённым. Отдельные разделы с другими slug остаются в базе."}},{"type":"text","content":{"ru":"Из корня проекта передайте файлы одному клиенту MariaDB по имени, начиная с 00-engine.sql. Завершающий 99-navigation.sql связывает разделы по фактическим ID. Замените имя базы и пользователя своими."}},{"type":"code","content":{"ru":"cat docs/api-engine/*.sql | mariadb --default-character-set=utf8mb4 -u aizberg_user -p aizberg"},"language":"bash"},{"type":"text","content":{"ru":"Каждый файл фиксирует изменения отдельно. При ошибке остановите импорт, устраните причину и повторите загрузку. Не используйте --force. После полного импорта проверьте структуру и публикацию."}},{"type":"code","content":{"ru":"SELECT level, COUNT(*) AS sections, COUNT(http_method) AS methods\nFROM api_documentation_sections\nWHERE api_documentation_id = 1\nGROUP BY level ORDER BY level;"},"language":"sql"},{"type":"text","content":{"ru":"В исходном наборе 401 карточка методов на третьем уровне, включая стартовую страницу и каптчу. Если добавляли свои методы, число может быть больше. Проверьте дерево по GET /api/api-documentations/engine?locale=ru и поиск по названию параметра."}},{"type":"code","content":{"ru":"curl -fsS -G -H ''Accept: application/json'' \\\n  --data-urlencode ''q=total_products_cost'' --data-urlencode ''locale=ru'' \\\n  \"$API_BASE/api/api-documentations/engine/search\""},"language":"bash"}]',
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
