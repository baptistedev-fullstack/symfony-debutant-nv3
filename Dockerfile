FROM dunglas/frankenphp:1.14.3-php8.5.14-trixie

RUN install-php-extensions @composer intl zip pdo_pgsql

ENV SERVER_NAME=:80

WORKDIR /app

COPY . /app

RUN composer install --no-interaction --prefer-dist
