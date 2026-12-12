
# mini-nortelog-k8s

Versión reducida de los servicios de la empresa ficticia NorteLog, desplegada en un clúster local de Kubernetes con k3d.

[![CI](https://github.com/daniarias200717-lang/mini-nortelog-k8s/actions/workflows/ci.yml/badge.svg)](https://github.com/daniarias200717-lang/mini-nortelog-k8s/actions/workflows/ci.yml)

> Local Kubernetes lab on k3d with a website, a tracking service, PostgreSQL and Adminer.
> Traefik Ingress, Kustomize manifests and a Makefile manage the whole lifecycle.
> GitHub Actions deploys it on a clean cluster on every push and pull request.

## Arquitectura

### Exterior

```mermaid
flowchart LR
  W[Navegador en Windows] --> P[WSL2 Ubuntu<br>puerto 8080]
  subgraph Docker[Contenedores de k3d]
    LB[loadbalancer<br>puerto 80] --> S[server-0]
    LB --> A0[agent-0]
    LB --> A1[agent-1]
  end
  P --> LB
```

### Interior del clúster

```mermaid
flowchart LR
  I[Ingress Traefik] --> SW[Service web] --> PW[Pods web x2]
  I --> SE[Service envios] --> PE[Pods envios x3]
  I --> SA[Service adminer] --> PA[Pod adminer]
  PA --> SP[Service postgres] --> PP[Pod postgres]
  DW[Deployment web] -.-> PW
  DE[Deployment envios] -.-> PE
  DA[Deployment adminer] -.-> PA
  DP[Deployment postgres] -.-> PP
  CM[ConfigMap web-html] -.-> PW
  SEC[Secret postgres-secret] -.-> PP
  PVC[PVC postgres-pvc 1Gi] -.-> PP
```

## Tecnologías

| Herramienta | Para qué se usa |
|---|---|
| Docker | Ejecuta los nodos del clúster como contenedores |
| k3d | Crea y gestiona el clúster K3s en Docker |
| K3s v1.35.5 | Distribución ligera de Kubernetes |
| Traefik | Ingress: enruta según el nombre de host |
| local-path | Almacenamiento persistente local |
| nginx | Web corporativa |
| traefik/whoami | Simula el seguimiento de envíos |
| PostgreSQL | Base de datos |
| Adminer | Administración web de la base de datos |
| Kustomize | Agrupa y aplica los manifiestos |
| Make | Automatiza el ciclo de vida |
| GitHub Actions | Integración continua |

## Requisitos previos

Probado en WSL2 con Ubuntu. También se necesitan `make` y el puerto 8080 libre.

| Requisito | Versión probada |
|---|---|
| Docker | COMPLETAR |
| k3d | COMPLETAR |
| kubectl | COMPLETAR |

Memoria usada por el clúster: COMPLETAR.

## Cómo levantarlo

```bash
git clone https://github.com/daniarias200717-lang/mini-nortelog-k8s.git
cd mini-nortelog-k8s
cp .env.example .env
make cluster secret deploy test
```

- Web: http://web.nortelog.localhost:8080
- Envíos: http://envios.nortelog.localhost:8080
- Adminer: http://adminer.nortelog.localhost:8080

Otros comandos: `make images`, `make stop`, `make start` y `make destroy`.

## Estructura del repositorio

```text
mini-nortelog-k8s/
├── README.md
├── LICENSE
├── .gitignore
├── .env.example
├── Makefile
├── k3d/cluster.yaml
├── k8s/
│   ├── kustomization.yaml
│   ├── namespace.yaml
│   ├── web/
│   ├── envios/
│   ├── postgres/
│   ├── adminer/
│   └── ingress.yaml
├── docs/
│   ├── pruebas.md
│   └── adr/
├── runbooks/RB-01-despliegue-desde-cero.md
└── .github/workflows/ci.yml
```

## Pruebas realizadas

Autorreparación, reparto de carga, escalado, actualización y vuelta atrás, caída de un nodo, persistencia en tres niveles y reconstrucción total. Comandos y resultados en [docs/pruebas.md](docs/pruebas.md).

## Limitaciones

- **k3d:** todos los nodos son contenedores en un mismo equipo.
- **Un solo server:** el plano de control no tiene alta disponibilidad.
- **local-path:** los datos quedan ligados a un único nodo.
- **PostgreSQL:** una sola réplica y sin copias de seguridad.
- **Seguridad:** sin HTTPS; los Secrets no tienen cifrado adicional.

## Lo que he aprendido

He aprendido a definir un clúster y sus servicios como código y a automatizar su ciclo de vida con un Makefile.
También a separar las credenciales del repositorio y a comprobar la diferencia entre reiniciar un Pod y destruir el clúster.
Como mejoras, añadiría copias de seguridad de PostgreSQL, HTTPS y más de un nodo server.

## Autor y licencia

Daniel Arias González. Licencia [MIT](LICENSE).

Proyecto formativo basado en una empresa ficticia.



