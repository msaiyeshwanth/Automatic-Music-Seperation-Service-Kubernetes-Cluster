#!/bin/sh
#
# You can use this script to launch Redis and minio on Kubernetes
# and forward their connections to your local computer. That means
# you can then work on your worker-server.py and rest-server.py
# on your local computer rather than pushing to Kubernetes with each change.
#
# To kill the port-forward processes us e.g. "ps augxww | grep port-forward"
# to identify the processes ids

# Applying Redis configurations
kubectl apply -f redis/redis-deployment.yaml
kubectl apply -f redis/redis-service.yaml

# Deploying logging service
kubectl apply -f logs/logs-deployment.yaml

# Setting up MinIO with Helm
helm repo add minio https://charts.min.io/
helm repo update
helm repo add bitnami https://charts.bitnami.com/bitnami
helm install -f ./minio/minio-config.yaml -n minio-ns --create-namespace minio-proj bitnami/minio

# Applying REST and worker services
kubectl apply -f rest/rest-deployment.yaml
kubectl apply -f rest/rest-service.yaml
kubectl apply -f rest/rest-ingress.yaml

kubectl apply -f worker/worker-deployment.yaml
#kubectl apply -f minio/minio-external-service.yaml

# Port-forward the REST, Minio and Redis services to your local machine
kubectl port-forward service/rest-service 5000:5000

kubectl port-forward service/redis 6379:6379 &

# If you're using minio from the kubernetes tutorial this will forward those
kubectl port-forward -n minio-ns --address 0.0.0.0 service/minio-proj 9000:9000 &
kubectl port-forward -n minio-ns --address 0.0.0.0 service/minio-proj 9001:9001 &