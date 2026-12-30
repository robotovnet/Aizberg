-- Engine / Установка на свой сервер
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
    @engine_id, NULL, 1, 20, 'installation',
    '{"ru":"Установка на свой сервер"}',
    '[{"type":"text","content":{"ru":"Для новой установки нужны Linux, Git, Docker Engine с Compose v2 и домен API с записью DNS на сервер. Ниже проект размещается в /srv/Aizberg. Если проект уже развёрнут, сохраните существующие файлы .env и ключ APP_KEY."}},{"type":"code","content":{"ru":"git clone https://github.com/robotovnet/Aizberg.git /srv/Aizberg\ncd /srv/Aizberg\ncp .env.example .env\ncp app/src/.env.example app/src/.env"},"language":"bash"},{"type":"text","content":{"ru":"Заполните оба файла окружения до первого запуска контейнеров. Используйте разные пароли для пользователя приложения и администратора базы."}},{"type":"table","columns":[{"key":"a","title":{"ru":"Где"}},{"key":"b","title":{"ru":"Что задать"}}],"rows":[{"cells":{"a":{"ru":".env"},"b":{"ru":"APP_URL, APP_ENV, APP_DEBUG, API_HOST, WEBSERVER_HOST, SHOP_HOSTS и SESSION_DOMAIN. Сопоставьте домены с DNS и доступными портами."}}},{"cells":{"a":{"ru":".env"},"b":{"ru":"DB_DATABASE, DB_USERNAME, DB_PASSWORD, DB_ROOT_PASSWORD. HOST_USER_ID и HOST_GROUP_ID должны иметь право записи в storage, bootstrap/cache и каталоги журналов."}}},{"cells":{"a":{"ru":"app/src/.env"},"b":{"ru":"APP_KEY генерируется Artisan. Выберите драйверы очередей, кеша, сессий и почты. Переменные среды контейнера имеют приоритет."}}},{"cells":{"a":{"ru":"Интеграции"},"b":{"ru":"Для рассылок заполните переменные выбранного почтового провайдера и MAIL_FROM. Для SMS нужны PRONTOSMS_*, для Wordstat — XMLRIVER_*."}}}]},{"type":"text","content":{"ru":"Для отдельного сервера API исключите сервис cp и проксирующий к cp блок server на 8443 в services/configs/nginx/laravel_ssl.conf.template. Полная исходная конфигурация Compose предполагает наличие всех контекстов сборки."}},{"type":"important","content":{"ru":"В исходном шаблоне Nginx директивы TLS закомментированы. Для HTTPS настройте сертификаты и ключи в services/ssl, включите ssl на слушающем сокете и согласуйте внутренний порт с пробросом WEBSERVER_PORT_SSL (в Compose это 8444). Выключите APP_DEBUG в production. При BASIC_AUTH_ENABLED=RestrictedArea подготовьте .htpasswd."}},{"type":"code","content":{"ru":"docker compose config --quiet\ndocker compose up -d --build\ndocker run --rm -u \"$(id -u):$(id -g)\" -v \"$PWD/app/src:/app\" composer:2 install --ignore-platform-reqs --no-scripts\ndocker compose exec app php artisan package:discover\ndocker compose exec app php artisan key:generate\ndocker compose exec app php artisan migrate --force\ndocker compose exec app php artisan module:seed --force\ndocker compose exec sphinx indexer --config /opt/sphinx/conf/sphinx.conf --rotate --all"},"language":"bash"},{"type":"text","content":{"ru":"На чистой базе запустите сидеры один раз. В среде разработки сидер Staff создаёт тестового сотрудника root@aizberg.ru с паролем password. В production предусмотрите собственную учётную запись сотрудника и назначьте ей группу. Владелец документации — отдельная запись в clients."}},{"type":"code","content":{"ru":"API_BASE=''https://api.example.test''\ndocker compose ps\ndocker compose exec app php artisan module:list\ndocker compose exec app php artisan route:list --path=api/api-documentations\ncurl -fsS -H \"Accept: application/json\" \"$API_BASE/api/api-documentations\""},"language":"bash"},{"type":"card","content":{"ru":"Убедитесь, что приложение, сервер БД и веб-сервер запущены. При запросе списка документаций ожидается JSON с массивом items. Он может быть пустым до импорта. Чтобы загрузить справочник Engine, откройте раздел «Импорт документации»."},"variant":"accent","title":{"ru":"Проверка установки"}}]',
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
