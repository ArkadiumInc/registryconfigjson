# Azure Container Registry (ACR) Guide

## Overview

This chart is specifically optimized for working with multiple Azure Container Registry (ACR) instances. It supports both traditional username/password authentication and the modern approach with Azure Workload Identity.

## Authentication Methods

### 1. Traditional Authentication (Username/Password)

```yaml
registries:
  acr-production:
    enabled: true
    namespace: production
    secretName: acr-production-secret
    username: "your-acr-username"
    password: "your-acr-password"
    email: "devops@your-company.com"
    registry: "your-acr.azurecr.io"
```

### 2. Azure Workload Identity (Recommended)

```yaml
registries:
  acr-production:
    enabled: true
    namespace: production
    secretName: acr-production-secret
    username: "00000000-0000-0000-0000-000000000000"  # Client ID
    password: ""  # Пустой для Workload Identity
    email: "devops@your-company.com"
    registry: "your-acr.azurecr.io"
```

## Automatic Credential Retrieval

### Bash (Linux/macOS)

```bash
# Set execute permissions
chmod +x scripts/get-acr-credentials.sh

# Get credentials
./scripts/get-acr-credentials.sh myacr myresourcegroup
```

### PowerShell (Windows)

```powershell
# Get credentials
.\scripts\Get-AcrCredentials.ps1 -AcrName "myacr" -ResourceGroup "myresourcegroup"
```

## Configuration Examples

### Multiple ACR for Different Environments

```yaml
# values-multiple-acr.yaml
registries:
  # Production ACR
  acr-prod:
    enabled: true
    namespace: production
    secretName: acr-prod-secret
    username: "prod-acr-user"
    password: "prod-acr-password"
    email: "devops@your-company.com"
    registry: "prod-acr.azurecr.io"
    
  # Staging ACR
  acr-staging:
    enabled: true
    namespace: staging
    secretName: acr-staging-secret
    username: "staging-acr-user"
    password: "staging-acr-password"
    email: "devops@your-company.com"
    registry: "staging-acr.azurecr.io"
    
  # Development ACR
  acr-dev:
    enabled: true
    namespace: development
    secretName: acr-dev-secret
    username: "dev-acr-user"
    password: "dev-acr-password"
    email: "devops@your-company.com"
    registry: "dev-acr.azurecr.io"
```

### ACR with Azure Workload Identity

```yaml
# values-workload-identity.yaml
registries:
  acr-prod:
    enabled: true
    namespace: production
    secretName: acr-prod-secret
    username: "00000000-0000-0000-0000-000000000000"  # Client ID
    password: ""
    email: "devops@your-company.com"
    registry: "prod-acr.azurecr.io"

rbac:
  enabled: true
  serviceAccount:
    create: true
    name: "acr-workload-identity"
    annotations:
      azure.workload.identity/client-id: "00000000-0000-0000-0000-000000000000"
      azure.workload.identity/tenant-id: "00000000-0000-0000-0000-000000000000"
```

## Installation and Usage

### 1. Prepare Configuration

```bash
# Copy example configuration
cp examples/multiple-acr-values.yaml my-acr-config.yaml

# Edit with your data
nano my-acr-config.yaml
```

### 2. Install Chart

```bash
# Install chart
helm install acr-secrets ./registryconfigjson -f my-acr-config.yaml

# Or update existing
helm upgrade acr-secrets ./registryconfigjson -f my-acr-config.yaml
```

### 3. Verify Secret Creation

```bash
# View all created secrets
kubectl get secrets -l app=registry-config-secrets

# Check specific secret
kubectl describe secret acr-prod-secret -n production
```

## Usage in Deployments

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
  namespace: production
spec:
  template:
    spec:
      imagePullSecrets:
        - name: acr-prod-secret
      containers:
        - name: my-app
          image: prod-acr.azurecr.io/my-app:latest
```

## Azure Workload Identity Setup

### 1. Create User-Assigned Managed Identity

```bash
# Create managed identity
az identity create --name "acr-workload-identity" --resource-group "my-rg"

# Get client ID
CLIENT_ID=$(az identity show --name "acr-workload-identity" --resource-group "my-rg" --query clientId -o tsv)

# Get tenant ID
TENANT_ID=$(az identity show --name "acr-workload-identity" --resource-group "my-rg" --query tenantId -o tsv)
```

### 2. Assign ACR Roles

```bash
# Get ACR resource ID
ACR_ID=$(az acr show --name "my-acr" --resource-group "my-rg" --query id -o tsv)

# Assign AcrPull role
az role assignment create \
  --assignee $CLIENT_ID \
  --role "AcrPull" \
  --scope $ACR_ID
```

### 3. Kubernetes Setup

```bash
# Install Azure Workload Identity mutating admission webhook
helm repo add azure-workload-identity https://azure.github.io/azure-workload-identity/charts
helm install workload-identity-webhook azure-workload-identity/workload-identity-webhook \
  --namespace azure-workload-identity-system \
  --create-namespace
```

## Security

### Recommendations

1. **Use Azure Workload Identity** instead of username/password
2. **Apply principle of least privilege** (AcrPull instead of AcrPush)
3. **Regularly rotate credentials**
4. **Use different ACR for different environments**
5. **Enable auditing and monitoring**

### ACR Roles

- `AcrPull` - read-only access to images
- `AcrPush` - read and write access to images
- `AcrDelete` - delete images
- `AcrImageSigner` - sign images

## Troubleshooting

### Check ACR Connection

```bash
# Check ACR access
az acr login --name my-acr

# List repositories
az acr repository list --name my-acr
```

### Check Kubernetes Secrets

```bash
# Check secret content
kubectl get secret acr-prod-secret -n production -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d | jq .

# Test with pod
kubectl run test-pod --image=prod-acr.azurecr.io/test-image:latest --image-pull-secret=acr-prod-secret
```

### Azure Workload Identity Logs

```bash
# Check webhook logs
kubectl logs -n azure-workload-identity-system -l app.kubernetes.io/name=azure-workload-identity-webhook
```

## Useful Azure CLI Commands

```bash
# List all ACR
az acr list --output table

# Get ACR credentials
az acr credential show --name my-acr

# Create new ACR password
az acr credential renew --name my-acr

# Check access rights
az role assignment list --assignee <client-id> --scope <acr-id>
```
