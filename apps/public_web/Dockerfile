# The repository is a Dart workspace whose members include Flutter apps,
# so dependency resolution needs the Flutter SDK. The compiled server
# executable is self-contained, hence the tiny runtime image.
FROM jfxs/flutter:3.50.3-001 AS build

WORKDIR /app

COPY pubspec.yaml pubspec.lock ./
COPY src src
COPY plugins plugins
# Workspace resolution requires every member directory to be present.
COPY apps apps

RUN dart pub get

RUN mkdir -p /app/release && dart compile exe apps/public_web/lib/main.dart -o /app/release/public_web

FROM dart:stable

COPY --from=build /app/release/public_web /usr/local/bin/public_web

ENV PORT=8081
EXPOSE 8081

ENTRYPOINT ["public_web"]
