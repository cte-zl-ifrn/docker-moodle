FROM php:8.3.38-apache-trixie@sha256:358bdcd2649e07dd0a5f77e0e2790d55665685c313c138e9d3e9cd8183e3ebdc

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV MOODLE_VERSION=5.3.0

COPY build/php-extensions.sh /tmp/build/php-extensions.sh
COPY build/locale.gen /etc/locale.gen
RUN DEBIAN_FRONTEND=noninteractive /tmp/build/php-extensions.sh

COPY runtime/ini/ /usr/local/etc/php/conf.d/
COPY runtime/apache/ /etc/apache2/conf-available/
COPY runtime/shell/cron-loopexec.sh /usr/local/bin/
COPY runtime/supervisord.conf /etc/supervisor/supervisord.conf

RUN curl -fsSL "https://github.com/moodle/moodle/archive/refs/tags/v${MOODLE_VERSION}.tar.gz" \
        | tar -xz --strip-components=1 \
    && install -d -o www-data -g www-data -m 0775 /var/moodledata /var/log/moodle \
    && chown -R www-data:www-data /var/www/html \
    && sed -i 's|DocumentRoot /var/www/html|DocumentRoot /var/www/html/public|' /etc/apache2/sites-available/000-default.conf \
    && a2enconf filter-useragent moodle-public \
    && echo 'ServerName localhost' >> /etc/apache2/apache2.conf

COPY --chown=www-data:www-data runtime/php/config.php runtime/php/readenv.php /var/www/html/
COPY --chown=www-data:www-data runtime/php/probes/ /var/www/html/public/probes/
RUN sed -i "s/moodle_image_not_built/${MOODLE_VERSION}/" /var/www/html/readenv.php
COPY --chown=www-data:www-data runtime/php/sentry.js /var/www/html/public/

CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/supervisord.conf"]
