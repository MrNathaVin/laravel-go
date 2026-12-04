FROM node:24-bookworm-slim AS frontend
WORKDIR /src
COPY package*.json ./
RUN npm ci
COPY vite.config.ts tsconfig.json ./
COPY resources ./resources
COPY public ./public
RUN npm run build

FROM golang:1.27 AS backend
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/laravel .

FROM alpine:3.22
RUN apk add --no-cache ca-certificates tzdata && adduser -D laravel
WORKDIR /srv/app
COPY --from=backend /out/laravel /usr/local/bin/laravel
COPY --from=frontend /src/public ./public
RUN mkdir -p storage/app/private storage/app/public storage/framework/sessions storage/logs && chown -R laravel:laravel storage
USER laravel
CMD ["laravel"]
