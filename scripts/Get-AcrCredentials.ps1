# PowerShell script to automatically retrieve Azure Container Registry credentials
# Usage: .\Get-AcrCredentials.ps1 -AcrName <acr-name> -ResourceGroup <resource-group>

param(
    [Parameter(Mandatory=$true)]
    [string]$AcrName,
    
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroup
)

Write-Host "Getting credentials for ACR: $AcrName in resource group: $ResourceGroup" -ForegroundColor Green

try {
    # Get ACR credentials
    $credentials = az acr credential show --name $AcrName --resource-group $ResourceGroup --output json | ConvertFrom-Json
    
    # Extract username and password
    $username = $credentials.username
    $password = $credentials.passwords[0].value
    
    # Get ACR login server
    $loginServer = az acr show --name $AcrName --resource-group $ResourceGroup --query loginServer --output tsv
    
    Write-Host "ACR Login Server: $loginServer" -ForegroundColor Yellow
    Write-Host "Username: $username" -ForegroundColor Yellow
    Write-Host "Password: [HIDDEN]" -ForegroundColor Yellow
    
    # Generate values.yaml snippet
    $config = @"
# Generated ACR configuration for $AcrName
registries:
  $AcrName:
    enabled: true
    namespace: default
    secretName: "$AcrName-secret"
    username: "$username"
    password: "$password"
    email: "devops@your-company.com"
    registry: "$loginServer"
"@
    
    Write-Host "`nGenerated configuration:" -ForegroundColor Green
    Write-Host $config -ForegroundColor Cyan
    
    # Optionally save to file
    $saveToFile = Read-Host "`nSave configuration to file? (y/n)"
    if ($saveToFile -eq 'y' -or $saveToFile -eq 'Y') {
        $fileName = "${AcrName}-acr-config.yaml"
        $config | Out-File -FilePath $fileName -Encoding UTF8
        Write-Host "Configuration saved to: $fileName" -ForegroundColor Green
    }
    
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host "Make sure you are logged in to Azure CLI: az login" -ForegroundColor Yellow
    exit 1
}
