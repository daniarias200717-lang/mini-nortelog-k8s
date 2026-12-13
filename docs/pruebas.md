# Pruebas

## 1. Autorreparación
    kubectl delete pod <pod-web> -n mini-nortelog
Resultado: se borró web-767b484b56-c4p2z y a los 9 s ya estaba Running web-767b484b56-nvrlc.

![Prueba 1](img/prueba1-1.png)

## 2. Reparto de carga
    for i in $(seq 10); do curl -s -H "Host: envios.nortelog.localhost" http://localhost:8080 | grep Hostname; done
Resultado: las 10 peticiones se repartieron entre los Pods qfqf9 y m8wvd.

![Prueba 2](img/prueba2-1.png)

## 3. Escalado
    kubectl scale deploy/envios -n mini-nortelog --replicas=5
    kubectl scale deploy/envios -n mini-nortelog --replicas=2
Resultado: pasó a 5 Pods Running y después a 2.

![Prueba 3](img/prueba3-1.png)

## 4. Actualización y vuelta atrás
    kubectl set image deploy/envios whoami=traefik/whoami:v1.11.0 -n mini-nortelog
    kubectl rollout status deploy/envios -n mini-nortelog
    kubectl rollout undo deploy/envios -n mini-nortelog
Resultado: actualización progresiva y vuelta a la v1.10.3.

![Prueba 4](img/prueba4-1.png)

## 5. Caída de un nodo
    k3d node stop k3d-mini-nortelog-agent-1
    kubectl get pods -n mini-nortelog -o wide -w
    k3d node start k3d-mini-nortelog-agent-1
Resultado: con el nodo parado, web y envios respondian (200) y Adminer daba 503. Unos minutos despues se crearon Pods nuevos en otros nodos y las tres URLs respondian. PostgreSQL quedo en Pending porque su volumen local-path esta en agent-1.

![Prueba 5](img/prueba5-1.png)

## 6. Persistencia (tabla envios con 3 filas)
| Caso | Acción | ¿Sobreviven los datos? |
|---|---|---|
| a | Borrar el Pod de PostgreSQL | Sí |
| b | make stop y make start | Sí |
| c | make destroy y volver a desplegar | No: relation "envios" does not exist |

local-path guarda los datos dentro del nodo, que es un contenedor Docker. Al destruir el clúster se borran los nodos y sus volúmenes.

![Prueba 6](img/prueba6-1.png)

![Prueba 6](img/prueba6-2.png)

## 7. Reconstrucción total
    make destroy
    time make cluster images secret deploy test
Resultado: las tres URLs funcionando en 4 min 59 s. Sin make images, PostgreSQL superaba el tiempo de espera al descargar la imagen.

![Prueba 7](img/prueba7-1.png)

![Prueba 7](img/prueba7-2.png)

