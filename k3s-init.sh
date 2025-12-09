#!/bin/bash
set -e

echo "Starting k3s installation at $(date)"

# Update system
sudo apt-get update
sudo apt-get upgrade -y

# Install dependencies
sudo apt-get install -y \
    curl \
    wget \
    git \
    jq \
    htop \
    awscli \
    net-tools

# System optimizations for k3s
sudo sysctl -w vm.overcommit_memory=1
sudo sysctl -w kernel.panic=10
sudo sysctl -w kernel.panic_on_oops=1

# Install k3s with minimal config
export K3S_KUBECONFIG_MODE="644"
export INSTALL_K3S_EXEC="server --disable traefik --disable servicelb --disable coredns-local"

echo "Downloading and installing k3s..."
curl -sfL https://get.k3s.io | sh -

# Wait for k3s to start
echo "Waiting for k3s to start..."
for i in {1..30}; do
    if sudo systemctl is-active --quiet k3s; then
        echo "k3s is running"
        break
    fi
    echo "Waiting for k3s... ($i/30)"
    sleep 2
done

# Wait for node ready
echo "Waiting for node to be ready..."
for i in {1..60}; do
    if sudo /usr/local/bin/k3s kubectl get nodes | grep -q " Ready "; then
        echo "Node is ready"
        break
    fi
    echo "Waiting for node ready... ($i/60)"
    sleep 2
done

# Copy kubeconfig to ubuntu user
sudo cp /etc/rancher/k3s/k3s.yaml /home/ubuntu/kubeconfig
sudo chown ubuntu:ubuntu /home/ubuntu/kubeconfig
sudo chmod 644 /home/ubuntu/kubeconfig

# Create namespace
sudo /usr/local/bin/k3s kubectl create namespace capstone || true

# Install metrics-server for scaling
echo "Installing metrics-server..."
sudo /usr/local/bin/k3s kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml || true

echo "k3s installation completed at $(date)"
sudo systemctl status k3s