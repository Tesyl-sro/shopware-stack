FROM php:8.4-fpm

# Update the system and install packages
RUN apt-get update && apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
        zlib1g-dev libpng-dev libicu-dev libzip-dev libjpeg-dev \
        libfreetype6-dev libwebp-dev libavif-dev libxpm-dev \
        nano procps git wget && \
    rm -rf /var/lib/apt/lists/*

# Install and configure extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp --with-xpm --with-avif && \
    docker-php-ext-install -j$(nproc) intl pdo_mysql zip gd exif && \
    pecl install zstd redis && \
    docker-php-ext-enable zstd redis && \
    pecl clear-cache && rm -rf /tmp/pear

# Add extra configuration options
RUN echo 'memory_limit = 512M' >> /usr/local/etc/php/conf.d/zz-docker.ini && \
    echo 'opcache.memory_consumption = 256' >> /usr/local/etc/php/conf.d/zz-docker.ini && \
    echo 'max_execution_time = 180' >> /usr/local/etc/php/conf.d/zz-docker.ini && \
    echo 'php_value[memory_limit] = 512M' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
    echo 'pm = static' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
    echo 'pm.max_children = 12' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
    echo 'pm.max_requests = 512' >> /usr/local/etc/php-fpm.d/zz-docker.conf && \
    echo 'listen.backlog = 256' >> /usr/local/etc/php-fpm.d/zz-docker.conf;

# OPCache tuning
RUN echo 'opcache.enable_file_override=1' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini && \
    echo 'opcache.max_accelerated_files=65407' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini && \
    echo 'opcache.validate_timestamps=0' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini && \
    echo 'opcache.interned_strings_buffer=20' >> /usr/local/etc/php/conf.d/docker-php-opcache.ini;

# Performance optimizations
RUN echo 'zend.assertions=-1' >> /usr/local/etc/php/conf.d/docker-php-sw-opts.ini && \
    echo 'zend.detect_unicode=0' >> /usr/local/etc/php/conf.d/docker-php-sw-opts.ini && \
    echo 'realpath_cache_ttl=3600' >> /usr/local/etc/php/conf.d/docker-php-sw-opts.ini;

# Copy the entrypoint script
COPY ./entrypoint-php.sh /entrypoint.sh
# Make it executable
RUN chmod +x /entrypoint.sh

# On stop, let in-flight requests finish for up to 5s
RUN printf '[global]\nprocess_control_timeout = 5s\n' > /usr/local/etc/php-fpm.d/zz-graceful-stop.conf

STOPSIGNAL SIGQUIT

# Run php-fpm
CMD ["/entrypoint.sh"]