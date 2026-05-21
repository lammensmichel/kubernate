#!/bin/bash

# Déploiement du frontend Angular
kubectl apply -f ./frontend/angular-deployment.yaml
kubectl apply -f ./frontend/angular-service.yaml


minikube service angular-frontend-service