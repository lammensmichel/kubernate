#!/bin/bash


eval $(minikube docker-env)


# 🚀 Démarrage du cluster Minikube
echo "Démarrage du cluster Minikube..."
minikube start --driver=docker

# 🎨 Créer l'application Angular si elle n'existe pas
if [ ! -d "./frontend/my-angular-app" ]; then
  echo "Création d'une nouvelle application Angular..."
  cd frontend
  ng new my-angular-app --routing=false --style=css
  cd ..
else
  echo "L'application Angular existe déjà. Passage à l'étape suivante..."
fi

# 🛠 Construire l'application Angular dans Docker
echo "Construction de l'application Angular dans Docker..."
docker build -t angular-app ./frontend/my-angular-app

# 🚀 Déployer les composants sur Kubernetes

# Activation de l'addon Ingress
echo "Activation de l'addon Ingress..."
bash ./ingress/deploy_ingress.sh

# Déploiement de PostgreSQL
echo "Déploiement de PostgreSQL..."
bash ./postgres/deploy_postgres.sh

# Déploiement du backend Node.js
echo "Déploiement du backend Node.js..."
bash ./backend/deploy_backend.sh

# Déploiement du frontend Angular
echo "Déploiement du frontend Angular..."
kubectl apply -f ./frontend/angular-deployment.yaml

# Configuration de Nginx & Ingress
echo "Configuration de Nginx & Ingress..."
bash ./nginx/deploy_nginx.sh

# ✅ Terminé ! 
echo "Déploiement complet terminé avec succès !"

# Liste des services pour vérifier
echo "Voici la liste des services déployés dans Minikube :"
minikube service list

echo "🧹 Pour nettoyer le cluster, utilisez ./cleanup.sh"

kubectl expose deployment angular-frontend --type=NodePort --port=80