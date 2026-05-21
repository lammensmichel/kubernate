# Suppression des déploiements et services
echo "🧹 Nettoyage des déploiements et services..."
kubectl delete -f ./postgres/postgres-deployment.yaml
kubectl delete -f ./postgres/postgres-service.yaml
kubectl delete -f ./backend/backend-deployment.yaml
kubectl delete -f ./backend/backend-service.yaml
kubectl delete -f ./frontend/angular-deployment.yaml
kubectl delete -f ./frontend/angular-service.yaml
kubectl delete -f ./nginx/nginx-deployment.yaml
kubectl delete -f ./nginx/nginx-service.yaml
kubectl delete -f ./ingress/ingress.yaml

# Attente pour que Kubernetes termine la suppression
echo "⏳ Attente que Kubernetes supprime les ressources..."
sleep 10

# Suppression des PVCs
echo "🧹 Suppression des PVCs..."
kubectl delete pvc postgres-pvc

# Suppression des secrets
echo "🧹 Suppression des secrets..."
kubectl delete secret postgres-secret

# Suppression des ConfigMaps
echo "🧹 Suppression des ConfigMaps..."
kubectl delete configmap angular-config

# Vérification des services restants
echo "🔍 Services restants :"
kubectl get svc

echo "✅ Cluster nettoyé avec succès !"
