-- Engine / Возможности Aizberg
-- MariaDB. Импортируйте файлы по имени в выбранную базу Aizberg.
SET NAMES utf8mb4;
SET @engine_saved_mode = @@SESSION.sql_mode;
SET SESSION sql_mode = CONCAT_WS(',', NULLIF(@engine_saved_mode, ''), 'NO_BACKSLASH_ESCAPES');
START TRANSACTION;
SET @engine_id = (SELECT id FROM api_documentations WHERE id = 1 AND client_id = 2 AND BINARY slug = 'engine' AND deleted_at IS NULL FOR UPDATE);

SET @overview_blocks = '[{"type":"text","content":{"ru":"Aizberg Engine API связывает интернет-магазин и [панель управления](https://github.com/robotovnet/Aizberg-front) с сервером. Один сервер обслуживает несколько магазинов и городов. За товары отвечает Catalog, за покупателей — Client, за продажи — Order. Код на Laravel 8 и PHP 8.2 доступен в [репозитории Aizberg](https://github.com/robotovnet/Aizberg) по лицензии GPL-3.0."}},{"type":"card","content":{"ru":"Если сервер уже запущен, подставьте его адрес в команду ниже. Откроется список опубликованных документов. Для просмотра этого справочника найдите в items запись со slug engine. Вход не требуется."},"variant":"accent","title":{"ru":"Первый запрос"}},{"type":"code","content":{"ru":"API_BASE=''https://api.example.test''\ncurl -sS -H ''Accept: application/json'' \"$API_BASE/api/api-documentations?locale=ru&page=1\""},"language":"bash"},{"type":"text","content":{"ru":"Для входа и работы с примерами перейдите в раздел подключения к API. В справочнике ищите модуль по задаче, метод — по пути, параметр — по имени. Например, поиск по total_products_cost покажет, где передавать стоимость товаров."}},{"type":"card","variant":"default","title":{"ru":"Возможности движка"},"content":{"ru":"- **Каталог.** Товары, разделы, бренды, характеристики, фильтры и поиск, фотографии, цены, остатки, похожие и сопутствующие товары: [Catalog](section:{module-catalog}), [PriceType](section:{module-pricetype}), [Currency](section:{module-currency}), [MatrixType](section:{module-matrixtype}).\n- **Продажи.** Заказы с доставкой и оплатой, заказ в один клик, бонусная программа с уровнями накопления: [Order](section:{module-order}), [OrderOneClick](section:{module-orderoneclick}), [BonusProgram](section:{module-bonusprogram}).\n- **Магазины и города.** Витрины на поддоменах с общим API, страны, города и часовые пояса, перевозчики, тарифы доставки, способы оплаты и наценки, сервисные центры: [Shop](section:{module-shop}), [Country](section:{module-country}), [City](section:{module-city}), [Timezone](section:{module-timezone}), [TransportCompany](section:{module-transportcompany}), [ServiceCenter](section:{module-servicecenter}).\n- **Покупатели и персонал.** Регистрация, профиль и сессии покупателя, типы клиентов, сотрудники, группы и права доступа, меню панели управления: [Client](section:{module-client}), [ClientType](section:{module-clienttype}), [Staff](section:{module-staff}), [DashboardMenu](section:{module-dashboardmenu}).\n- **Контент и сообщество.** Тексты шаблонов и страницы магазина, блоги с комментариями, вопросы о товарах, витрина сайтов и примеры проектов: [Material](section:{module-material}), [Blogs](section:{module-blogs}), [Qa](section:{module-qa}), [Showcase](section:{module-showcase}), [RealProjects](section:{module-realprojects}).\n- **Маркетинг.** YML-выгрузки для торговых площадок, статистика поисковых фраз Яндекс Вордстат, розыгрыши, формы обратной связи с каптчей: [Ad](section:{module-ad}), [YandexWordstat](section:{module-yandexwordstat}), [Lottery](section:{module-lottery}), [Forms](section:{module-forms}), [FormValidation](section:{module-formvalidation}).\n- **Уведомления.** Email через Mailgun, Yandex Cloud Postbox и RuSender; SMS через ProntoSMS: [Email](section:{module-email}), [Sms](section:{module-sms}).\n- **Расширения.** Маркетплейс модулей: карточки, версии, отзывы и покупки. Серверный код расширений устанавливает администратор экземпляра: [MarketplaceModules](section:{module-marketplacemodules}).\n- **Служебное.** Настройки движка, языки, телефонные маски, загрузка изображений с миниатюрами, конструктор документации API: [Settings](section:{module-settings}), [Language](section:{module-language}), [Mask](section:{module-mask}), [ImageUploader](section:{module-imageuploader}), [ApiDocumentation](section:{module-apidocumentation})."}}]';

-- Названия модулей в карточке — ссылки на разделы справочника (section:id).
-- Подставляем id по slug; если раздел ещё не создан, название остаётся обычным текстом.
SET @overview_blocks = REPLACE(@overview_blocks, '{module-catalog}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-catalog'), '{module-catalog}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-pricetype}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-pricetype'), '{module-pricetype}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-currency}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-currency'), '{module-currency}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-matrixtype}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-matrixtype'), '{module-matrixtype}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-order}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-order'), '{module-order}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-orderoneclick}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-orderoneclick'), '{module-orderoneclick}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-bonusprogram}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-bonusprogram'), '{module-bonusprogram}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-shop}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-shop'), '{module-shop}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-country}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-country'), '{module-country}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-city}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-city'), '{module-city}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-timezone}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-timezone'), '{module-timezone}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-transportcompany}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-transportcompany'), '{module-transportcompany}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-servicecenter}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-servicecenter'), '{module-servicecenter}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-client}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-client'), '{module-client}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-clienttype}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-clienttype'), '{module-clienttype}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-staff}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-staff'), '{module-staff}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-dashboardmenu}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-dashboardmenu'), '{module-dashboardmenu}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-material}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-material'), '{module-material}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-blogs}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-blogs'), '{module-blogs}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-qa}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-qa'), '{module-qa}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-showcase}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-showcase'), '{module-showcase}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-realprojects}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-realprojects'), '{module-realprojects}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-ad}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-ad'), '{module-ad}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-yandexwordstat}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-yandexwordstat'), '{module-yandexwordstat}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-lottery}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-lottery'), '{module-lottery}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-forms}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-forms'), '{module-forms}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-formvalidation}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-formvalidation'), '{module-formvalidation}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-email}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-email'), '{module-email}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-sms}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-sms'), '{module-sms}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-marketplacemodules}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-marketplacemodules'), '{module-marketplacemodules}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-settings}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-settings'), '{module-settings}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-language}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-language'), '{module-language}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-mask}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-mask'), '{module-mask}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-imageuploader}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-imageuploader'), '{module-imageuploader}'));
SET @overview_blocks = REPLACE(@overview_blocks, '{module-apidocumentation}', IFNULL((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'module-apidocumentation'), '{module-apidocumentation}'));
SET @overview_blocks = REGEXP_REPLACE(@overview_blocks, '\[([^\]]+)\]\(section:\{[^}]+\}\)', '\1');

INSERT INTO api_documentation_sections
    (api_documentation_id, parent_id, level, position, slug, title, description_blocks, http_method, endpoint_url, request_body_content_type, request_body_schema, request_headers, request_parameters, request_example, responses, created_at, updated_at)
VALUES
(
    @engine_id, NULL, 1, 10, 'overview',
    '{"ru":"Возможности Aizberg"}',
    @overview_blocks,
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

-- Ссылки на разделы руководства добавляем, только когда все пять разделов уже созданы.
-- При первом импорте их создадут файлы 02–05, а ссылки добавит 99-navigation.sql;
-- при повторном импорте только этого файла ссылки сохраняются сразу.
SET @engine_guides = (SELECT COUNT(*) FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug IN ('installation', 'http', 'modules', 'developers', 'operations'));
UPDATE api_documentation_sections
SET description_blocks = JSON_MERGE_PRESERVE(
    @overview_blocks,
    JSON_ARRAY(
        JSON_OBJECT('type','section_link','section_id',CAST((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'installation') AS UNSIGNED),'label',JSON_OBJECT('ru','Развернуть сервер')),
        JSON_OBJECT('type','section_link','section_id',CAST((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'http') AS UNSIGNED),'label',JSON_OBJECT('ru','Подключиться к API')),
        JSON_OBJECT('type','section_link','section_id',CAST((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'modules') AS UNSIGNED),'label',JSON_OBJECT('ru','Выбрать модуль')),
        JSON_OBJECT('type','section_link','section_id',CAST((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'developers') AS UNSIGNED),'label',JSON_OBJECT('ru','Разработать расширение')),
        JSON_OBJECT('type','section_link','section_id',CAST((SELECT id FROM api_documentation_sections WHERE api_documentation_id = @engine_id AND slug = 'operations') AS UNSIGNED),'label',JSON_OBJECT('ru','Обслуживание системы'))
    )
), updated_at = CURRENT_TIMESTAMP
WHERE api_documentation_id = @engine_id AND slug = 'overview' AND @engine_guides = 5;

COMMIT;
SET SESSION sql_mode = @engine_saved_mode;
