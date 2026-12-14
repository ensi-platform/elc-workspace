#!/usr/bin/env bash

set -euo pipefail

cd "${SVC_PATH:?SVC_PATH is required}"

echo -e "\e[34mSet git hooks\e[0m"
elc set-hooks .git_hooks

echo -e "\e[34mInstall dependencies\e[0m"
elc run go mod tidy

echo -e "\e[34mInstall project tools\e[0m"
elc run mise trust
elc run mise run tools:install

echo -e "\e[34mPreconfigure\e[0m"
if [[ ! -e .env ]]; then
    install -m 600 .env.example .env
    elc ./artisan key:generate
fi

if [[ ! -e .env.testing ]]; then
    # Generate a separate 32-character key without changing the local .env.
    testing_key=$(openssl rand -base64 24)
    testing_file=$(mktemp .env.testing.XXXXXX)
    trap 'rm -f "$testing_file"' EXIT

    TESTING_KEY="$testing_key" awk -F= -v workspace="${WORKSPACE_NAME:-ensi}" '
        BEGIN {
            OFS = "="
            values["APP_ENV"] = "testing"
            values["APP_KEY"] = ENVIRON["TESTING_KEY"]
            values["DB_HOST"] = workspace "-database-app-1"
            values["REDIS_HOST"] = workspace "-redis-app-1"
        }
        # Services without a database leave DB_DATABASE empty.
        /^DB_DATABASE=/ { sub(/[[:alnum:]_-]+/, "&_testing", $2) }
        /^(KAFKA_CONSUMER_ENABLED|QUEUE_WORKER_ENABLED|SCHEDULE_ENABLED|HTTP_CLIENT_LOG)=/ {
            sub(/=.*/, "=false")
        }
        $1 in values {
            print $1 "=" values[$1]
            delete values[$1]
            next
        }
        { print }
        END {
            for (name in values) print name "=" values[name]
        }
    ' .env.example > "$testing_file"
    mv "$testing_file" .env.testing
    trap - EXIT
fi

elc restart
