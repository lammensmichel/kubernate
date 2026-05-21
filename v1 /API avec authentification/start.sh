#!/bin/bash

export TOKEN=$(kubectl create token default)

kubectl create clusterrole api-access-root --verb=get --non-resource-url=/*

kubectl create clusterrolebinding api-access-root --clusterrole api-access-root --serviceaccount=default:default

export APISERVER=$(kubectl config view | grep https | cut -f 2- -d ":" | tr -d " ")

echo $APISERVER


echo $APISERVER


# curl $APISERVER --header "Authorization: Bearer $TOKEN" --insecure

# curl $APISERVER/api/v1 --header "Authorization: Bearer $TOKEN" --insecure

# curl $APISERVER/apis/apps/v1 --header "Authorization: Bearer $TOKEN" --insecure

# curl $APISERVER/healthz --header "Authorization: Bearer $TOKEN" --insecure

# curl $APISERVER/metrics --header "Authorization: Bearer $TOKEN" --insecure

 curl $APISERVER --cert encoded-cert --key encoded-key --cacert encoded-ca

