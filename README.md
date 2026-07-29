# yuumi-infras

Local infrastructure for **MyYuumi** (single Compose file).

```
yuumi-infras/
  docker-compose.yml
  config/
    loki/
    promtail/
    tempo/
    grafana/provisioning/
```

Database creation and schema live in [`yuumi-migrations`](../yuumi-migrations/) (`init/` + `migration/`).

## Start (Podman or Docker)

```bash
cd yuumi/yuumi-infras
podman compose up -d
# or: docker compose up -d
```

| Service | URL / endpoint |
|---------|----------------|
| PostgreSQL | `localhost:5432` (user `postgres`, password `1`) |
| Keycloak | http://localhost:8180 (admin / admin) |
| Kafka | `localhost:9092` |
| Grafana | http://localhost:3000 (admin / admin) |
| Loki | http://localhost:3100 |
| Tempo | http://localhost:3200 |
| Tempo OTLP HTTP | http://localhost:4318/v1/traces |

## After Postgres is up

```bash
cd yuumi/yuumi-migrations
./scripts/init-dbs.sh
./scripts/migrate.sh
```

Keycloak needs the `keycloak` database from `init-dbs.sh`.

## Observability wiring

Spring services with `yuumi-commons`:

```yaml
spring:
  profiles:
    include: observability
```

- Traces → `http://localhost:4318/v1/traces`
- Logs → Promtail scrapes container stdout → Loki → Grafana

## Kafka

```yaml
spring:
  kafka:
    bootstrap-servers: localhost:9092
```
