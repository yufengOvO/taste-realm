# syntax=docker/dockerfile:1.7

FROM maven:3.8.8-eclipse-temurin-8 AS builder
WORKDIR /build

# Copy POM files first to maximize Maven dependency layer caching
COPY api/pom.xml ./pom.xml
COPY api/shop-base-common/shop-base-common/pom.xml ./shop-base-common/shop-base-common/pom.xml
COPY api/shop-base-web/shop-base-web/pom.xml ./shop-base-web/shop-base-web/pom.xml

RUN --mount=type=cache,target=/root/.m2 \
    mvn -B -q dependency:go-offline || true

# Copy active module sources and build Spring Boot executable JAR
COPY api/shop-base-common/shop-base-common/src ./shop-base-common/shop-base-common/src
COPY api/shop-base-web/shop-base-web/src ./shop-base-web/shop-base-web/src

RUN --mount=type=cache,target=/root/.m2 \
    mvn -B clean package -DskipTests \
    && find shop-base-web/shop-base-web/target -maxdepth 1 -name 'shop-base-web-*.jar' ! -name '*.original' -exec cp {} /build/app.jar \; \
    && test -f /build/app.jar

FROM eclipse-temurin:8-jre-jammy AS runtime
WORKDIR /app

ENV TZ=Asia/Shanghai \
    SERVER_PORT=8088 \
    UPLOAD_PATH=/app/uploads/ \
    UPLOAD_LOAD_PATH=file:/app/uploads/ \
    JAVA_OPTS="-Xms256m -Xmx512m"

# Create dedicated non-root user and writable uploads directory
RUN groupadd --system --gid 1001 app \
    && useradd --system --uid 1001 --gid app --home-dir /app --shell /usr/sbin/nologin app \
    && mkdir -p /app/uploads \
    && chown -R app:app /app

COPY --from=builder --chown=app:app /build/app.jar /app/app.jar

USER app

EXPOSE 8088

HEALTHCHECK --interval=30s --timeout=5s --start-period=45s --retries=3 \
    CMD curl -sS -o /dev/null --max-time 3 http://127.0.0.1:${SERVER_PORT}/ || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -Djava.security.egd=file:/dev/./urandom -jar /app/app.jar"]
