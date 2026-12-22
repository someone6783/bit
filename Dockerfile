FROM crystallang/crystal:1.22.3-alpine AS build

ENV ENV=production
WORKDIR /usr/src/app

RUN apk add --no-cache \
    sqlite-dev \
    tzdata

COPY . .

RUN shards install --production
RUN shards build --release --no-debug --progress --stats

# Keep in step with the Alpine release inside the crystal image, which the binary links against.
FROM alpine:3.24 AS runtime

ENV ENV=production
WORKDIR /usr/src/app

# Include curl and trusted certificates for Coolify health checks.
RUN apk add --no-cache \
    curl \
    ca-certificates \
    gc-dev \
    pcre2 \
    sqlite-libs \
    openssl \
    yaml \
    gmp \
    libgcc \
    tzdata

RUN mkdir -p sqlite

COPY --from=build /usr/src/app/db db
COPY --from=build /usr/src/app/data data
COPY --from=build /usr/src/app/bin /usr/local/bin

EXPOSE 4000/tcp
CMD ["bit"]
