# mini-nortelog-k8s

Infraestructura local en Kubernetes (`k3d` sobre WSL2/Ubuntu) para el proyecto portfolio **NorteLog**.

## Arquitectura y servicios

- **Clúster `k3d` (`mini-nortelog`)**: 1 nodo `server`, 2 nodos `agent`, ingress con **Traefik** (puerto `8080` mapeado al loadbalancer) y almacenamiento dinámico con **`local-path`**.
- **Namespace `mini-nortelog`**:
  - `web` (`nginx:1.27.3-alpine`, 2 réplicas): página corporativa servida desde `ConfigMap` (`web-html`).
  - `envios` (`traefik/whoami:v1.10.3`, 3 réplicas): servicio con sondas `readinessProbe` y `livenessProbe`.
  - `postgres` (`postgres:16.6-alpine`, 1 réplica): base de datos con `PersistentVolumeClaim` (`postgres-pvc`, `1Gi`) y credenciales inyectadas desde `postgres-secret` (generado desde `.env`, nunca versionado).
  - `adminer` (`adminer:4.8.1`, 1 réplica): interfaz web de administración conectada al `Service` interno `postgres`.
- **Ingress (`nortelog-ingress`)**:
  - `web.nortelog.localhost` (`http://localhost:8080`)
  - `envios.nortelog.localhost` (`http://localhost:8080`)
  - `adminer.nortelog.localhost` (`http://localhost:8080`)

## Uso rápido

1. Crear `.env` a partir de `.env.example` (no se sube a Git).
2. `make cluster` — crea el clúster `mini-nortelog`.
3. `make secret` — crea el namespace y `postgres-secret` desde `.env`.
4. `make deploy` — aplica `k8s/` mediante Kustomize y espera a los rollouts.
5. `make test` — verifica los tres hosts por HTTP.
6. `make stop` / `make start` / `make destroy` — gestión del ciclo de vida del clúster.
