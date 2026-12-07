# Runbook: Operacion y Recuperacion - mini-nortelog

Guia operativa para comprobar, escalar y recuperar los servicios de mini-nortelog en el cluster local k3d (1 server, 2 agents, Traefik y local-path).

## 1. Comprobacion del estado del cluster y servicios
kubectl get nodes
kubectl get all,pvc,ingress -n mini-nortelog
make test

## 2. Diagnostico cuando un servicio no responde
docker ps --format "table {{.Names}}\t{{.Ports}}"
kubectl get events -n mini-nortelog --sort-by='.lastTimestamp'
kubectl logs -n mini-nortelog -l app=web --tail=50
kubectl logs -n mini-nortelog -l app=envios --tail=50
kubectl logs -n mini-nortelog -l app=postgres --tail=50
kubectl describe ingress nortelog-ingress -n mini-nortelog

## 3. Escalado de replicas en envios
kubectl scale deployment/envios -n mini-nortelog --replicas=5
kubectl rollout status deployment/envios -n mini-nortelog --timeout=120s
kubectl get pods -n mini-nortelog -l app=envios

kubectl scale deployment/envios -n mini-nortelog --replicas=3
kubectl rollout status deployment/envios -n mini-nortelog --timeout=120s

## 4. Recuperacion de PostgreSQL y verificacion de PVC
kubectl delete pod -n mini-nortelog -l app=postgres
kubectl rollout status deployment/postgres -n mini-nortelog --timeout=120s
kubectl get pods,pvc -n mini-nortelog -l app=postgres

## 5. Rotacion de credenciales desde .env
make secret
kubectl rollout restart deployment/postgres -n mini-nortelog
kubectl rollout status deployment/postgres -n mini-nortelog --timeout=120s

## 6. Parar, arrancar o recrear el entorno
make stop
make start
make test

make destroy
make cluster
make secret
make deploy
make test
