-- Engine / Обслуживание и импорт документации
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
    @engine_id, NULL, 1, 60, 'operations',
    '{"ru":"Обслуживание и импорт документации"}',
    '[{"type":"text","content":{"ru":"В crontab репозитория приведены три задания: запуск Laravel Scheduler каждую минуту, перестроение индекса Sphinx каждые шесть часов и резервное копирование БД в 04:15 по времени сервера. Перед установкой расписания укажите свои пути, доступы и команду Docker Compose."}},{"type":"code","content":{"ru":"docker compose exec -T app php artisan schedule:run\ndocker compose exec -T sphinx indexer --config /opt/sphinx/conf/sphinx.conf --rotate --all\ndocker compose logs --tail=100 app webserver db"},"language":"bash"},{"type":"text","content":{"ru":"Копии БД сохраняются в services/backups/mysql. Файлы пользователей лежат в хранилище приложения, их нужно копировать отдельно. Журналы Laravel доступны в services/logs/laravel. После обновления сверьте список модулей и маршрутов, выполните миграции и проверьте критичные методы на тестовой базе."}},{"type":"card","content":{"ru":"После миграций подготовьте существующего клиента с id=2. Выполните SQL из docs/api-engine в порядке имён, начиная с 00-engine.sql. Идентификатор документа 1 и slug engine должны быть свободны или принадлежать этой же документации. Повторный импорт обновляет разделы по slug и сохраняет их идентификаторы."},"title":{"ru":"Загрузка Engine"},"variant":"accent"},{"type":"code","content":{"ru":"for file in docs/api-engine/*.sql; do\n  docker compose exec -T db sh -c ''exec mariadb --default-character-set=utf8mb4 -u\"$MYSQL_USER\" -p\"$MYSQL_PASSWORD\" \"$MYSQL_DATABASE\"'' < \"$file\" || exit 1\ndone\ncurl -fsS -H ''Accept: application/json'' \"$API_BASE/api/api-documentations/engine/search?q=order&locale=ru\""},"language":"bash"}]',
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
