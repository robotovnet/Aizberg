-- Engine / Возможности Aizberg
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
    @engine_id, NULL, 1, 10, 'overview',
    '{"ru":"Возможности Aizberg"}',
    '[{"type":"text","content":{"ru":"Aizberg — открытый бэкенд интернет-магазина на Laravel 8 и PHP 8.2. Один экземпляр обслуживает несколько магазинов и городов. Для сотрудников есть отдельная [админ-панель Aizberg](https://github.com/robotovnet/Aizberg-front). Исходный код движка распространяется по GPL-3.0 и доступен в [репозитории Aizberg](https://github.com/robotovnet/Aizberg)."}},{"type":"table","columns":[{"key":"a","title":{"ru":"Задача"}},{"key":"b","title":{"ru":"С чего начать"}}],"rows":[{"cells":{"a":{"ru":"Подготовить каталог"},"b":{"ru":"Создайте страну и город, магазин, типы цен, бренд и группу характеристик. Назначьте раздел и цены товару в Catalog."}}},{"cells":{"a":{"ru":"Принять заказ"},"b":{"ru":"TransportCompany задаёт доставку и способы оплаты. Order принимает идентификаторы клиента, магазина, города и массив позиций."}}},{"cells":{"a":{"ru":"Опубликовать контент"},"b":{"ru":"Material обслуживает страницы магазина. Blogs, Showcase и RealProjects публикуют статьи и примеры сайтов."}}},{"cells":{"a":{"ru":"Расширить систему"},"b":{"ru":"MarketplaceModules ведёт карточки расширений. Установку серверного кода выполняет администратор экземпляра."}}},{"cells":{"a":{"ru":"Подключить клиента"},"b":{"ru":"В карточке метода смотрите полный путь, права, поля и ответы. Поиск по документу принимает название модуля или фрагмент URL."}}}]},{"type":"card","content":{"ru":"Прочитайте опубликованную документацию Engine. В ответе поле sections содержит корневые разделы, а children — вложенные. Для поиска добавьте /search?q=каталог&locale=ru к пути документа."},"title":{"ru":"Первый запрос"},"variant":"accent"},{"type":"variable","name":"API_BASE","description":{"ru":"Схема, домен API и при необходимости порт вашего сервера, без завершающего слеша."}},{"type":"code","content":{"ru":"export API_BASE=https://api.example.test\ncurl -fsS -H \"Accept: application/json\" \"$API_BASE/api/api-documentations/engine?locale=ru\""},"language":"bash"}]',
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
