#!/bin/bash

# Script to create a Helm package for registry-config-secrets chart
# This script handles macOS-specific issues with tar and hidden files

set -e

CHART_NAME="registry-config-secrets"
VERSION="0.1.0"
PACKAGE_NAME="${CHART_NAME}-${VERSION}.tgz"

echo "Creating Helm package: $PACKAGE_NAME"

# Create temporary directory
TEMP_DIR=$(mktemp -d)
echo "Using temporary directory: $TEMP_DIR"

# Copy chart files to temp directory
echo "Copying chart files..."
cp Chart.yaml "$TEMP_DIR/"
cp values.yaml "$TEMP_DIR/"
cp -r templates "$TEMP_DIR/"
cp -r examples "$TEMP_DIR/"
cp -r scripts "$TEMP_DIR/"
cp README.md "$TEMP_DIR/"
cp AZURE-ACR-GUIDE.md "$TEMP_DIR/"
cp USAGE.md "$TEMP_DIR/"
cp .helmignore "$TEMP_DIR/"

# Remove any existing package
if [ -f "$PACKAGE_NAME" ]; then
    echo "Removing existing package: $PACKAGE_NAME"
    rm "$PACKAGE_NAME"
fi

# Create package from temp directory
echo "Creating package..."
cd "$TEMP_DIR"
COPYFILE_DISABLE=1 tar -czf "$PACKAGE_NAME" .

# Move package to original directory
cd - > /dev/null
mv "$TEMP_DIR/$PACKAGE_NAME" .

# Clean up
echo "Cleaning up temporary directory..."
rm -rf "$TEMP_DIR"

echo "Package created successfully: $PACKAGE_NAME"
echo "Package size: $(du -h "$PACKAGE_NAME" | cut -f1)"

# Verify package
echo "Verifying package..."
if helm show chart "$PACKAGE_NAME" > /dev/null 2>&1; then
    echo "✅ Package verification successful!"
    echo "Chart details:"
    helm show chart "$PACKAGE_NAME"
else
    echo "❌ Package verification failed!"
    exit 1
fi
