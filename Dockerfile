FROM dhi.io/opentelemetry-autoinstrumentation-java:2.34@sha256:1c2df0496eb9e7b17c5f93bb6231fd152e9ddb5ea1f44d42fc59f67aee843023 AS otel

FROM dhi.io/eclipse-temurin:25-alpine3.24@sha256:c7d9c7caa81a80a830898429dae15527e0df9c7e45ee24400e4ab46cad9b3dd5

ARG project_version_arg
ENV PROJECT_VERSION=$project_version_arg

EXPOSE 8080

USER nonroot
COPY --chown=nonroot:nonroot --from=otel /javaagent.jar /agent.jar
COPY --chown=nonroot:nonroot build/libs/*.jar /app.jar

# OpenTelemetry instrumentering
ENV OTEL_METRICS_EXPORTER=none
ENV OTEL_LOGS_EXPORTER=none
ENV OTEL_TRACES_EXPORTER=otlp
ENV OTEL_PROPAGATORS=none
ENV OTEL_EXPORTER_OTLP_ENDPOINT=http://otlp.grafana-alloy:4318
ENV OTEL_EXPORTER_OTLP_INSECURE=true
ENV OTEL_SERVICE_NAME=nibas-backend

ENTRYPOINT ["java", "-XX:MaxRAMPercentage=70.0", "-Duser.timezone=Europe/Oslo", "-javaagent:/agent.jar", "-jar", "/app.jar"]
