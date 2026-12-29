FROM jfxs/flutter:3.50.3-001 AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
COPY src src
COPY plugins plugins
COPY apps apps

RUN dart pub get

RUN mkdir -p /app/release && dart compile exe apps/public_web/lib/main.dart -o /app/release/public_web

FROM dart:stable

COPY --from=build /app/release/public_web /usr/local/bin/public_web

ENV PORT=8081
EXPOSE 8081

ENTRYPOINT ["public_web"]
