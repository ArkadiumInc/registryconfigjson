#!/bin/bash

# Script to automatically retrieve Azure Container Registry credentials
# Usage: ./get-acr-credentials.sh <acr-name> <resource-group>

set -e

ACR_NAME=$1
RESOURCE_GROUP=$2

if [ -z "$ACR_NAME" ] || [ -z "$RESOURCE_GROUP" ]; then
    echo "Usage: $0 <acr-name> <resource-group>"
    echo "Example: $0 myacr myresourcegroup"
    exit 1
fi

echo "Getting credentials for ACR: $ACR_NAME in resource group: $RESOURCE_GROUP"

# Get ACR credentials
CREDENTIALS=$(az acr credential show --name $ACR_NAME --resource-group $RESOURCE_GROUP --output json)

# Extract username and password
USERNAME=$(echo $CREDENTIALS | jq -r '.username')
PASSWORD=$(echo $CREDENTIALS | jq -r '.passwords[0].value')

# Get ACR login server
LOGIN_SERVER=$(az acr show --name $ACR_NAME --resource-group $RESOURCE_GROUP --query loginServer --output tsv)

echo "ACR Login Server: $LOGIN_SERVER"
echo "Username: $USERNAME"
echo "Password: [HIDDEN]"

# Generate values.yaml snippet
cat << EOF
# Generated ACR configuration for $ACR_NAME
registries:
  $ACR_NAME:
    enabled: true
    namespace: default
    secretName: ${ACR_NAME}-secret
    username: "$USERNAME"
    password: "$PASSWORD"
    email: "devops@your-company.com"
    registry: "$LOGIN_SERVER"
EOF

echo ""
echo "Copy the above configuration to your values.yaml file"
