# Static-site image for kaliyugagame.com — nginx-alpine serving the repo's
# built HTML/CSS/JS. Runs as the unprivileged "nginx" user (UID 101), which
# is what the cluster's restricted PodSecurity + the Deployment's
# runAsUser=101 require. Mirrors the proven apps/public/artgallerym pattern
# (nginx on :80 as non-root works on this cluster).

FROM docker.io/library/nginx:alpine

# Links the GHCR package to this repo so it appears under the repo's Packages
# and the repo's GITHUB_TOKEN can push to it.
LABEL org.opencontainers.image.source=https://github.com/TrijeetSethi/kaliyugagame

COPY --chown=nginx:nginx . /usr/share/nginx/html

# Minimal server config. printf (not a heredoc): the CI build engine can drop
# `RUN cat <<'EOF'` heredocs, producing a 0-byte config. printf is plain shell
# and builds identically everywhere.
# Listen on 8080 (unprivileged): binding :80 as a non-root user needs
# CAP_NET_BIND_SERVICE, which the restricted PodSecurity profile drops. 8080
# binds cleanly as UID 101 on any kernel — no dependency on the cluster's
# ip_unprivileged_port_start sysctl.
RUN printf '%s\n' \
  'server {' \
  '    listen       8080;' \
  '    server_name  _;' \
  '    server_tokens off;' \
  '    root         /usr/share/nginx/html;' \
  '    index        index.html;' \
  '    location / {' \
  '        try_files $uri $uri/ /index.html;' \
  '    }' \
  '}' \
  > /etc/nginx/conf.d/default.conf

# Make nginx runnable as non-root (UID 101): move the pid file out of
# root-owned /run and hand the cache dir to the nginx user.
RUN sed -i -e '/^user /d' -e 's!^pid .*!pid /tmp/nginx.pid;!' /etc/nginx/nginx.conf \
 && chown -R nginx:nginx /var/cache/nginx

USER nginx

EXPOSE 8080
