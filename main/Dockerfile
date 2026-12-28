ARG MOODLE_BASE_IMAGE=ghcr.io/cte-zl-ifrn/docker-moodle:base-5.3.0.009-proximo
FROM ${MOODLE_BASE_IMAGE} AS build

ARG AVA_IMAGE_VERSION=ava_image_not_built

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN apt-get update \
    && apt-get install -y --no-install-recommends jq rsync \
    && rm -rf /var/lib/apt/lists/*

COPY moodle-install-package.sh /usr/local/bin/moodle-install-package.sh

USER www-data
WORKDIR /tmp/build/plugins
RUN --mount=type=bind,source=build/plugins,target=/tmp/build/plugins \
    moodle-install-package.sh \
    && sed -i "s/ava_image_not_built/${AVA_IMAGE_VERSION}/g" /var/www/html/readenv.php

WORKDIR /var/www/html
RUN composer install --no-dev --classmap-authoritative --no-interaction

FROM build AS dev

ARG NVM_INSTALL_SHA256=2d8359a64a3cb07c02389ad88ceecd43f2fa469c06104f92f98df5b6f315275f
ENV NVM_DIR=/usr/local/nvm
ENV NODE_VERSION=22.11.0
ENV PATH=${NVM_DIR}/versions/node/v${NODE_VERSION}/bin:${PATH}

USER root
RUN apt-get update \
    && apt-get install -y --no-install-recommends git xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p "${NVM_DIR}" \
    && curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh -o /tmp/nvm-install.sh \
    && echo "${NVM_INSTALL_SHA256}  /tmp/nvm-install.sh" | sha256sum -c - \
    && bash /tmp/nvm-install.sh \
    && rm /tmp/nvm-install.sh \
    && . "${NVM_DIR}/nvm.sh" \
    && nvm install "${NODE_VERSION}" \
    && npm install -g grunt-cli

RUN mkdir -p /opt/phpcs \
    && cd /opt/phpcs \
    && COMPOSER_ALLOW_SUPERUSER=1 composer init --no-interaction --name=ifrn/moodle-dev-tools \
    && COMPOSER_ALLOW_SUPERUSER=1 composer config allow-plugins.dealerdirect/phpcodesniffer-composer-installer true \
    && COMPOSER_ALLOW_SUPERUSER=1 composer require --no-interaction moodlehq/moodle-cs \
    && ln -s /opt/phpcs/vendor/bin/phpcs /usr/local/bin/phpcs \
    && ln -s /opt/phpcs/vendor/bin/phpcbf /usr/local/bin/phpcbf

RUN curl -fsSL https://phar.phpunit.de/phpunit-11.5.57.phar -o /usr/local/bin/phpunit \
    && echo "c704fdd37c6c6ab7adb386f31b4e186cd51156801fa9028b5ea8099a2cd7f106  /usr/local/bin/phpunit" | sha256sum -c - \
    && chmod +x /usr/local/bin/phpunit \
    && printf '%s\n' opcache.enable_cli=1 opcache.memory_consumption=256 opcache.max_accelerated_files=50000 \
        > /usr/local/etc/php/conf.d/30-opcache-dev.ini

FROM build AS final
USER root
