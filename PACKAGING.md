# Helm Chart Packaging Guide

## Overview

This guide explains how to create, package, and distribute the registry-config-secrets Helm chart.

## Package Creation

### Automatic Package Creation

Use the provided script to create a Helm package:

```bash
# Make script executable (if not already)
chmod +x scripts/create-package.sh

# Create package
./scripts/create-package.sh
```

This will create `registry-config-secrets-0.1.0.tgz` in the current directory.

### Manual Package Creation

If you prefer to create the package manually:

```bash
# Create temporary directory
mkdir temp-chart
cd temp-chart

# Copy chart files
cp ../Chart.yaml .
cp ../values.yaml .
cp -r ../templates .
cp -r ../examples .
cp -r ../scripts .
cp ../README.md .
cp ../AZURE-ACR-GUIDE.md .
cp ../USAGE.md .
cp ../.helmignore .

# Create package (macOS)
COPYFILE_DISABLE=1 tar -czf ../registry-config-secrets-0.1.0.tgz .

# Clean up
cd ..
rm -rf temp-chart
```

## Package Verification

Verify the created package:

```bash
# Check package contents
helm show chart registry-config-secrets-0.1.0.tgz

# Validate package
helm lint registry-config-secrets-0.1.0.tgz

# Test installation (dry-run)
helm install test-release registry-config-secrets-0.1.0.tgz --dry-run
```

## Installation from Package

### Local Installation

```bash
# Install from local package
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz

# Install with custom values
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz -f my-values.yaml

# Install in specific namespace
helm install my-registry-secrets registry-config-secrets-0.1.0.tgz --namespace my-namespace
```

### From HTTP/HTTPS URL

Upload the package to a web server and install:

```bash
# Install from URL
helm install my-registry-secrets https://example.com/charts/registry-config-secrets-0.1.0.tgz
```

### From Git Repository

```bash
# Install from Git
helm install my-registry-secrets https://github.com/your-org/registry-config-secrets/releases/download/v0.1.0/registry-config-secrets-0.1.0.tgz
```

## Helm Repository Setup

### Create a Helm Repository

1. **Set up a web server** (GitHub Pages, S3, etc.)

2. **Create repository index**:
   ```bash
   # Create repository directory
   mkdir helm-repo
   cd helm-repo
   
   # Copy package
   cp ../registry-config-secrets-0.1.0.tgz .
   
   # Create index
   helm repo index .
   ```

3. **Serve the repository**:
   ```bash
   # Using Python
   python3 -m http.server 8080
   
   # Using nginx, Apache, or any web server
   ```

### Add Repository to Helm

```bash
# Add repository
helm repo add my-repo https://example.com/helm-repo

# Update repository
helm repo update

# Install from repository
helm install my-registry-secrets my-repo/registry-config-secrets
```

## Version Management

### Updating Chart Version

1. **Update Chart.yaml**:
   ```yaml
   version: 0.1.1  # Increment version
   appVersion: "1.0.1"  # Update app version if needed
   ```

2. **Create new package**:
   ```bash
   ./scripts/create-package.sh
   ```

3. **Update repository index**:
   ```bash
   helm repo index . --merge index.yaml
   ```

### Semantic Versioning

Follow semantic versioning (MAJOR.MINOR.PATCH):

- **MAJOR**: Breaking changes
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes, backward compatible

## Distribution Options

### 1. Git Repository

Store packages in Git releases:

```bash
# Create release
git tag v0.1.0
git push origin v0.1.0

# Upload package to GitHub releases
```

### 2. Helm Hub / Artifact Hub

Publish to public Helm repositories:

- [Artifact Hub](https://artifacthub.io/)
- [Helm Hub](https://hub.helm.sh/)

### 3. Private Repository

Use private Helm repositories:

- **Harbor**: Enterprise container registry with Helm support
- **ChartMuseum**: Dedicated Helm chart repository
- **JFrog Artifactory**: Universal artifact repository

### 4. Cloud Storage

Store packages in cloud storage:

```bash
# AWS S3
aws s3 cp registry-config-secrets-0.1.0.tgz s3://my-helm-repo/

# Azure Blob Storage
az storage blob upload --container-name helm-repo --file registry-config-secrets-0.1.0.tgz

# Google Cloud Storage
gsutil cp registry-config-secrets-0.1.0.tgz gs://my-helm-repo/
```

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Build and Package Helm Chart

on:
  push:
    tags:
      - 'v*'

jobs:
  package:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Helm
        uses: azure/setup-helm@v3
        
      - name: Package Chart
        run: |
          chmod +x scripts/create-package.sh
          ./scripts/create-package.sh
          
      - name: Upload Package
        uses: actions/upload-artifact@v3
        with:
          name: helm-chart
          path: registry-config-secrets-*.tgz
```

### GitLab CI Example

```yaml
package_chart:
  stage: package
  image: alpine/helm:latest
  script:
    - chmod +x scripts/create-package.sh
    - ./scripts/create-package.sh
  artifacts:
    paths:
      - registry-config-secrets-*.tgz
```

## Security Considerations

### Package Signing

Sign your Helm packages for security:

```bash
# Generate GPG key
gpg --full-generate-key

# Sign package
helm package . --sign --key 'your-email@example.com'

# Verify signature
helm verify registry-config-secrets-0.1.0.tgz
```

### Package Validation

Always validate packages before distribution:

```bash
# Lint chart
helm lint .

# Test installation
helm install test-release . --dry-run

# Validate package
helm show chart registry-config-secrets-0.1.0.tgz
```

## Troubleshooting

### Common Issues

1. **Package verification fails**:
   - Check Chart.yaml format
   - Ensure all required files are included
   - Verify no hidden files (macOS)

2. **Installation fails**:
   - Check Kubernetes cluster access
   - Verify namespace exists
   - Check resource quotas

3. **Repository issues**:
   - Verify web server is accessible
   - Check index.yaml format
   - Ensure proper MIME types

### Debug Commands

```bash
# Debug package contents
tar -tzf registry-config-secrets-0.1.0.tgz

# Check Chart.yaml
helm show chart registry-config-secrets-0.1.0.tgz

# Validate templates
helm template test-release registry-config-secrets-0.1.0.tgz
```
