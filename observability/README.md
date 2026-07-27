# Local observability stack (Loki + Tempo + Grafana)

## Start

```bash
cd yuumi/yuumi-infras/observability
docker compose up -d
```

| Service | URL |
|---------|-----|
| Grafana | http://localhost:3000 (admin / admin) |
| Loki | http://localhost:3100 |
| Tempo | http://localhost:3200 |
| Tempo OTLP HTTP | http://localhost:4318/v1/traces |
| PostgreSQL | localhost:5432 (user `postgres`, password `1`) |
| Keycloak | http://localhost:8180 (admin / admin) |
| Kafka | `localhost:9092` |

## How it works

```text
Spring service (JSON logs to stdout)
    -> Promtail (Docker logs) -> Loki -> Grafana

Spring service (Micrometer Tracing + OTLP)
    -> Tempo -> Grafana
```

Apps do **not** push logs to Loki directly. Run services in Docker (or ensure Promtail can read their stdout).

## Kafka

Single-node Kafka (KRaft, no Zookeeper) on port **9092** — same bootstrap URL as MockBank:

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092
```

Or env var: `KAFKA_BOOTSTRAP_SERVERS=localhost:9092`

## Wire a MyYuumi service

1. Add dependency on `yuumi-commons` (includes observability auto-config).
2. Include observability settings in `application.yml`:

```yaml
spring:
  profiles:
    include: observability
```

Or copy settings from `yuumi-commons` `application-observability.yml`:

- `management.otlp.tracing.endpoint: http://localhost:4318/v1/traces`
- `logging.config: classpath:yuumi-logback-json.xml`

3. Ensure component scan includes `com.yuumi.ecommerce.commons` (for auto-config on classpath).

## Query in Grafana

**Logs (Loki):**

```logql
{container=~".+"} | json | cid != ""
```

Filter by trace:

```logql
{container=~".+"} | json | traceId = "YOUR_TRACE_ID"
```

**Traces (Tempo):** Explore -> Tempo -> Search by trace ID (click from Loki derived field when configured).

## Properties

| Property | Default | Purpose |
|----------|---------|---------|
| `yuumi.observability.filter.enabled` | true | Correlation ID + access log filter |
| `yuumi.observability.feign.enabled` | true | Forward `X-Request-Id` on Feign calls |
