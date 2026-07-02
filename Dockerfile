# Static portfolio site — single-stage build (no compile step required).
# nginxinc/nginx-unprivileged runs as UID 101, listens on 8080.
FROM nginxinc/nginx-unprivileged:1.27-alpine

USER 0

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY index.html about.html portfolio.html /usr/share/nginx/html/
COPY avatar.png favicon.svg robots.txt sitemap.xml /usr/share/nginx/html/

RUN chown -R nginx:nginx /usr/share/nginx/html /etc/nginx/conf.d/default.conf

USER 101

EXPOSE 8080

STOPSIGNAL SIGQUIT
