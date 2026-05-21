#!/bin/bash

# start  minikube
echo "start minikube"
 ## minikube start
echo "minikube is start"

export NGINX_IMAGE=nginx-helloworld3

echo "create configmap"
# Vérifie si le ConfigMap existe déjà
kubectl get configmap nginx-config > /dev/null 2>&1

# Si le ConfigMap n'existe pas, il sera créé, sinon il sera mis à jour


if [ $? -eq 0 ]; then
  echo "Le ConfigMap nginx-config existe déjà. Mise à jour..."
  # kubectl create configmap nginx-config --from-literal=NGINX_IMAGE=$NGINX_IMAGE -o yaml --dry-run=client | kubectl apply -f -
else
  echo "Le ConfigMap nginx-config n'existe pas. Création..."
  kubectl create -f nginx-ConfigMap.yaml
# kubectl create configmap nginx-config --from-literal=NGINX_IMAGE=$NGINX_IMAGE
fi

# Affichage du ConfigMap pour vérifier
echo "configmap is create"
kubectl get configmap nginx-config -o yaml

# nginx-pods
echo "start pods"
kubectl apply -f nginx-pods.yaml
kubectl get pods
echo "wait start pods "
kubectl wait --for=condition=ready pod -l app=nginx --timeout=20s
echo "pods is start"
kubectl get pods -o custom-columns="NAME:.metadata.name,READY:.status.containerStatuses[*].ready,STATUS:.status.phase,RESTARTS:.status.containerStatuses[*].restartCount,AGE:.metadata.creationTimestamp,IP:.status.podIP,NODE:.spec.nodeName,IMAGE:.spec.containers[*].image,LABELS:.metadata.labels.app"


# nginx-deployment
echo "start deployment"
kubectl apply -f nginx-deployment.yaml
echo "deployment is start"

# nginx-service
echo "start service"
kubectl apply -f nginx-service.yaml
minikube service nginx-service --url
echo "service is start"


# all config 
kubectl get all
