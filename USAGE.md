# Quick Usage Guide

## Quick Start

1. **Customize the values file:**
   ```bash
   # Copy and edit the values file
   cp values.yaml my-registry-config.yaml
   # Edit my-registry-config.yaml with your registry credentials
   ```

2. **Install the chart:**
   ```bash
   helm install my-registry-secrets ./registryconfigjson -f my-registry-config.yaml
   ```

3. **Verify the secrets were created:**
   ```bash
   kubectl get secrets -l app=registry-config-secrets
   ```

## Common Use Cases

### Single Registry Setup
```yaml
# values-single.yaml
registries:
  my-registry:
    enabled: true
    namespace: default
    secretName: my-registry-secret
    username: "myuser"
    password: "mypassword"
    email: "my@email.com"
    registry: "myregistry.com"
```

### Multi-Environment Setup
```yaml
# values-multi-env.yaml
registries:
  # Development registry
  dev-registry:
    enabled: true
    namespace: development
    secretName: dev-registry-secret
    username: "dev-user"
    password: "dev-pass"
    email: "dev@company.com"
    registry: "dev.registry.com"
    
  # Production registry
  prod-registry:
    enabled: true
    namespace: production
    secretName: prod-registry-secret
    username: "prod-user"
    password: "prod-pass"
    email: "prod@company.com"
    registry: "prod.registry.com"
```

## Using Secrets in Deployments

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-app
spec:
  template:
    spec:
      imagePullSecrets:
        - name: my-registry-secret
      containers:
        - name: my-app
          image: myregistry.com/my-app:latest
```

## Updating Secrets

```bash
# Update existing secrets
helm upgrade my-registry-secrets ./registryconfigjson -f updated-values.yaml

# Or delete and reinstall
helm uninstall my-registry-secrets
helm install my-registry-secrets ./registryconfigjson -f new-values.yaml
```

## Troubleshooting

### Check if secrets exist:
```bash
kubectl get secrets -l app=registry-config-secrets
```

### Validate secret content:
```bash
kubectl get secret my-registry-secret -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d | jq .
```

### Test registry access:
```bash
# Create a test pod to verify registry access
kubectl run test-pod --image=myregistry.com/test-image:latest --image-pull-secret=my-registry-secret
```
