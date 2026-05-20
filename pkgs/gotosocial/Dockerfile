FROM node:lts-alpine AS bundler

COPY web web
RUN \
      yarn --cwd ./web/source install --frozen-lockfile \
  &&  yarn --cwd ./web/source ts-patch install \
  &&  yarn --cwd ./web/source build \
  && rm ./web/source -rf

FROM alpine:3.21 AS runtime

WORKDIR "/usr/share/gotosocial"
WORKDIR "/"

COPY gotosocial /usr/bin/gotosocial
COPY --from=bundler web /usr/share/gotosocial/web

VOLUME ["/var/lib/gotosocial"]
