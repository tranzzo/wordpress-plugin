## Платіжний модуль сервісу TRANZZO для CMS WordPress + WooCommerce

### Установка
1. Перший метод - установка через FTP клієнт:
    1. Завантажити папку плагіна **tranzzo_gateway** на сервер сайту до папки **[корінь сайту]/wp-content/plugins**
    2. Зайти до розділу меню **"Плагіни"** -> **"Встановлені"**, знайти у списку плагін **"Платіжний шлюз"** та натиснути **"Активувати".**
2. Другий спосіб - встановлення через адмін. панель WordPress.
    1. Завантажити папку **tranzzo_gateway** з репозиторію GitHub
    2. Заархівувати папку **tranzzo_gateway** в форматі .zip
    3. Перейти в адмін. панель WordPress в розділ **"Плагіни"** -> натиснути **"Додати новий"** та натиснути **"Завантажити плагін"**
    -> далі потрібно обрати створений архів **tranzzo_gateway.zip**
    4. Після установки, в розділі **"Плагіни"** -> **"Встановлені"**, знайдіть та активуйте плагін **"Платіжний шлюз"**.
### Налаштування
1. Отримайте ключі авторизації та ідентифікації сервісу TRANZZO (**POS_ID, API_KEY, API_SECRET, ENDPOINTS_KEY**). 
Це можна зробити у [мерчант-порталі](https://space.tranzzo.com/)
2. Відкрити сторінку налаштувань WooCommerce, перейти у вкладку **"Платежі"** та натиснути **"TRANZZO"**.
3. Заповнити всі поля налаштувань платіжного шлюзу **"TRANZZO"**.
    - **Увімкнено / Вимкнено** - Увімкнути/вимкнути платіжний шлюз із доступних методів оплати
    - **Тестовий режим** - Увімкнути/вимкнути тестовий режим, при якому всі транзакції відбуваються у тестовій валюті **"XTS"**
    та не списуються реальні кошти. 
    (Якщо в налаштуваннях платіжного методу увімкнено тестовий режим, мінімальна допустима сума платежу повина бути 1XTS / максимальна 2XTS)
    - **Опис** - Опис, який відображається в процесі вибору форми оплати
    - **Холдування коштів** -  Увімкнути/вимкнути метод двостадійної оплати. Це платіжний процес, що передбачає тимчасове 
    резервування (холдування) коштів клієнта на банківському рахунку для подальшого проведення платежу.

### Локальне середовище для розробки (Docker Compose)
Плагін не потребує збірки: папка **tranzzo_gateway** і є плагіном. Для розробки та тестування в репозиторії є
`docker-compose.yml`, який піднімає WordPress 7.1 (PHP 8.3) + WooCommerce + MariaDB і підключає папку **tranzzo_gateway**
напряму, тож зміни в коді видно одразу, без перезапуску.

1. Потрібен Docker з Docker Compose v2.
2. Скопіюйте `.env.example` у `.env` та задайте `WP_ADMIN_PASSWORD` (файл `.env` не комітиться).
3. Запустіть:
    ```bash
    docker compose up -d
    docker compose logs -f setup
    ```
    Сервіс `setup` встановлює WordPress і WooCommerce, активує плагін, встановлює валюту магазину (`WC_CURRENCY`, за замовчуванням UAH)
    та створює тестовий товар **"Test ticket"** за 350. Його можна запускати повторно: `docker compose up setup`.
4. Сайт: http://localhost:8080 (порт — `WP_PORT`), адмін-панель: http://localhost:8080/wp-admin (користувач `WP_ADMIN_USER`, за замовчуванням `admin`).
5. Заповніть налаштування шлюзу **"TRANZZO"** (див. **Налаштування** вище) ключами тестового проєкту.

Що варто знати:
- Адреса API TRANZZO задана в коді: `$apiUrl` у `tranzzo_gateway/ApiService.php` (продакшн). Щоб відправляти запити на інший хост, змініть її локально і не комітьте.
- Увімкнено `WP_DEBUG`: лог плагіна пишеться в `tranzzo_gateway/info.log`, лог WordPress — у `wp-content/debug.log` у контейнері `wordpress`.
  На Linux папка `tranzzo_gateway` має бути доступна на запис користувачу `www-data` (uid 33), інакше лог плагіна не запишеться.
- Щоб отримувати вебхуки (`server_url`), сайт має бути доступний ззовні: запустіть тунель на порт `WP_PORT`, вкажіть його адресу в `WP_URL` у `.env` і виконайте `docker compose up setup`.
- Скинути все (БД і файли WordPress): `docker compose down -v`.

 [![Текст описания](https://docs.tranzzo.com/img/logo.svg)](https://docs.tranzzo.com/uk/docs/getting-started/integration-checklist/)
 
## Payment module for TRANZZO service for CMS WordPress + WooCommerce

### Installation
1. **First method** - installation via FTP client:
    1. Download the plugin folder **tranzzo_gateway** to the server of your website into the folder **[root of the website]/wp-content/plugins**.
    2. Go to the "Plugins" -> "Installed" section in the menu, find the plugin "Payment Gateway" in the list, and click "Activate".
2. **Second method** - installation via WordPress admin panel:
    1. Download the folder **tranzzo_gateway** from the GitHub repository.
    2. Archive the folder **tranzzo_gateway** in .zip format.
    3. Go to the WordPress admin panel in the **"Plugins"** section -> click **"Add new"** and then **"Upload plugin"** -> then choose the created archive **tranzzo_gateway.zip**.
    4. After installation, in the **"Plugins"** -> **"Installed"** section, find and activate the **"Payment Gateway"** plugin.

### Configuration
1. Get the authentication and identification keys for the TRANZZO service (**POS_ID, API_KEY, API_SECRET, ENDPOINTS_KEY**).
You can do so in the [merchant portal](https://space.tranzzo.com/login)
2. Open the WooCommerce settings page, go to the **"Payments"** tab, and click **"TRANZZO"**.
3. Fill in all the settings fields of the **"TRANZZO"** payment gateway:
    - **Enabled / Disabled** - Enable/disable the payment gateway from the available payment methods.
    - **Test mode** - Enable/disable the test mode, where all transactions occur in the test currency **"XTS"** and no real funds are deducted. 
    (If the test mode is enabled in the payment method settings, the minimum allowable payment amount must be 1XTS / maximum 2XTS)
    - **Description** - Description displayed during the payment method selection process.
    - **Payment with preauthorization** - Enable/disable the two-step payment method. This is a payment process that involves temporarily reserving (holding) the customer's funds in a bank account for further payment processing.

### Local development environment (Docker Compose)
The plugin has no build step: the **tranzzo_gateway** folder is the plugin. For development and testing, the repository has a
`docker-compose.yml` that starts WordPress 7.1 (PHP 8.3) + WooCommerce + MariaDB and mounts the **tranzzo_gateway** folder
directly, so code changes apply immediately, without a restart.

1. You need Docker with Docker Compose v2.
2. Copy `.env.example` to `.env` and set `WP_ADMIN_PASSWORD` (`.env` is not committed).
3. Run:
    ```bash
    docker compose up -d
    docker compose logs -f setup
    ```
    The `setup` service installs WordPress and WooCommerce, activates the plugin, sets the store currency (`WC_CURRENCY`, UAH by default)
    and creates a test product **"Test ticket"** priced 350. It is safe to run again: `docker compose up setup`.
4. Site: http://localhost:8080 (port: `WP_PORT`), admin panel: http://localhost:8080/wp-admin (user `WP_ADMIN_USER`, `admin` by default).
5. Fill in the **"TRANZZO"** gateway settings (see **Configuration** above) with the keys of a test project.

Good to know:
- The TRANZZO API URL is set in code: `$apiUrl` in `tranzzo_gateway/ApiService.php` (production). To send requests to another host, change it locally and do not commit it.
- `WP_DEBUG` is on: the plugin log goes to `tranzzo_gateway/info.log`, the WordPress log to `wp-content/debug.log` in the `wordpress` container.
  On Linux, the `tranzzo_gateway` folder must be writable by `www-data` (uid 33), otherwise the plugin log is not written.
- To receive webhooks (`server_url`), the site must be reachable from outside: start a tunnel to port `WP_PORT`, put its URL into `WP_URL` in `.env` and run `docker compose up setup`.
- Reset everything (database and WordPress files): `docker compose down -v`.

 [![Текст описания](https://docs.tranzzo.com/img/logo.svg)](https://docs.tranzzo.com/docs/getting-started/integration-checklist/)
 
