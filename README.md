# Shopware 6 Docker Stack

[![Build Docker image](https://github.com/Tesyl-sro/shopware-stack/actions/workflows/docker-build.yml/badge.svg?branch=main)](https://github.com/Tesyl-sro/shopware-stack/actions/workflows/docker-build.yml)

The stack consists of:
 - PHP 8.4 (FPM) on Debian 13 (Trixie)
 - MariaDB 11.8.10 on Ubuntu 24.04
 - Caddy 2.11.9
 - Redis 8.12.2

The [compose](./docker-compose.yml) stack will take care of building a customized PHP container image with the necessary extensions.

- [x] Pre-configured Caddy server
  - [x] Dotfiles blocked (except `.well-known/`)
  - [x] HTTPS ready; easy to set up with a reverse proxy
- [x] Pre-configured MariaDB 11.8.10
  - [x] Secure access - inaccessible from outside, even the host itself
- [x] Pre-configured PHP 8.4 for Shopware
  - [x] Pre-installed modules: `mbstring`, `gd`, `intl`, `pdo_mysql`, `zip`, `exif`, `redis`, `zstd`
  - [x] Pre-configured and enabled opcache
  - [x] GD compiled with WebP, JPEG, PNG, AVIF and XPM support
  - [x] Increased memory limit to 512M
  - [x] Increased execution time limit to *3m*
- [x] Pre-configured background service runners for Shopware 6
  - `messenger:consume`
    - Runs as a separate container
    - Memory limit: *512MB*
  - `scheduled-task:run`
    - Runs as a separate container
    - Memory limit: *512MB*

All Docker images are version-locked to ensure maximum stability. Caddy, MariaDB and Redis are strictly locked and need to be manually updated in the Compose file. PHP is only locked to version 8.4, so minor updates are available automatically when rebuilding the image.

## Supported Shopware versions
| **Shopware version** |  **Supported**  |
|:--------------------:|:---------------:|
|       6.6.10.5       |       ✅       |
|        6.7.0.1       |       ✅       |
|        6.7.1.2       |       ✅       |
|        6.7.2.2       |       ✅       |
|        6.7.6.2       |       ✅       |
|        6.7.7.1       |       ✅       |
|        6.7.10.1      |       ✅       |
|        6.7.11.1      |       ✅       |
|        6.7.12.1      |       ✅       |
|        6.7.12.2      |       ✅       |
|        6.7.13.0      |       ✅       |
|        6.7.16.0      |       ✅       |
|        6.7.16.1      |       ✅       |
|        6.7.17.1      |       ✅       |

<details>
  <summary>Legend</summary>
  
  - ✅: Supported, tested
  - ❌: Unsupported, tested
  - ❓: Unknown, not tested
</details>

<details>
  <summary>Supported plugins</summary>
  
  The following plugins have been tested and are known to work with this stack:
  - **PayPal for Shopware 6** - *10.4.1*
  - **Shopware Language Pack** - *5.36.0*
  - **Tools** - *3.2.5*
  - **Migration Assistant** - *15.0.4*
  - **Stripe Payments for Shopware 6 App** - *1.4.4*
  - **Shopware Store** - *4.1.1*
  - **Shopware GMV Reporting** - *1.0.0*
  - **Custom JavaScript/CSS Manager for Shopware 6** - *5.0.3*
  - **Custom Template Manager** - *4.0.0*
  - **[[moori]] Foundation** - *1.7.59*

  Note that this does not mean that other plugins will not work, these are just the ones that have been tested.
</details>

## Getting started
Before you start, you may change the default database password in [the compose file](./docker-compose.yml). Do not attempt to create additional database users, you cannot grant permissions due to how restricted the database is. If you really want this, you'll need to at least temporarily open the MariaDB port on the container.

> ℹ️ If you are running on a slow system, you can also use pre-built images from the CI. You can find the latest images [here](https://github.com/Tesyl-sro/shopware-stack/pkgs/container/shopware-stack).
> 
> Simply replace the `build` section in the [compose](./docker-compose.yml) file with `image: ghcr.io/tesyl-sro/shopware-stack:latest` and run `docker compose pull` to download the latest image.

1. Install Docker using [these](https://docs.docker.com/engine/install/) instructions.
2. Download this repo as a zip to your server.
3. Extract the archive.
4. `cd` into the extracted folder.
    ```sh
    cd shopware-stack-main
    ```
5. Create a `site` directory:
    ```sh
    mkdir site
    ```
6. Change ownership of the `site` directory to the `www-data` user and group:
    ```sh
    chown -hR www-data:www-data site
    ```
7. Run the stack using Docker Compose, without `shopware_sched_task_runner` and `shopware_messenger_runner`.
    ```sh
    docker compose up caddy php-fpm database
    ```
    
    *You can add `-d` to run it in the background. Redis is started automatically, because `php-fpm` depends on it.*

    The latest Shopware installer will be automatically downloaded to `site/shopware-installer.phar.php` on the first run. If you want to use a specific version of Shopware, you can download the installer manually and place it in that location.
8. Complete the initial Shopware setup at `http://[host]:8888/shopware-installer.phar.php`.
9. Complete the Shopware database configuration at `http://[host]:8888/installer`. Wait until the page is no longer loading after clicking `Next` during the `Configuration` step.

    *Caddy switches its root folder to `site/public` automatically once Shopware is installed, no restart or `Caddyfile` change is needed.*
10. Open the admin panel by going to `/admin` (e.g. `http://[host]:8888/admin`).
11. Complete the first-time setup.
12. Shut down the stack using `docker compose down`.
13. Restart the stack, including all services, using `docker compose up`.

Note that during the installation, you should **not** start `shopware_sched_task_runner` and `shopware_messenger_runner`. These services should only ever be started after Shopware is **fully** installed, **including** the OOBE setup. Running these services with an incomplete installation of Shopware may brick your installation and you have to start over.

## Testing on localhost
Use `http://localhost:8888` to access the Shopware store and `http://localhost:8888/admin` to access the admin panel.

On some systems, the `www-data` user and group may not exist. In this case, use the UID `33` and GID `33` in the `chown` commands. Additionally, you may need to use `sudo`.

## HTTPS Configuration
> ⚠️ As of July 2026, we have removed automatic HTTPS configuration from this stack.
>
> The original setup forced Caddy as the main web server, making it more difficult to run other services on the same server. You'll now need to set up a reverse proxy in front of this stack to provide HTTPS.

> ⚠️ You will need to complete the installation of Shopware before setting up HTTPS!

This stack only provides an HTTP server. For production use, you should set up a reverse proxy in front of this stack to provide HTTPS. The simplest setup is a separate `docker-compose.yml` with a Caddy container.

Firstly, make sure that your sales channel already has the HTTPS URL set in the Shopware admin panel. If you already started messing with HTTPS configuration, and you no longer have access to the admin panel, use the command `docker compose exec database mariadb -uroot -pshopware shopware   -e "SELECT url FROM sales_channel_domain;"` to check the current URLs.
Additionally, you can look up commands to change the sales channel URL using the CLI.

After that, shut down the stack using `docker compose down` and follow the steps below.

## Caddy
In a separate directory, create a `docker-compose.yml` file with the following content:
```yml
services:
  caddy:
    image: caddy:2.11.9-alpine
    restart: unless-stopped
    ports:
      - 80:80
      - 443:443
      - 443:443/udp
    extra_hosts:
      - "host.docker.internal:host-gateway"
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - ./caddy-data:/data
      - ./caddy-config:/config
```

Then create a `Caddyfile` in the same directory with the following content:
```caddy
https://example.com {
  reverse_proxy host.docker.internal:8888
}
```
Replace `example.com` with your store domain.

## Cloudflare Tunnel
If you are using Cloudflare, you can also use a Cloudflare Tunnel to provide HTTPS.

In a separate directory, create a `docker-compose.yml` file with the following content:
```yml
services:
  cloudflared:
    image: cloudflare/cloudflared:2026.7.2
    container_name: cloudflared
    restart: unless-stopped
    command: tunnel --no-autoupdate run
    environment:
      - TUNNEL_TOKEN=__YOUR_TOKEN_HERE__
      - TUNNEL_METRICS=127.0.0.1:2000
    healthcheck:
      test: ["CMD", "cloudflared", "tunnel", "--metrics", "127.0.0.1:2000", "ready"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 10s
    read_only: true
    security_opt:
      - no-new-privileges:true
    cap_drop:
      - ALL
    tmpfs:
      - /tmp
    logging:
      driver: json-file
      options:
        max-size: "10m"
        max-file: "3"
    deploy:
      resources:
        limits:
          memory: 256M
        reservations:
          memory: 64M
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

Continue with the setup on your Cloudflare dashboard to create a new tunnel and get the `TUNNEL_TOKEN`. Replace `__YOUR_TOKEN_HERE__` with your actual token.

## Post-setup HTTPS configuration
You need to make Shopware trust the reverse proxy. Do the following steps to configure this.

Next, edit the `site/.env` and `site/.env.local` files to set the `APP_URL` and `TRUSTED_PROXIES` variable to your domain, e.g.:
```env
APP_URL=https://[domain]
TRUSTED_PROXIES=127.0.0.1,172.16.0.0/12
```

Lastly, create or edit the `site/config/packages/framework.yaml`:
```yml
framework:
    trusted_proxies: '%env(TRUSTED_PROXIES)%'
    trusted_headers:
        - 'x-forwarded-for'
        - 'x-forwarded-host'
        - 'x-forwarded-proto'
        - 'x-forwarded-port'
```
Then re-apply ownership of the `site` directory using `chown -hR www-data:www-data site` and restart the stack using `docker compose up caddy php-fpm database`.
Also reset all caches using the commands in the `Useful commands` section.

## Running a second Shopware instance
You can run multiple Shopware instances on the same server by creating a new directory for each instance.

You need to change all `container_name` values in the `docker-compose.yml` file to avoid conflicts. You also need to change the port for the Caddy container.

## Post-setup
Before performing these steps:
1. Make sure you're in the root directory of this repo.
2. Shut down the stack (unless stated otherwise).
3. Set up HTTPS as described above.

**The following steps are not required, but may help improve security and performance.**

Perform the following steps to optimize Shopware for production use:
1. Disable the admin worker using a new config file.
    ```sh
    nano site/config/packages/shopware.yml
    ```

    Add the following:
    ```yml
    shopware:
        admin_worker:
            enable_admin_worker: false
    ```

    **Clear all caches AND THEN restart the stack to apply the changes!**
2. Use `zstd` instead of `gzip` for cache and cart compression. [(Read more)](https://developer.shopware.com/docs/guides/hosting/performance/performance-tweaks.html#using-zstd-instead-of-gzip-for-compression)
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**

    ```sh
    docker compose down
    nano site/config/packages/shopware.yml
    ```

    Add the following under `shopware`:
    ```yml
    cart:
        compress: true
        compression_method: zstd
    cache:
        cache_compression: true
        cache_compression_method: 'zstd'
    ```
3. Disable App URL external check [(Read more)](https://developer.shopware.com/docs/guides/hosting/performance/performance-tweaks.html#disable-app-url-external-check)
    
    **Make sure that `APP_URL` is set correctly, e.g. `https://mystore.com` in both `.env` and `.env.local`.**
    
    ```sh
    nano site/.env
    ```

    Add the following:
    ```
    APP_URL_CHECK_DISABLED=1
    ```

    Repeat the same for `.env.local`.

    **Clear all caches AND THEN restart the stack to apply the changes!**
4. Set the log level of `monolog` to `error` and limit it's buffer size:
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/monolog.yml
    ```

    Add the following:
    ```yml
    monolog:
      handlers:
        main:
          level: error
          buffer_size: 30
        business_event_handler_buffer:
          level: error
    ```
5. Disable Symfony Secrets
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/secrets.yml
    ```

    Add the following:
    ```yml
    framework:
      secrets:
        enabled: false
    ```
6. Prevent mail data updates
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/shopware.yml
    ```

    Add the following under `shopware`:
    ```yml
    mail:
      update_mail_variables_on_send: false
    ```
7. Enable sending mails over queue
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/framework.yml
    ```

    Add the following:
    ```yml
    framework:
      mailer:
        message_bus: 'messenger.default_bus'
    ```
8. Disable the Increment Storage
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/shopware.yml
    ```

    Add the following under `shopware`:
    ```yml
    increment:
      user_activity:
        type: 'array'
      message_queue:
        type: 'array'
    ```
9. Disable Product Stream Indexing
   
    **You need to clear all caches and then stop the stack before doing this!**
    **Run all commands from `Reset all caches` under the `Useful commands section` first.**
   
    ```sh
    docker compose down
    nano site/config/packages/shopware.yml
    ```

    Add the following under `shopware`:
    ```yml
    product_stream:
      indexing: false
    ```
10. Set a fixed cache ID
    ```sh
    nano site/.env
    ```

    Add the following:
    ```
    SHOPWARE_CACHE_ID=mystore
    ```
    You can replace `mystore` with any other valid name.

    Repeat the same for `.env.local`.

    **Clear all caches AND THEN restart the stack to apply the changes!**
11. **(Not recommended)** Enable OPCache preloading.
    
    _This can noticably improve loading times, but it may cause stability issues for unknown reasons._
    
    Add/Uncomment the following 2 lines in `Dockerfile`'s `OPCache tuning` section:
    
    ```dockerfile
    RUN echo 'opcache.preload = /app/public/var/cache/opcache-preload.php' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini;
    RUN echo 'opcache.preload_user = www-data' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini;
    ```
    
    **Rebuild AND restart the stack after modifying these files!**
    
    **Note:** This may cause stability issues, however it also noticably improves (loading) performance. If this is unstable for you, undo this change. You may also sometimes see a lot of errors from `shopware_sched_task_runner` and `shopware_messenger_runner` *during startup*. This is normal, and it should be automatically fixed after a few seconds, and if not, undo this change.
12. Update `pm.max_children`, `pm.max_requests` and `listen.backlog`

    These values allow limiting how much processing can PHP-FPM do. These values have to be adjusted according to your server's hardware.

    _Our default values provide a good base for most small instances. For larger stores with more traffic, they may not be adequate._

    Improper configuration of these values can trigger warnings in Shopware ([Tools](https://store.shopware.com/en/frosh12599847132f/tools.html)), specifically:
    - `PHP FPM max listen queue`: This indicates how many times has PHP-FPM reached `pm.max_children` since it's been started. Ideally, this value should never be reached, therefore the "recommended" value is `0`.
    - `PHP FPM max children reached`: This simply indicates if PHP-FPM has ever reached `pm.max_children` since it's been started. Ideally, this value should never be `true`.

    **Note:** Do **not** increase these values too much, or it will overload your server. If you can't find values that _don't_ trigger any warnings, then your hardware may not be performant enough.
13. Enable Redis message queue.

    **You need to shut down the stack before doing this!**

    ```sh
    nano site/.env.local
    ```

    At the end of the file, add the following:
    ```
    REDIS_URL=redis://redis:6379
    MESSENGER_TRANSPORT_DSN=redis://redis:6379/messages?dbindex=1&auto_setup=false
    LOCK_DSN=redis://redis:6379/2
    ```

    Next, inside the `php-fpm` container, install the `symfony/redis-messenger` package:
    ```sh
    docker compose exec php-fpm bash
    cd /app/public
    ./composer require "symfony/redis-messenger:^7.4" -W
    ```

    Next, still inside the `php-fpm` container, run the following command to clear caches and create the necessary Redis tables:
    ```sh
    ./bin/console cache:clear:all
    ./bin/console dotenv:dump prod
    ./bin/console messenger:setup-transports
    ```

    Next, create the following config: `site/config/packages/shopware.yaml`:
    ```yml
    shopware:
      redis:
          connections:
              persistent:
                  dsn: '%env(REDIS_URL)%/3?persistent=1'
      cart:
          storage:
              type: 'redis'
              config:
                  connection: 'persistent'
      number_range:
          increment_storage: 'redis'
          config:
              connection: 'persistent'
      increment:
          user_activity:
              type: 'redis'
              config:
                  connection: 'persistent'
          message_queue:
              type: 'redis'
              config:
                  connection: 'persistent'
    
    framework:
        lock: '%env(LOCK_DSN)%'
    ```

    Finally, restart the stack.
14. Optimize service limits to your hardware

    Change `pids_limit`, `mem_limit` and `cpus` according to your preference and hardware configuration. The defaults are optimized for a 2 vCore + 4GB RAM server.
15. Dump `.env` files for better performance.
    Run the following command to generate `env.local.php`. **You must repeat this every time you change the `.env.local` file!**

    ```sh
    docker compose exec php-fpm /app/public/bin/console dotenv:dump prod
    ```

## Updating Shopware & the stack
Updating Shopware should be done using the Shopware admin panel. Updating PHP can be done by cleaning up the old image and rebuilding it.

## Cleanup and maintenance guide
It's recommended to do some manual maintenance and cleanup at least once every 3 months.

### Cleaning logs
Delete old logs in `site/var/log`.

### Delete unused media
Delete unused product media files.

First, do a dry run, so it only scans and displays what will be deleted, and nothing will be actually touched:
```sh
docker compose exec php-fpm /app/public/bin/console media:delete-unused --grace-period-days=0 -n --dry-run
```

If you want to proceed with the deletion, run the same command without `--dry-run`:
```sh
docker compose exec php-fpm /app/public/bin/console media:delete-unused --grace-period-days=0 -n
```

## Useful commands
 
<details>
  <summary>Clean up unused Docker containers</summary>
  
  ```sh
  docker container prune -f
  ```
</details>

<details>
  <summary>View containers and their statuses</summary>
  
  ```sh
  docker container ls -a
  ```
</details>

<details>
  <summary>Run a shell inside the PHP-FPM container</summary>
  
  ```sh
  docker compose exec php-fpm bash
  ```
</details>

<details>
  <summary>Run a shell inside the database container</summary>
  
  ```sh
  docker compose exec database bash
  ```
</details>

<details>
  <summary>Use PHP CLI</summary>
  
  ```sh
  docker compose exec php-fpm php [COMMAND]
  ```

  Example:
  ```sh
  docker compose exec php-fpm php -v
  ```
</details>

<details>
  <summary>Use MariaDB CLI</summary>
  
  ```sh
  docker compose exec database mariadb -u root --password=shopware -D shopware
  ```

  **Note:** If you changed the database name and/or password, you need to adjust the `-D` and `--password` arguments.
</details>

<details>
  <summary>Dump the database</summary>
  
  ```sh
  docker compose exec database mariadb-dump -u root --password=shopware --skip-set-charset --default-character-set=utf8mb4 shopware > database_dump.sql
  ```

  **Note 1:** If you changed the database name and/or password, you need to adjust the `--password` argument and/or replace the database name `shopware`.
</details>

<details>
  <summary>Import an SQL file</summary>
  
  ```sh
  docker compose exec database mariadb -u root --password=shopware -D shopware < [SOURCE]
  ```

  Example:
  ```sh
  docker compose exec database mariadb -u root --password=shopware -D shopware < my_backup_file.sql
  ```

  **Note:** If you changed the database name and/or password, you need to adjust the `-D` and `--password` arguments.
</details>

<details>
  <summary>Use Shopware CLI</summary>
  
  ```sh
  docker compose exec php-fpm /app/public/bin/console [COMMAND]
  ```

  Example:
  ```sh
  docker compose exec php-fpm /app/public/bin/console about
  ```
</details>

<details>
  <summary>Run messenger tasks</summary>
  
  ```sh
  docker compose exec php-fpm /app/public/bin/console messenger:consume async low_priority --time-limit=60 --memory-limit=512M --no-interaction --no-ansi --quiet
  ```
</details>

<details>
  <summary>Check scheduled tasks</summary>
  
  ```sh
  docker compose exec php-fpm /app/public/bin/console scheduled-task:list
  ```
</details>

<details>
  <summary>Run scheduled tasks</summary>
  
  ```sh
  docker compose exec php-fpm /app/public/bin/console scheduled-task:run --time-limit=60 --memory-limit=512M --no-interaction --no-ansi
  ```
</details>

<details>
  <summary>Reset all caches</summary>
  
  ```sh
  docker compose exec php-fpm /app/public/bin/console cache:clear:all
  docker compose exec php-fpm /app/public/bin/console cache:clear
  docker compose exec php-fpm /app/public/bin/console cache:warmup
  docker compose exec php-fpm /app/public/bin/console theme:compile
  chown -hR www-data:www-data site
  ```

  Note that if your system does **not** have the `www-data` user and group created, you can use `chown -hR 33:33 site` instead.
  Some of these commands may require root/`sudo`.
</details>

<details>
  <summary>Clean up Docker</summary>

  > __⚠️ WARNING ⚠️__
  > 
  > This will irrecoverably delete **ALL VOLUMES AND IMAGES**.
  > 
  > This will **NOT** delete your database, shopware data, Caddy configuration from this stack.
  > 
  > You can use this to clean up old image layers that are no longer used and free up disk space.
  
  **Make sure to shut down the stack before running these commands.**

  ```sh
  docker builder prune -a -f
  docker buildx prune -a -f
  docker image prune -a -f
  docker container prune -f
  docker system prune -a -f --volumes
  ```

  **You will need to re-pull and rebuild the images after this.**
</details>

## Backups
There are several ways to back up your store. Before running any backup software, **make sure that the stack is NOT running**! Performing any backup operation on a running stack will result in corruption. This section will discuss backup up your whole stack in one (inc. Shopware data, database, Caddy, Redis configuration.)

```sh
# Shut down all containers
docker compose down
```

### TAR Archives
The easiest method to backup your stack is to put it in a TAR archive. This method is recommended for long-term backups only, due to it's slowness. We recommend using XZ compression with absolute highest settings to get the smallest archive possible. Use the command below to create a backup archive. Note that due to the extreme compression settings, this may take up to 30 minutes and uses a lot of RAM.

```sh
# Create a tar archive in the parent directory
XZ_OPT="-9e -T0" tar cvJf ../my-backup.tar.xz .

# Check the contents (this will only list the first ~10 files)
tar tvf ../my-backup.tar.x | head
```

> [!CAUTION]
> Do **not** use tools such as `zip` or `7z` to back up your stack! Those tools don't keep track of permissions and file attributes.

To restore from a TAR archive, use the following commands to extract the contents to a new, empty directory, as to not overwrite any existing files.
```sh
# Create a new empty directory
mkdir my-shopware-backup

# Extract the archive
tar xvzf my-backup.tar.xz -C my-shopware-backup

# Check the extracted files
ls -lh my-shopware-backup/site

# Optionally, start up the stack
docker compose up -d
```

### BorgBackup
This method uses the [BorgBackup](https://www.borgbackup.org/) utility, specifically version _1.4_. This method can be used for scheduled or quicker backups, on the same server. The main advantage is it's block-level compression, which only stores the difference between versions. Borg requires a "repo" (just a normal directory) which stores "archives."

```sh
# Create a repo and initialize it
mkdir /mnt/repo
borg init -e none --storage-quota 4G /mnt/repo

# Check if the repo was initialized successfully
borg info /mnt/repo
```

These commands will create an _unencrypted_ repo in `/mnt/repo`. You can put it wherever you want, this is just an example. Next, use the command below to create a backup that also excludes optional data that can be rebuilt after a restore. 

```sh
# Create a backup as an archive in the repo
borg create --progress -e site/var/cache -e site/var/log -e site/public/theme -e site/public/bundles -e site/public/thumbnail -e site/public/sitemap /mnt/repo::backup-1 .

# Check the list of archives
borg list /mnt/repo
```

To restore from this backup, you'll need to copy the archive content into a new, empty directory, so you don't accidentally overwrite existing files. Make sure you are inside the target directory **before** extracting, because Borg extracts into the current working directory.

```sh
# Create a new empty directory
mkdir myrestore

# Go into the `myrestore` directory
cd myrestore

# Extract archive named `backup-1`
borg extract --progress /mnt/repo::backup-1
```

> [!IMPORTANT]
> Because we excluded some temporary data from the backup, you'll need to regenerate everything using the Shopware CLI.
>
> - _Regenerate the caches_: `bin/console cache:clear`
> - _Recompile the theme_: `bin/console theme:compile`
> - _Regenerate the sitemap_: `bin/console sitemap:generate`
> - _Regenerate the thumbnails_: `bin/console media:generate-thumbnails`
> - _Reinstall admin assets_: `bin/console assets:install`

> [!IMPORTANT]
> Occasionally you'll need to run `prune` and `compoact` to delete old archives and free up disk space.

# Troubleshooting
This section is dedicated to issues we encountered over time, with potential fixes.

<details>
  <summary>Shopware tools displays <code>Open Queues</code> warning, but message processing works.</summary>

  Firstly, check if messages and tasks are actually being executed. If containers `shopware_sched_task_runner` and `shopware_messenger_runner` are running, then go to the admin panel, `Settings`, `Caches & indexes` and click `Update indexes`.
  Now go back to Shopware Tools, open `Queue` tab and check if the *size* of the `async` and `default` queues is decreasing as you keep refreshing. If the numbers drop to 0, it means that message processing works.

  If the `Open Queues` warning is still displayed, click `Reset Queue` and confirm. This should clear the warning.

  ### Causes
  Unknown, but it could be that if the messenger does not consume a message fast enough, and the message gets somehow dropped or lost from Redis/Doctrine queue, and the database still has that message marked as queued, then Shopware Tools will count that as an unprocessed message. This is likely to happen after an update, not sure why.
</details>

<details>
  <summary>Redis configuration is lost after an update</summary>

  Make sure you configured the Redis queue in the `.env.local` file, and **not** `.env`.
</details>

<details>
  <summary>Google XML generation broken with large `google.xml.partial`</summary>

  This is a bug or bad logic in the Google Merchant implementation. When you shut down the stack, it's possible that the XML generation gets interrupted, causing Shopware to think that the generation failed and then tries to regenerate the `google.xml` file, but instead of overwriting the corrupt `google.xml.partial` file, it appends to it. It will end up writing a ton of duplicate data, making this file very large. The `shopware_messenger_runner` will crash due to an out-of-memory error while processing this large file.

  To fix this, simply delete the `google.xml` and `google.xml.partial` files in `site/files/export`:
  ```sh
  rm site/files/export/google.xml site/files/export/google.xml.partial
  ```

  Shopware will regenerate the XML file automatically within 24-48 hours, or you can manually trigger the task that does the generation.
</details>
