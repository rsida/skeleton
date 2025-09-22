FROM php:8.3-fpm

# Installer dépendances PHP
RUN apt-get update && apt-get install -y \
    git curl unzip libicu-dev libpq-dev libzip-dev zip \
    && docker-php-ext-install intl pdo_mysql opcache zip

# Installer Xdebug
RUN pecl install xdebug \
    && docker-php-ext-enable xdebug

COPY xdebug.ini /usr/local/etc/php/conf.d/xdebug.ini

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/pokegrill
