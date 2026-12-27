#!/usr/bin/env bash
set -euo pipefail

# define paths and configurations
KUBE_DIR="~/.kube"
KUBECONFIG_PATH="${KUBE_DIR}/k3s-local.yaml"
SSH_USER="ubuntu" # defined in infra cloud-init-k3s-server.yaml

# 1. read vm ip from terraform output in 01-infra
echo "read vm ip from 01-infra..."
VM_IP=$(terraform -chdir=01-infra output -raw vm_ip)

if [ -z "VM_IP" ]; then
    echo "Error: unable to determine vm ip." >&2
    exit 1
fi

# 2. create destination directory
mkdir -p "${KUBE_DIR}"

# 3. get kubeconfig via ssh (with sudo cat, if file is root read only on vm)
ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile/dev/null \
"${SSH_USER}@${VM_IP}" "sudo cat /etc/rancher/k3s/k3s.yaml" > "${KUBECONFIG_PATH}"

# 4. replace 127.0.0.1 with real vm ip
sed -i "s/127.0.0.1/${VM_IP}/g" "${KUBECONFIG_PATH}"

# 5. set restrictive file permissions
chmod 600 "${KUBECONFIG_PATH}"

echo "Done! Kubeconfig saved in: ${KUBECONFIG_PATH}"