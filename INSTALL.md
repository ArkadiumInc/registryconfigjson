# Installation Guide

## 🚀 Quick Installation

### Option 1: Install from GitHub Release (Recommended)

```bash
# Install directly from GitHub release
helm install my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz

# Install with custom values
helm install my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f my-values.yaml
```

### Option 2: Download and Install

```bash
# Download the package
wget https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz

# Install locally
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz

# Install with custom values
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz -f my-values.yaml
```

### Option 3: Install from Repository (Development)

```bash
# Clone the repository
git clone https://github.com/ArkadiumInc/registryconfigjson.git
cd registryconfigjson

# Install from local directory
helm install my-registry-secrets ./

# Install with custom values
helm install my-registry-secrets ./ -f my-values.yaml
```

## 📋 Prerequisites

- **Kubernetes Cluster**: Version 1.19 or higher
- **Helm**: Version 3.0 or higher
- **kubectl**: Configured to access your cluster

## 🔧 Configuration

### Basic Configuration

Create a `my-values.yaml` file:

```yaml
registries:
  docker-hub:
    enabled: true
    namespace: default
    secretName: docker-hub-secret
    username: "your-dockerhub-username"
    password: "your-dockerhub-password"
    email: "your-email@example.com"
    registry: "https://index.docker.io/v1/"
```

### Multiple Azure ACR Configuration

```yaml
registries:
  acr-production:
    enabled: true
    namespace: production
    secretName: acr-prod-secret
    username: "your-acr-username"
    password: "your-acr-password"
    email: "devops@your-company.com"
    registry: "your-prod-acr.azurecr.io"
    
  acr-staging:
    enabled: true
    namespace: staging
    secretName: acr-staging-secret
    username: "your-acr-username"
    password: "your-acr-password"
    email: "devops@your-company.com"
    registry: "your-staging-acr.azurecr.io"
```

## 🧪 Testing Installation

### Dry Run (Recommended)

```bash
# Test installation without actually installing
helm install my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz --dry-run

# Test with custom values
helm install my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f my-values.yaml --dry-run
```

### Verify Installation

```bash
# Check if secrets were created
kubectl get secrets -l app=registry-config-secrets

# Check specific secret
kubectl describe secret docker-hub-secret -n default

# Verify secret content (optional)
kubectl get secret docker-hub-secret -n default -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d | jq .
```

## 🔄 Updating

### Update Existing Installation

```bash
# Update with new values
helm upgrade my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f updated-values.yaml

# Or update from local package
helm upgrade my-registry-secrets registry-config-secrets-0.1.0.tgz -f updated-values.yaml
```

### Uninstall

```bash
# Remove the installation
helm uninstall my-registry-secrets

# Note: This will NOT delete the created secrets
# To delete secrets, use kubectl:
kubectl delete secret -l app=registry-config-secrets
```

## 📚 Examples

### Development Environment

```bash
# Install with development configuration
helm install dev-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f examples/development-values.yaml
```

### Production Environment

```bash
# Install with production configuration
helm install prod-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f examples/production-values.yaml
```

### Multiple Azure ACR

```bash
# Install with multiple ACR configuration
helm install acr-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz -f examples/multiple-acr-values.yaml
```

## 🔒 Security Notes

1. **Never commit credentials** to version control
2. Use Kubernetes secrets or external secret management
3. Consider using Azure Workload Identity for ACR
4. Regularly rotate credentials
5. Use least privilege principle

## 🆘 Troubleshooting

### Common Issues

1. **Installation fails**:
   ```bash
   # Check cluster access
   kubectl cluster-info
   
   # Check Helm version
   helm version
   ```

2. **Secrets not created**:
   ```bash
   # Check installation status
   helm status my-registry-secrets
   
   # Check for errors
   kubectl get events --sort-by='.lastTimestamp'
   ```

3. **Registry authentication fails**:
   ```bash
   # Test registry access
   docker login your-registry.com
   
   # Check secret content
   kubectl get secret your-secret-name -o jsonpath='{.data.\.dockerconfigjson}' | base64 -d
   ```

### Getting Help

- Check the [README.md](README.md) for detailed documentation
- Review [AZURE-ACR-GUIDE.md](AZURE-ACR-GUIDE.md) for Azure-specific help
- Open an issue on GitHub for bugs or questions
- Check the examples in the `examples/` directory

## 📞 Support

- **GitHub Issues**: [Open an issue](https://github.com/ArkadiumInc/registryconfigjson/issues)
- **Documentation**: [README.md](README.md)
- **Azure ACR Guide**: [AZURE-ACR-GUIDE.md](AZURE-ACR-GUIDE.md)
- **Usage Examples**: [USAGE.md](USAGE.md)
