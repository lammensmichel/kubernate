#!/bin/bash

# Déploiement de PostgreSQL dans Kubernetes
kubectl apply -f ./postgres/postgres-deployment.yaml
kubectl apply -f ./postgres/postgres-service.yaml
