# Release Notes - v0.1.0

## 🎉 Initial Release

This is the initial release of the `registry-config-secrets` Helm chart, designed to simplify the management of multiple Docker registry authentication secrets in Kubernetes.

## ✨ Features

### Core Functionality
- **Multiple Registry Support**: Create secrets for multiple Docker registries from a single chart
- **Flexible Configuration**: Each registry can have its own namespace, secret name, and credentials
- **Helm Templating**: Full Helm templating support with custom values
- **RBAC Support**: Optional service account creation with custom annotations

### Supported Registries
- **Docker Hub**: Traditional username/password authentication
- **Azure Container Registry (ACR)**: Full support with specialized documentation
- **AWS Elastic Container Registry (ECR)**: Token-based authentication
- **Google Container Registry (GCR)**: JSON key authentication
- **Custom Private Registries**: Any Docker-compatible registry

### Azure ACR Specialization
- **Multiple ACR Support**: Configure multiple Azure Container Registries
- **Azure Workload Identity**: Modern authentication without password storage
- **Automatic Credential Retrieval**: Scripts for getting ACR credentials via Azure CLI
- **Environment-Specific Configurations**: Separate examples for dev/staging/production

## 📦 Package Information

- **Chart Name**: `registry-config-secrets`
- **Version**: `0.1.0`
- **App Version**: `1.0.0`
- **Package Size**: ~12KB
- **Kubernetes Version**: `>=1.19.0-0`

## 🚀 Quick Start

### Install from Package
```bash
# Download the package
wget https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz

# Install with default values
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz

# Install with custom values
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz -f my-values.yaml
```

### Install from Git
```bash
# Install directly from repository
helm install my-registry-secrets https://github.com/ArkadiumInc/registryconfigjson/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz
```

## 📚 Documentation

- **[README.md](README.md)**: Main documentation and overview
- **[AZURE-ACR-GUIDE.md](AZURE-ACR-GUIDE.md)**: Comprehensive Azure ACR guide
- **[USAGE.md](USAGE.md)**: Usage examples and common patterns
- **[PACKAGING.md](PACKAGING.md)**: Packaging and distribution guide

## 🔧 Configuration Examples

### Basic Configuration
```yaml
registries:
  docker-hub:
    enabled: true
    namespace: default
    secretName: docker-hub-secret
    username: "your-username"
    password: "your-password"
    email: "your-email@example.com"
    registry: "https://index.docker.io/v1/"
```

### Multiple Azure ACR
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

## 🛠️ Included Scripts

- **`scripts/create-package.sh`**: Automated package creation
- **`scripts/get-acr-credentials.sh`**: Get ACR credentials via Azure CLI
- **`scripts/Get-AcrCredentials.ps1`**: PowerShell version for Windows

## 📁 File Structure

```
registryconfigjson/
├── Chart.yaml                           # Chart metadata
├── values.yaml                          # Default configuration
├── README.md                            # Main documentation
├── AZURE-ACR-GUIDE.md                   # Azure ACR guide
├── USAGE.md                             # Usage examples
├── PACKAGING.md                         # Packaging guide
├── templates/                           # Kubernetes templates
│   ├── _helpers.tpl                     # Template helpers
│   ├── secrets.yaml                     # Main secrets template
│   └── rbac.yaml                        # RBAC configuration
├── examples/                            # Configuration examples
│   ├── production-values.yaml           # Production setup
│   ├── development-values.yaml          # Development setup
│   ├── multiple-acr-values.yaml         # Multiple ACR
│   └── azure-workload-identity-values.yaml # Workload Identity
└── scripts/                             # Automation scripts
    ├── create-package.sh                # Package creation
    ├── get-acr-credentials.sh           # ACR credentials (Bash)
    └── Get-AcrCredentials.ps1           # ACR credentials (PowerShell)
```

## 🔒 Security Features

- **Secret Type**: Uses `kubernetes.io/dockerconfigjson` format
- **Namespace Isolation**: Each secret can be in different namespaces
- **Labeling**: Comprehensive labeling for resource management
- **Annotations**: Custom annotations for metadata
- **Azure Workload Identity**: Modern authentication for Azure ACR

## 🧪 Testing

The chart has been tested with:
- **Helm Lint**: ✅ Passes all linting checks
- **Template Generation**: ✅ Successfully generates Kubernetes manifests
- **Package Verification**: ✅ Package is valid and installable
- **Azure ACR Integration**: ✅ Tested with multiple ACR instances

## 🐛 Known Issues

None at this time.

## 🔮 Future Enhancements

- Support for additional registry types
- Enhanced RBAC configurations
- Integration with external secret management systems
- Additional authentication methods
- Monitoring and alerting integration

## 📞 Support

For issues, questions, or contributions:
1. Check the documentation in the repository
2. Review the examples in the `examples/` directory
3. Open an issue on GitHub
4. Submit a pull request for improvements

## 📄 License

This project is licensed under the MIT License.

---

**Release Date**: August 29, 2025  
**Maintainer**: DevOps Team  
**Repository**: https://github.com/ArkadiumInc/registryconfigjson
