-- Engine / Forms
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
    @engine_id, @modules, 2, 240, 'module-forms',
    '{"ru":"Forms"}',
    '[{"type":"text","content":{"ru":"Принимает публичную форму обратной связи, проверяет каптчу и отправляет сообщение на адреса из настроек магазина."}},{"type":"card","content":{"ru":"Покажите каптчу, сохраните сессию и отправьте имя, email, сообщение и код. При ошибке каптчи обновите изображение перед новой попыткой."},"variant":"accent","title":{"ru":"Как использовать"}},{"type":"text","content":{"ru":"[Исходный код и маршруты модуля](https://github.com/robotovnet/Aizberg/tree/main/app/src/Modules/Forms)"}}]',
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

SET @module = (SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-forms');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, @module, 3, 10, 'forms-post-forms-feedback',
    '{"ru":"Отправить обращение менеджеру"}',
    '[{"type":"text","content":{"ru":"Проверяет данные формы и передаёт обращение менеджеру. Загрузите каптчу в той же сессии. После успеха отключите повторную отправку формы."}},{"type":"text","content":{"ru":"Вход не требуется."}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поля JSON"}},{"key":"c1","title":{"ru":"Тип (* обязательно)"}},{"key":"c2","title":{"ru":"Что передать"}}],"rows":[{"cells":{"c0":{"ru":"name"},"c1":{"ru":"строка *"},"c2":{"ru":"Имя отправителя. До 255 символов."}}},{"cells":{"c0":{"ru":"email"},"c1":{"ru":"строка *"},"c2":{"ru":"Адрес электронной почты. До 255 символов."}}},{"cells":{"c0":{"ru":"phone"},"c1":{"ru":"строка / null"},"c2":{"ru":"Телефон для обратной связи. До 50 символов."}}},{"cells":{"c0":{"ru":"message"},"c1":{"ru":"строка *"},"c2":{"ru":"Текст обращения. До 5000 символов."}}},{"cells":{"c0":{"ru":"captcha"},"c1":{"ru":"строка *"},"c2":{"ru":"Код с /captcha/image. Используйте ту же сессию, в которой загрузили картинку."}}}]},{"type":"code","content":{"ru":"curl -sS -X POST \\\n  -b \"$JAR\" -c \"$JAR\" \\\n  -H ''Accept: application/json'' \\\n  -H ''X-Requested-With: XMLHttpRequest'' \\\n  -H \"X-XSRF-TOKEN: $(xsrf_token)\" \\\n  -H ''Content-Type: application/json'' \\\n  --data-raw ''{\n  \"name\": \"Иван\",\n  \"email\": \"user@example.test\",\n  \"message\": \"Подскажите, когда можно забрать заказ?\",\n  \"captcha\": \"A7B2\"\n}'' \\\n  \"$API_BASE/forms/feedback\""},"language":"bash"},{"type":"text","content":{"ru":"**Успешный ответ · HTTP 200**"}},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле"}},{"key":"c1","title":{"ru":"Тип"}},{"key":"c2","title":{"ru":"Что означает"}},{"key":"c3","title":{"ru":"Возможные значения"}}],"rows":[{"cells":{"c0":{"ru":"result"},"c1":{"ru":"строка"},"c2":{"ru":"Результат обработки формы."},"c3":{"ru":"success — обращение принято"}}}]},{"type":"table","columns":[{"key":"c0","title":{"ru":"Поле ошибки"}},{"key":"c1","title":{"ru":"HTTP"}},{"key":"c2","title":{"ru":"Тип"}},{"key":"c3","title":{"ru":"Что означает"}}],"rows":[{"cells":{"c0":{"ru":"message"},"c1":{"ru":"419, 422"},"c2":{"ru":"строка"},"c3":{"ru":"Пояснение причины отказа. Для обработки используйте HTTP-код. При 422 проверьте также errors."}}},{"cells":{"c0":{"ru":"errors"},"c1":{"ru":"422"},"c2":{"ru":"словарь"},"c3":{"ru":"Сообщения проверки по полям запроса. Для вложенных полей ключ может содержать точки, например products.0.quantity."}}},{"cells":{"c0":{"ru":"errors[\"имя поля\"]"},"c1":{"ru":"422"},"c2":{"ru":"массив строк"},"c3":{"ru":"Сообщения проверки для конкретного поля. Ключ может содержать индекс элемента массива."}}}]},{"type":"text","content":{"ru":"[Обработчик в исходном коде](https://github.com/robotovnet/Aizberg/blob/main/app/src/Modules/Forms/Http/Controllers/FormController.php#L33)"}}]',
    'POST', '/forms/feedback', 'application/json',
    '{"type":"object","required":["name","email","message","captcha"],"properties":{"name":{"type":"string","maxLength":255,"description":"Имя отправителя. До 255 символов."},"email":{"type":"string","format":"email","maxLength":255,"description":"Адрес электронной почты. До 255 символов."},"phone":{"type":"string","nullable":true,"maxLength":50,"description":"Телефон для обратной связи. До 50 символов."},"message":{"type":"string","maxLength":5000,"description":"Текст обращения. До 5000 символов."},"captcha":{"type":"string","description":"Код с /captcha/image. Используйте ту же сессию, в которой загрузили картинку."}}}',
    '[{"name":"Accept","required":false,"type":"string","description":{"ru":"Запрашивает ошибки в формате JSON. Файлы и HTML сохраняют свой формат."},"example":"application/json"},{"name":"X-Requested-With","required":true,"type":"string","description":{"ru":"Передайте XMLHttpRequest. Без этого значения сервер возвращает 405 с пустым телом."},"example":"XMLHttpRequest"},{"name":"X-XSRF-TOKEN","required":true,"type":"string","description":{"ru":"В production передайте URL-декодированное значение cookie XSRF-TOKEN этой сессии. Альтернатива — X-CSRF-TOKEN с исходным токеном."},"example":"<значение XSRF-TOKEN после URL-декодирования>"},{"name":"Content-Type","required":true,"type":"string","description":{"ru":"Укажите этот тип при отправке JSON."},"example":"application/json"}]',
    '[]',
    '{"name":"Иван","email":"user@example.test","message":"Подскажите, когда можно забрать заказ?","captcha":"A7B2"}',
    '[{"status_code":"200","name":{"ru":"Успешный ответ"},"description":{"ru":"Значение success в result подтверждает обработку формы."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"result":{"type":"string","description":"Результат обработки формы. success означает, что сервер принял обращение.","enum":["success"]}},"description":"Значение success в result подтверждает обработку формы."},"example":{"result":"success"}},{"status_code":"405","name":{"ru":"Требуется AJAX"},"description":{"ru":"Отсутствует X-Requested-With: XMLHttpRequest. Ответ без тела."},"type":"empty"},{"status_code":"419","name":{"ru":"Ошибка CSRF"},"description":{"ru":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Причина отказа при проверке сессии или CSRF-токена."}},"description":"Обновите cookie через GET /countries/all и возьмите X-XSRF-TOKEN из той же сессии."},"example":{"message":"CSRF token mismatch."}},{"status_code":"422","name":{"ru":"Ошибка проверки данных"},"description":{"ru":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."},"type":"object","content_type":"application/json","schema":{"type":"object","properties":{"message":{"type":"string","description":"Общее сообщение о проверке данных. Подробности по полям могут находиться в errors."},"errors":{"type":"object","additionalProperties":{"type":"array","items":{"type":"string","description":"Одно сообщение проверки для этого поля."},"description":"Сообщения проверки для конкретного поля. Ключ может содержать индекс элемента массива."},"description":"Сообщения проверки по полям запроса. Для вложенных полей ключ может содержать точки, например products.0.quantity."}},"description":"Проверьте errors. Ключ указывает на поле, значение содержит сообщения об ошибках."}}]',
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
