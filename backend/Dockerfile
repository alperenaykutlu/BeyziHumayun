FROM dart:3.11.5 AS build
WORKDIR /app
COPY pubspec.yaml ./
RUN dart pub get
COPY . .
RUN dart compile exe bin/server.dart -o bin/server

FROM dart:3.11.5
WORKDIR /app
COPY --from=build /app/bin/server /app/bin/server
ENV PORT=8080
EXPOSE 8080
USER 65532
CMD ["/app/bin/server"]
