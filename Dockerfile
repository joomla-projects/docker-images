FROM php:8.4-cli-trixie

LABEL org.opencontainers.image.authors="Harald Leithner"

# Composer is taken from the official image, which replaces the manual
# download and signature check of composer-setup.php
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

ENV COMPOSER_CACHE_DIR="/tmp/composer-cache"

# The man directories are missing in the slim base image and some
# packages fail to install without them
RUN seq 1 8 | xargs -I{} mkdir -p /usr/share/man/man{} \
    && apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl gnupg \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends git unzip zstd zip nodejs tar diffutils lftp wget rclone openssh-client patch \
    && rm -rf /var/lib/apt/lists/*

COPY cloudflare_clear_cache drone_prepare_package.sh add_github_status.sh notify /bin/
RUN chmod +x /bin/cloudflare_clear_cache /bin/drone_prepare_package.sh /bin/add_github_status.sh /bin/notify

COPY templates /build_templates

RUN php -v && composer --version && node --version
