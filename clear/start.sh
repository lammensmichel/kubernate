#!/bin/bash


kubectl delete deployments --all
kubectl delete services --all
kubectl delete pods --all

kubectl delete replicaSets --all
kubectl delete configmaps --all
kubectl delete secrets --all
kubectl delete namespaces --all



minikube delete

minikube start

kubectl get all
