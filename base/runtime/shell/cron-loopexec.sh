#!/usr/bin/env bash

while true; do
    sleep 60

    if ! /usr/sbin/logrotate --state /var/log/moodle/.cron-logrotate.status /usr/local/etc/moodle-cron-logrotate.conf; then
        echo "Failed to rotate Moodle cron log" >&2
    fi

    /usr/local/bin/php /var/www/html/admin/cli/cron.php --keep-alive=0 >> /var/log/moodle/cron.log &
done
