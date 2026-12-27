# The panel for agents' questions (https://github.com/backnotprop/plannotator), with a small web server in front.
# compose.yaml, beside this file, runs it.
#
# To update the panel: read what changed, then change the version and both hashes, those of the release's
# plannotator-linux-*.sha256 files, and the version in compose.yaml.
FROM caddy:2.10-alpine AS caddy
# A copy without the right to open low ports, which a container without capabilities can't start.
RUN cp /usr/bin/caddy /caddy

FROM debian:13-slim
ARG VERSION=0.29.57
ARG X64=37bfa4817ad16262825a56f64e38c128b5ed42b5e3f9be9c64b67ebc298c7720
ARG ARM64=7d97b47491d37ef8d710b3bfa56a4f4576d25c2107a93bccb0a9a8814117df6b
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl
RUN case "$(uname -m)" in aarch64) build=arm64 hash=$ARM64 ;; *) build=x64 hash=$X64 ;; esac \
  && curl -fsSL -o /usr/local/bin/plannotator "https://github.com/backnotprop/plannotator/releases/download/v$VERSION/plannotator-linux-$build" \
  && echo "$hash  /usr/local/bin/plannotator" | sha256sum -c - \
  && chmod 755 /usr/local/bin/plannotator
COPY --from=caddy /caddy /usr/local/bin/caddy
COPY Caddyfile start.sh /etc/panel/
RUN useradd --uid 1000 --create-home panel && install -d -o panel -m 700 /data

# Contact nobody, and add nothing to any agent. The relay is the maker's, and this address has none.
ENV PLANNOTATOR_DATA_DIR=/data \
    PLANNOTATOR_INBOX_PORT=47201 \
    PLANNOTATOR_RELAY_URL=http://127.0.0.1:9 \
    PLANNOTATOR_INBOX_CONNECT=0 \
    PLANNOTATOR_INBOX_NOTES=0 \
    PLANNOTATOR_INBOX_TAILSCALE=0 \
    PLANNOTATOR_LAUNCH_URL=off \
    PLANNOTATOR_UPDATE_CHECK=0 \
    PLANNOTATOR_AUTO_UPDATE=0 \
    NO_ANON_PING=1

USER panel
WORKDIR /data
EXPOSE 8080
CMD ["bash", "/etc/panel/start.sh"]
HEALTHCHECK --interval=30s --start-period=30s CMD curl -fs -o /dev/null -H "Host: $(echo "$PANEL_URL" | cut -d/ -f3)" http://127.0.0.1:8080/
