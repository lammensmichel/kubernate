#!/bin/bash

USER_NAME="myusercrt"  # Remplacez par le nom d'utilisateur souhaité

echo "1. Génération de la clé privée..."
openssl genrsa -out "${USER_NAME}.key" 3072
echo "Clé privée générée : ${USER_NAME}.key"

echo "2. Génération de la demande de signature de certificat (CSR)..."
openssl req -new -key "${USER_NAME}.key" -out "${USER_NAME}.csr" -subj "/CN=${USER_NAME}"
echo "CSR générée : ${USER_NAME}.csr"

echo "3. Extraction et encodage de la CSR en base64..."
CSR_BASE64=$(cat "${USER_NAME}.csr" | base64 | tr -d "\n")
echo "CSR encodée en base64"

echo "4. Application de la demande de signature de certificat (CSR) à Kubernetes..."
kubectl apply -f - <<EOF
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: ${USER_NAME}
spec:
  request: ${CSR_BASE64}
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
  - client auth
EOF
echo "CSR appliquée à Kubernetes"

echo "5. Obtention de la liste des CSR (pour vérifier)..."
kubectl get csr
echo "Liste des CSR affichée"

echo "6. Approbation de la demande de signature de certificat..."
kubectl certificate approve ${USER_NAME}
echo "CSR approuvée"

echo "7. Obtention des détails de la CSR (pour vérifier)..."
kubectl get csr/"${USER_NAME}" -o yaml
echo "Détails de la CSR affichés"

echo "8. Extraction, décodage et enregistrement du certificat..."
kubectl get csr "${USER_NAME}" -o jsonpath='{.status.certificate}' | base64 -d > "${USER_NAME}.crt"
echo "Certificat extrait et enregistré : ${USER_NAME}.crt"

echo "9. Configuration de kubectl pour utiliser le nouveau certificat..."
kubectl config set-credentials "${USER_NAME}" --client-key="${USER_NAME}.key" --client-certificate="${USER_NAME}.crt" --embed-certs=true
echo "kubectl configuré avec le nouveau certificat"

echo "10. Configuration du contexte pour utiliser le nouvel utilisateur..."
kubectl config set-context "${USER_NAME}" --cluster=kubernetes --user="${USER_NAME}"
echo "Contexte configuré pour le nouvel utilisateur"

echo "11. Vérification de l'authentification..."
kubectl --context "${USER_NAME}" auth whoami
echo "Vérification de l'authentification terminée"



kubectl create role developer --verb=create --verb=get --verb=list --verb=update --verb=delete --resource=pods

kubectl create rolebinding developer-binding-myuser --role=developer --user=myuser