# create en dur 
#kubectl set image deployment/nginx-deployment nginx=nginx-helloworld2
#kubectl rollout status deployment/nginx-deployment
#kubectl rollout restart deployment/nginx-deployment  pour forcer un redemarage 

# minikube image list   minikube ssh -- docker images  
# minikube ssh docker rmi nginx-helloworld3:latest  
# minikube image load nginx-helloworld2      // minikube ssh -- docker rm nginx-helloworld2  
# kubectl get pods --show-labels
# kubectl get pods -o wide
# kubectl rollout undo deployment/nginx-deployment
#kubectl get pods -o custom-columns="NAME:.metadata.name,READY:.status.containerStatuses[*].ready,STATUS:.status.phase,RESTARTS:.status.containerStatuses[*].restartCount,AGE:.metadata.creationTimestamp,IP:.status.podIP,NODE:.spec.nodeName,IMAGE:.spec.containers[*].image,LABELS:.metadata.labels.app"

#docker build -t <your-dockerhub-username>/nginx-helloworld2 .
#docker push <your-dockerhub-username>/nginx-helloworld2
# kubectl set image deployment/nginx-deployment nginx=<your-dockerhub-username>/nginx-helloworld2 --record
# kubectl rollout status deployment/nginx-deployment
# kubectl rollout undo deployment/nginx-deployment

# si pas la bonne image 
#kubectl rollout restart deployment/nginx-deployment
#kubectl set image deployment/nginx-deployment nginx=nginx-helloworld2
# kubectl delete pod nginx-1 nginx-2

# kubectl exec -it <nom-du-pod> -- printenv


# registy docker 

#minikube addons enable registry
#minikube ip
#kubectl get svc -n kube-system | grep registry
#docker tag nginx-helloworld2 192.168.49.2:5000/nginx-helloworld2
#docker push 192.168.49.2:5000/nginx-helloworld2




##note v2 


docker build -t angular-app ./frontend/my-angular-app
docker run -p 8080:80 angular-app

kubectl get svc angular-frontend-service



# note training 


## pod 
kubectl run nginx-pod --image=nginx:1.22.1 --port=80 \
--dry-run=client -o yaml > nginx-pod.yaml # commande line to yaml

kubectl run nginx-pod --image=nginx:1.22.1 --port=80 \
--dry-run=client -o json > nginx-pod.json # commande ligne to json

kubectl create -f nginx-pod.yaml
kubectl create -f nginx-pod.json



## deployment

kubectl create -f def-deploy.yaml


kubectl create deployment nginx-deployment \
--image=nginx:1.20.2 --port=80 --replicas=3



kubectl create deployment nginx-deployment \
--image=nginx:1.20.2 --port=80 --replicas=3 \
--dry-run=client -o yaml > nginx-deploy.yaml

kubectl create deployment nginx-deployment \
--image=nginx:1.20.2 --port=80 --replicas=3 \
--dry-run=client -o json > nginx-deploy.json


kubectl create -f nginx-deploy.yaml
kubectl create -f nginx-deploy.json


 kubectl apply -f nginx-deploy.yaml --record
 kubectl get deployments
 kubectl get deploy -o wide
 kubectl scale deploy nginx-deployment --replicas=4
 kubectl get deploy nginx-deployment -o yaml
 kubectl get deploy nginx-deployment -o json
 kubectl describe deploy nginx-deployment
 kubectl rollout status deploy nginx-deployment
 kubectl rollout history deploy nginx-deployment
 kubectl rollout history deploy nginx-deployment --revision=1
 kubectl set image deploy nginx-deployment nginx=nginx:1.21.5 --record
 kubectl rollout history deploy nginx-deployment --revision=2
 kubectl rollout undo deploy nginx-deployment --to-revision=1
 kubectl get all -l app=nginx -o wide
 kubectl delete deploy nginx-deployment
 kubectl get deploy,rs,po -l app=nginx


 ## DaemonSets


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



 ## Authentication, Authorization, Admission Control

###  RBAC roles

apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: lfs158
  name: pod-reader
rules:
- apiGroups: [""] # "" indicates the core API group
  resources: ["pods"]
  verbs: ["get", "watch", "list"]



 apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: cluster-admin
rules:
- apiGroups:
  - '*' # All API groups
  resources:
  - '*' # All resources
  verbs:
  - '*' # All operations
- nonResourceURLs:
  - '*' # All non resource URLs, such as "/healthz"
  verbs:
  - '*' # All operations

### RBAC RoleBinding


apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: pod-read-access
  namespace: lfs158
subjects:
- kind: User
  name: bob
  apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io



  apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: cluster-admin
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
- apiGroup: rbac.authorization.k8s.io
  kind: Group
  name: system:admins


  kubectl config view 
  kubectl create namespace lfs158

  ~/rbac$ cat bob.csr | base64 | tr -d '\n','%'
  ~/rbac$ vim signing-request.yaml
  ~/rbac$ kubectl create -f signing-request.yaml 
  ~/rbac$ kubectl get csr
  ~/rbac$ kubectl certificate approve bob-csr
  ~/rbac$ kubectl get csr

kubectl get csr bob-csr \
  -o jsonpath='{.status.certificate}' | \
  base64 -d > bob.crt

kubectl config set-credentials bob \
  --client-certificate=bob.crt --client-key=bob.key

kubectl config set-context bob-context \
  --cluster=minikube --namespace=lfs158 --user=bob

kubectl config view


### test roles

kubectl -n lfs158 create deployment nginx --image=nginx:alpine
kubectl --context=bob-context get pods

### add roles

kubectl create -f role.yaml

kubectl -n lfs158 get roles
### rolebinding

kubectl create -f rolebinding.yaml

kubectl -n lfs158 get rolebindings
kubectl --context=bob-context get pods

### if need delete kubectl -n lfs158 delete rolebinding pod-read-access


## controleur d'admission 

kubectl -n kube-system describe pod kube-apiserver-minikube | grep -i admission

kubectl run admitted --image=nginx --image-pull-policy=IfNotPresent

kubectl get pod admitted -o yaml | grep -i imagepull




## service 

kubectl create -f frontend-svc.yaml

 kubectl expose deploy frontend --name=frontend-svc \
--port=80 --target-port=5000


kubectl create service clusterip frontend \
--tcp=80:5000 --dry-run=client -o yaml \
| sed 's/name: frontend/name: frontend-svc/g' \
| kubectl apply -f -


kubectl get service,endpoints frontend-svc
kubectl get svc,ep frontend-svc



kubectl exec client-app-pod-name -c client-container-name -- /bin/sh -c curl -s frontend-svc:80


kubectl expose deploy frontend --name=frontend-svc \
--port=80 --target-port=5000 --type=NodePort 


kubectl create service nodeport frontend-svc \
--tcp=80:5000 --node-port=32233


##  port-forward

kubectl port-forward deploy/frontend 8080:5000 

kubectl port-forward frontend-77cbdf6f79-qsdts 8080:5000 

kubectl port-forward svc/frontend-svc 8080:80


## dashbord

minikube dashboard