#!/bin/bash

eval $(minikube docker-env)

export NGINX_IMAGE=nginx-helloworld4

echo "update env varriable"
kubectl create configmap nginx-config --from-literal=NGINX_IMAGE=$NGINX_IMAGE -o yaml --dry-run=client | kubectl apply -f -

echo "start build docker "
docker build -t "${NGINX_IMAGE}"  .
echo "finish build docker "
minikube image list

echo "start update pod"
kubectl set image deployment/nginx-deployment nginx="${NGINX_IMAGE}"
kubectl rollout status deployment/nginx-deployment

echo "start update service"


echo "finish upadate pod"
kubectl get pods -o custom-columns="NAME:.metadata.name,READY:.status.containerStatuses[*].ready,STATUS:.status.phase,RESTARTS:.status.containerStatuses[*].restartCount,AGE:.metadata.creationTimestamp,IP:.status.podIP,NODE:.spec.nodeName,IMAGE:.spec.containers[*].image,LABELS:.metadata.labels.app"


