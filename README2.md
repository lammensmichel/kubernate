minikube start
minikube status
minikube dashboard

minikube profile

minikube ip
minikube service web-service
minikube service web-service --url

minikube -p minibox ip

kubectl config view

kubectl cluster-info

minikube dashboard

minikube addons enable metrics-server
minikube addons enable dashboard

kubectl proxy

kubectl get namespaces
kubectl create namespace new-namespace-name

# ls

kubectl get deployments
kubectl get replicasets
kubectl get pods
kubectl get deploy,rs,po
kubectl describe pod web-dash-74d8bd488f-dwbzz
kubectl get pods -L k8s-app,label2
kubectl get pods -l k8s-app=web-dash

kubectl get services
kubectl describe service web-service
kubectl get po -l app=nginx -o wide
kubectl get ep web-service
kubectl get po,ep -l app=nginx -o wide

# delete

kubectl delete deployments web-dash kubectl delete deployments web-dash and kubectl get replicasets

# deployment

kubectl create deployment webserver \
--image=nginx:alpine --replicas=3 --port=80 \
--dry-run=client -o yaml > webserver.yaml

kubectl apply -f webserver.yaml

kubectl create deployment webserver --image=nginx:alpine --replicas=3 --port=80

## deployment service

kubectl apply -f webserver-svc.yaml
kubectl expose deployment webserver --name=web-service --type=NodePort
kubectl port-forward svc/web-service 8080:80

kubectl expose deployment webserver --name=web-lb --type=LoadBalancer --port=8080
minikube tunnel
kubectl get services

## start liveness-exec

kubectl get pod liveness-exec -w
kubectl describe pod liveness-exec

...
livenessProbe:
httpGet:
path: /healthz
port: 8080
httpHeaders: - name: X-Custom-Header
value: Awesome
initialDelaySeconds: 15
periodSeconds: 5
...

...
livenessProbe:
tcpSocket:
port: 8080
initialDelaySeconds: 15
periodSeconds: 5
...

...
livenessProbe :
grpc :
port : 2379
initialDelaySeconds : 10
...

...
readinessProbe:
exec:
command: - cat - /tmp/healthy
initialDelaySeconds: 5
periodSeconds: 5
...

# Claims volumes

kubectl apply -f app-blue-shared-vol.yaml
kubectl expose deployement blue-ap --type=NodePort
kubectl get deploy,po,svc

# ConfigMap (var env)

kubectl create configmap my-config \
 --from-literal=key1=value1 \
 --from-literal=key2=value2

kubectl get configmaps my-config -o yaml

kubectl create -f customer1-configmap.yaml

kubectl create configmap permission-config \
 --from-file=<path/to/>permission-reset.properties

...
containers:

- name: myapp-full-container
  image: myapp
  envFrom: - configMapRef:
  name: full-config-map
  ...

...
containers:

- name: myapp-specific-container
  image: myapp
  env: - name: SPECIFIC_ENV_VAR1
  valueFrom:
  configMapKeyRef:
  name: config-map-1
  key: SPECIFIC_DATA - name: SPECIFIC_ENV_VAR2
  valueFrom:
  configMapKeyRef:
  name: config-map-2
  key: SPECIFIC_INFO
  ...

...
containers:

- name: myapp-vol-container
  image: myapp
  volumeMounts:
  - name: config-volume
    mountPath: /etc/config
    volumes:
- name: config-volume
  configMap:
  name: vol-config-map
  ...

  kubectl create configmap web-green-with-cm --from-file=green/index.html
  kubectl get cm
  kubectl describe cm web-green-with-cm
  kubectl apply -f web-green-with-cm.yaml
  kubectl expose deployment green-web --type=NodePort
  minikube service list
  minikube service green-web --url

# Secret

kubectl create secret generic my-password \
 --from-literal=password=mysqlpassword

kubectl get secret my-password

kubectl describe secret my-password

echo mysqlpassword | base64
echo "bXlzcWxwYXNzd29yZAo=" | base64 --decode

kubectl create -f mypass.yaml

echo -n 'bXlzcWxwYXNzd29yZAo=' > password.txt
kubectl create secret generic my-file-password \
 --from-file=password.txt

kubectl get secret my-file-password
kubectl describe secret my-file-password

....
spec:
containers:

- image: wordpress:4.7.3-apache
  name: wordpress
  env: - name: WORDPRESS_DB_PASSWORD
  valueFrom:
  secretKeyRef:
  name: my-password
  key: password
  ....

  ....
  spec:
  containers:
  - image: wordpress:4.7.3-apache
    name: wordpress
    volumeMounts:
    - name: secret-volume
      mountPath: "/etc/secret-data"
      readOnly: true
      volumes:
  - name: secret-volume
    secret:
    secretName: my-password
    ....

# Ingress

minikube addons enable ingress

## configmap

kubectl create configmap blue-html --from-literal=index.html="<h1>BLUE</h1>"
kubectl create configmap green-html --from-literal=index.html="<h1>GREEN</h1>"

## deployement/pod

kubectl apply -f blue-deployment.yaml
kubectl apply -f green-deployment.yaml

## service

kubectl apply -f webserver-blue-svc.yaml
kubectl apply -f webserver-green-svc.yaml

## ingress

kubectl create -f virtual-host-ingress.yaml
kubectl apply -f virtual-host-ingress.yaml

sudo vim /etc/hosts
192.168.99.100 blue.example.com green.example.com

minikube service ingress-nginx-controller -n ingress-nginx

kubectl patch svc ingress-nginx-controller -n ingress-nginx -p '{"spec":{"type":"LoadBalancer"}}'

## debug :

kubectl get svc
kubectl get pods --show-labels

kubectl describe ingress virtual-host-ingress
kubectl get pods -n ingress-nginx

## delete

kubectl delete svc ingress-nginx-controller -n ingress-nginx
kubectl delete deployment ingress-nginx-controller -n ingress-nginx

# Annotations

kubectl annotate pod mypod key1=value1 key2=value2

apiVersion: apps/v1
kind: Deployment
metadata:
name: webserver
annotations:
description: Deployment based PoC dates 2nd Mar'2022

kubectl run saved --image=nginx:alpine --save-config=true
kubectl get pod saved -o yaml

# Quota and Limits Management

kubectl autoscale deploy myapp --min=2 --max=10 --cpu-percent=80

## Security Contexts

apiVersion: v1
kind: Pod
metadata:
name: demo
spec:
securityContext:
runAsUser: 1000
runAsGroup: 3000
fsGroup: 2000
volumes:

- name: vol
  emptyDir: {}
  containers:
- name: busy
  image: busybox:1.28
  command: [ "sh", "-c", "sleep infinity" ]
  volumeMounts:
  - name: vol
    mountPath: /data/demo
    securityContext:
    allowPrivilegeEscalation: false

## Network Policies

apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
name: demo-netpol
namespace: default
spec:
podSelector:
matchLabels:
role: db
policyTypes:

- Ingress
- Egress
  ingress:
- from:
  - namespaceSelector:
    matchLabels:
    project: myproject
  - podSelector:
    matchLabels:
    role: frontend
    ports:
  - protocol: TCP
    port: 6379
    egress:
- to:
  - ipBlock:
    cidr: 10.0.0.0/24
    ports:
  - protocol: TCP
    port: 5978

## Monitoring, Logging, and Troubleshooting

Kubernetes Metrics Serve

kubectl logs pod-name
kubectl logs pod-name container-name
kubectl logs pod-name container-name -p

kubectl exec pod-name -- ls -la /
kubectl exec pod-name -c container-name -- env
kubectl exec pod-name -c container-name -it -- /bin/sh

kubectl get events
kubectl events
kubectl describe pod pod-name

## package

https://helm.sh/

## Mesh

Consul par HashiCorp
Istio est l'une des solutions de maillage de services les plus populaires, soutenue par Google, IBM et Lyft.
Kuma par Kong
Linkerd un projet CNCF
Cilium est un maillage de services basé sur eBPF.
Traefik Mesh par Containous , les développeurs ducontrôleur d'entrée proxy Traefik
Tanzu Service Mesh par VMware

## Application Deployment Strategies

kubectl apply -f canary-svc.yaml
kubectl label pods webserver-blue-7dc98b688d-h9227 type=canary

spec:
replicas: 1
selector:
matchLabels:
app: webserver-blue
template:
metadata:
labels:
app: webserver-blue
type: canary # <-- C'est ici qu'il faut l'ajouter
spec:
containers: - name: webserver
image: ...

# pod

kubectl create -f def-pod.yaml

kubectl run nginx-pod --image=nginx:1.22.1 --port=80 \
--dry-run=client -o yaml > nginx-pod.yaml

kubectl run nginx-pod --image=nginx:1.22.1 --port=80 \
--dry-run=client -o json > nginx-pod.json

kubectl create -f nginx-pod.yaml
kubectl create -f nginx-pod.json

kubectl apply -f nginx-pod.yaml
kubectl get pods
kubectl get pod nginx-pod -o yaml
kubectl get pod nginx-pod -o json
kubectl describe pod nginx-pod
kubectl delete pod nginx-pod

# replicasets

kubectl create -f redis-rs.yaml

kubectl apply -f redis-rs.yaml
kubectl get replicasets
kubectl get rs
kubectl scale rs frontend --replicas=4
kubectl get rs frontend -o yaml
kubectl get rs frontend -o json
kubectl describe rs frontend
kubectl delete rs frontend

# Deployments

kubectl create -f def-deploy.yaml

kubectl create deployment nginx-deployment \
--image=nginx:1.20.2 --port=80 --replicas=3 \
--dry-run=client -o yaml > nginx-deploy.yaml

kubectl create deployment nginx-deployment \
--image=nginx:1.20.2 --port=80 --replicas=3 \
--dry-run=client -o json > nginx-deploy.json

kubectl create -f nginx-deploy.yaml
kubectl create -f nginx-deploy.json

$ kubectl apply -f nginx-deploy.yaml --record
$ kubectl get deployments
$ kubectl get deploy -o wide
$ kubectl scale deploy nginx-deployment --replicas=4
$ kubectl get deploy nginx-deployment -o yaml
$ kubectl get deploy nginx-deployment -o json
$ kubectl describe deploy nginx-deployment
$ kubectl rollout status deploy nginx-deployment
$ kubectl rollout history deploy nginx-deployment
$ kubectl rollout history deploy nginx-deployment --revision=1
$ kubectl set image deploy nginx-deployment nginx=nginx:1.21.5 --record
$ kubectl rollout history deploy nginx-deployment --revision=2
$ kubectl rollout undo deploy nginx-deployment --to-revision=1
$ kubectl get all -l app=nginx -o wide
$ kubectl delete deploy nginx-deployment
$ kubectl get deploy,rs,po -l app=nginx

# DaemonSets (fluentd-ds.yaml)

kubectl create -f fluentd-ds.yaml

kubectl apply -f fluentd-ds.yaml --record
kubectl get daemonsets
kubectl get ds -o wide
kubectl get ds fluentd-agent -o yaml
kubectl get ds fluentd-agent -o json
kubectl describe ds fluentd-agent
kubectl rollout status ds fluentd-agent
kubectl rollout history ds fluentd-agent
kubectl rollout history ds fluentd-agent --revision=1
kubectl set image ds fluentd-agent fluentd=quay.io/fluentd_elasticsearch/fluentd:v4.6.2 --record
kubectl rollout history ds fluentd-agent --revision=2
kubectl rollout undo ds fluentd-agent --to-revision=1
kubectl get all -l k8s-app=fluentd-agent -o wide
kubectl delete ds fluentd-agent
kubectl get ds,po -l k8s-app=fluentd-agent

# Authentication, Authorization, Admission Control

kubectl config view

kubectl config set-credentials bob \
 --client-certificate=bob.crt --client-key=bob.key

kubectl config set-context bob-context \
 --cluster=minikube --namespace=lfs158 --user=bob

kubectl config view

kubectl create -f role.yaml

kubectl -n lfs158 get roles

kubectl create -f rolebinding.yaml

kubectl -n lfs158 get rolebindings

kubectl --context=bob-context get pods

# services

kubectl create -f frontend-svc.yaml

ubectl expose deploy frontend --name=frontend-svc \
--port=80 --target-port=5000

kubectl create service clusterip frontend \
--tcp=80:5000 --dry-run=client -o yaml \
| sed 's/name: frontend/name: frontend-svc/g' \
| kubectl apply -f -

$ kubectl get service,endpoints frontend-svc
$ kubectl get svc,ep frontend-svc

# kube-proxy

kubectl exec client-app-pod-name -c client-container-name -- /bin/sh -c curl -s frontend-svc:80

$ kubectl expose deploy frontend --name=frontend-svc \
--port=80 --target-port=5000 --type=NodePort

$ kubectl create service nodeport frontend-svc \
--tcp=80:5000 --node-port=32233

# Port Forwarding

kubectl port-forward deploy/frontend 8080:5000

kubectl port-forward frontend-77cbdf6f79-qsdts 8080:5000

kubectl port-forward svc/frontend-svc 8080:80

# Kubernetes Community

Native Essentials (LFS250) et l'examen Kubernetes and Cloud Native Associate (KCNA)
