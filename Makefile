CLUSTER_NAME := mini-nortelog
CLUSTER_CONFIG := k3d/cluster.yaml
NAMESPACE := mini-nortelog
ENV_FILE := .env

IMAGES := \
	nginx:1.27.3-alpine \
	traefik/whoami:v1.10.3 \
	postgres:16.6-alpine \
	adminer:4.8.1

.PHONY: cluster secret deploy test images stop start destroy

cluster:
	k3d cluster create --config $(CLUSTER_CONFIG)

secret:
	@test -f $(ENV_FILE) || (echo "Falta $(ENV_FILE). Copia .env.example a .env" && exit 1)
	kubectl create namespace $(NAMESPACE) --dry-run=client -o yaml | kubectl apply -f -
	kubectl create secret generic postgres-secret \
		--namespace $(NAMESPACE) \
		--from-env-file=$(ENV_FILE) \
		--dry-run=client -o yaml | kubectl apply -f -

deploy:
	kubectl apply -k k8s/
	kubectl rollout status deployment/web -n $(NAMESPACE) --timeout=300s
	kubectl rollout status deployment/envios -n $(NAMESPACE) --timeout=300s
	kubectl rollout status deployment/postgres -n $(NAMESPACE) --timeout=300s
	kubectl rollout status deployment/adminer -n $(NAMESPACE) --timeout=300s

test:
	curl -sf --retry 30 --retry-delay 5 --retry-all-errors -H "Host: web.nortelog.localhost" http://localhost:8080 | grep -qi "NorteLog"
	curl -sf --retry 30 --retry-delay 5 --retry-all-errors -H "Host: envios.nortelog.localhost" http://localhost:8080 | grep -qi "Hostname:"
	curl -sf --retry 30 --retry-delay 5 --retry-all-errors -H "Host: adminer.nortelog.localhost" http://localhost:8080 | grep -qi "Adminer"

images:
	for img in $(IMAGES); do \
		docker pull $$img; \
	done
	docker save --platform linux/amd64 $(IMAGES) -o images.tar
	k3d image import images.tar -c $(CLUSTER_NAME)
	rm images.tar

stop:
	k3d cluster stop $(CLUSTER_NAME)

start:
	k3d cluster start $(CLUSTER_NAME)

destroy:
	k3d cluster delete $(CLUSTER_NAME)
