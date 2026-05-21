#!/bin/bash

# Déploiement du backend Node.js
kubectl apply -f ./backend/backend-deployment.yaml
kubectl apply -f ./backend/backend-service.yaml

minikube service nodejs-backend-service
