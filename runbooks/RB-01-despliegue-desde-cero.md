# RB-01: Despliegue desde cero

## Despliegue
    cp .env.example .env
    make cluster secret deploy test

## Comprobación
    kubectl get nodes
    kubectl get pods,pvc,ingress -n mini-nortelog

## Si un servicio no responde
    kubectl get events -n mini-nortelog --sort-by=.lastTimestamp
    kubectl logs -n mini-nortelog -l app=web --tail=50

## Si la descarga de imágenes es lenta
    make images
    make deploy

## Parar, arrancar o borrar
    make stop
    make start
    make destroy

`make destroy` borra también los datos de PostgreSQL.

## Contraseña
PostgreSQL solo lee POSTGRES_PASSWORD al crear la base de datos. En una ya creada hay que usar ALTER USER.
