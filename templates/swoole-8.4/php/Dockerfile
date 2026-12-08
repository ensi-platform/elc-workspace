ARG BASE_IMAGE

FROM $BASE_IMAGE

RUN apk add --virtual .build-deps --no-cache --update autoconf file g++ gcc libc-dev make pkgconf re2c zlib-dev linux-headers && \
    pecl install xdebug && \
    docker-php-ext-enable xdebug && \
    apk del .build-deps

COPY --from=composer:2.8 /usr/bin/composer /usr/bin/composer

RUN apk add npm git openjdk8-jre-base bash htop vim mc less

ARG USER_ID
ARG GROUP_ID

RUN addgroup -g $GROUP_ID developer
RUN adduser -u $USER_ID -S -D -H -G developer developer
RUN addgroup www-data developer
RUN addgroup developer www-data

# air — live reload for octane/swoole in local workspace
ARG AIR_VERSION=1.67.4
RUN set -eux; \
    arch="$(uname -m)"; \
    case "$arch" in \
      x86_64) air_arch=amd64 ;; \
      aarch64) air_arch=arm64 ;; \
      *) echo "unsupported architecture: $arch" >&2; exit 1 ;; \
    esac; \
    curl -sSfL "https://github.com/air-verse/air/releases/download/v${AIR_VERSION}/air_${AIR_VERSION}_linux_${air_arch}.tar.gz" \
      | tar -xz -C /usr/local/bin air; \
    chmod +x /usr/local/bin/air
