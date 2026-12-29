FROM dart:stable AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
COPY src src
COPY apps/public_web apps/public_web

RUN dart pub get

RUN mkdir -p /app/release && dart compile exe apps/public_web/lib/main.dart -o /app/release/public_web

FROM dart:stable

COPY --from=build /app/release/public_web /usr/local/bin/public_web

ENV PORT=8081
EXPOSE 8081

ENTRYPOINT ["public_web"]
