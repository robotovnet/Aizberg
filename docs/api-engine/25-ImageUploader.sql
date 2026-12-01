-- Engine / ImageUploader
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
    @engine_id, @modules, 2, 250, 'module-imageuploader',
    '{"ru":"ImageUploader"}',
    '[{"type":"text","content":{"ru":"Хранит оригиналы изображений и миниатюры, группирует файлы по категориям и выдаёт публичные URL."}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/ImageUploader)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-imageuploader');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'imageuploader-get-image-uploader',
    '{"ru":"Изображение · Список"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для ImageUpload."}},{"type":"code","content":{"ru":"GET /image-uploader?page=1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L56)"}}]',
    'GET', '/image-uploader', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"page","required":false,"type":"integer","description":{"ru":"Номер страницы, начиная с 1. По умолчанию 1."},"location":"query"},{"name":"category","required":false,"type":"string","description":{"ru":"Название категории для фильтрации."},"location":"query"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Страница изображений и метаданные пагинации."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"}}}},"meta":{"type":"object","properties":{"current_page":{"type":"integer"},"per_page":{"type":"integer"},"total":{"type":"integer"},"last_page":{"type":"integer"}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 20, 'imageuploader-get-image-uploader-categories',
    '{"ru":"Получить категории изображений"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для ImageUpload."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L97)"}}]',
    'GET', '/image-uploader/categories', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Названия категорий."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"array","items":{"type":"string"}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 30, 'imageuploader-post-image-uploader',
    '{"ru":"Загрузить одно или несколько изображений"}',
    '[{"type":"text","content":{"ru":"Передайте category и либо image, либо images[]. При одном файле, в том числе в массиве, обязательно title. При нескольких названия берутся из имён файлов. Лимит каждого изображения — 8192 КиБ."}},{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ImageUpload."}},{"type":"text","content":{"ru":"В примере тела значения файлов обозначают вложения. Отправляйте содержимое файла в соответствующей части формы."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L21)"}}]',
    'POST', '/image-uploader', 'multipart/form-data',
    '{"type":"object","properties":{"title":{"type":"string","nullable":true,"maxLength":255,"description":"nullable|string|max:255"},"category":{"type":"string","maxLength":255,"description":"required|string|max:255"},"image":{"type":"string","format":"binary","nullable":true,"description":"nullable|file|image|max:8192"},"images":{"type":"array","items":{"type":"string","format":"binary","description":"file|image|max:8192"},"nullable":true,"description":"nullable|array"}},"required":["category"],"oneOf":[{"required":["image","title"]},{"required":["images"]}]}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[]',
    '{"category":"Каталог","title":"Обложка","image":"<файл>"}',
    '[{"status_code":"201","name":{"ru":"Запись создана"},"description":{"ru":"Загружен один файл."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"}}}}}},{"status_code":"201","name":{"ru":"Запись создана"},"description":{"ru":"Загружено несколько файлов."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"array","items":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"}}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}},{"status_code":"500","name":{"ru":"Ошибка сервера"},"description":{"ru":"Не удалось определить размер или обработать изображение."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 40, 'imageuploader-get-image-uploader-image',
    '{"ru":"Получить изображение по идентификатору"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется view для ImageUpload."}},{"type":"code","content":{"ru":"GET /image-uploader/1 HTTP/1.1"},"language":"http"},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L75)"}}]',
    'GET', '/image-uploader/{image}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}}]',
    '[{"name":"image","required":true,"type":"integer","description":{"ru":"Идентификатор загруженного изображения."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Изображение и время создания и обновления."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"},"created_at":{"type":"string"},"updated_at":{"type":"string"}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 50, 'imageuploader-put-image-uploader-image',
    '{"ru":"Изображение · Изменение"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ImageUpload."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L82)"}}]',
    'PUT', '/image-uploader/{image}', 'application/json',
    '{"type":"object","required":["title","category"],"properties":{"title":{"type":"string","maxLength":255,"description":"required|string|max:255"},"category":{"type":"string","maxLength":255,"description":"required|string|max:255"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"image","required":true,"type":"integer","description":{"ru":"Идентификатор загруженного изображения."},"location":"path"}]',
    '{"title":"Пример","category":"Пример"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Изображение и время создания и обновления."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"},"created_at":{"type":"string"},"updated_at":{"type":"string"}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 60, 'imageuploader-patch-image-uploader-image',
    '{"ru":"Изображение · Изменение"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ImageUpload."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L82)"}}]',
    'PATCH', '/image-uploader/{image}', 'application/json',
    '{"type":"object","required":["title","category"],"properties":{"title":{"type":"string","maxLength":255,"description":"required|string|max:255"},"category":{"type":"string","maxLength":255,"description":"required|string|max:255"}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"image","required":true,"type":"integer","description":{"ru":"Идентификатор загруженного изображения."},"location":"path"}]',
    '{"title":"Пример","category":"Пример"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Изображение и время создания и обновления."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"data":{"type":"object","properties":{"id":{"type":"integer"},"title":{"type":"string"},"category":{"type":"string"},"original_url":{"type":"string"},"micro_url":{"type":"string"},"created_at":{"type":"string"},"updated_at":{"type":"string"}}}}}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Нарушены правила полей запроса."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string"}}}}}}]',
    CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
),
(
    @engine_id, @module, 3, 70, 'imageuploader-delete-image-uploader-image',
    '{"ru":"Изображение · Удалить запись"}',
    '[{"type":"text","content":{"ru":"Сессия сотрудника. Проверяется management для ImageUpload."}},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/ImageUploader/Http/Controllers/ImageUploaderController.php#L104)"}}]',
    'DELETE', '/image-uploader/{image}', NULL,
    NULL,
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Для получения ошибок в JSON."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Маршрут принимает AJAX-запросы."},"example":"XMLHttpRequest"},{"name":"Cookie","required":true,"type":"string","description":{"ru":"Сессионная cookie, полученная при входе. Имя задаёт config/session.php."}},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте декодированное значение cookie XSRF-TOKEN или заголовок X-CSRF-TOKEN."}}]',
    '[{"name":"image","required":true,"type":"integer","description":{"ru":"Идентификатор загруженного изображения."},"location":"path"}]',
    NULL,
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Операция выполнена."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"status":{"type":"string"}}},"example":{"status":"ok"}},{"status_code":"401","name":{"ru":"Нужна авторизация"},"description":{"ru":"Указанный guard не смог авторизовать запрос."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"Unauthenticated."}},{"status_code":"403","name":{"ru":"Недостаточно прав"},"description":{"ru":"Политика запрещает действие."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"This action is unauthorized."}},{"status_code":"404","name":{"ru":"Ресурс не найден"},"description":{"ru":"Запись маршрута не найдена либо сегмент URL не соответствует шаблону."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"CSRF-токен не соответствует сессии или отсутствует."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string"}}},"example":{"message":"CSRF token mismatch."}}]',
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
