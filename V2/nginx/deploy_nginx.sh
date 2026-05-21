#!/bin/bash

# Déploiement de Nginx en reverse proxy
kubectl apply -f ./nginx/nginx-deployment.yaml
kubectl apply -f ./nginx/nginx-service.yaml
