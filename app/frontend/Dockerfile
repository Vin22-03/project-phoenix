FROM node:22-bookworm-slim AS build

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM alpine:3.24

RUN apk upgrade --no-cache && \
    apk add --no-cache 'nginx>=1.30.7-r0' && \
    mkdir -p /usr/share/nginx/html /tmp/nginx && \
    chown nginx:nginx /tmp/nginx

COPY --from=build /app/dist/ /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/phoenix.conf
COPY nginx-main.conf /etc/nginx/nginx.conf

RUN chmod 755 /etc/nginx && chmod 644 /etc/nginx/nginx.conf /etc/nginx/phoenix.conf /etc/nginx/mime.types

USER nginx

EXPOSE 8080

CMD ["nginx", "-e", "stderr", "-g", "daemon off;"]
