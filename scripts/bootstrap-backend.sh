#!/bin/bash
set -e  # Exit if any command fails

echo ""
echo "Azure Terraform Backend Setup"
echo ""

LOCATION="eastus"               
RESOURCE_GROUP="rg-tfstate"           
STORAGE_ACCOUNT="sttfstate18472"
CONTAINER_NAME="tfstate"
TAGS="Environment=Shared ManagedBy=Terraform Purpose=StateStorage"

echo "Step 1: Checking prerequisites..."

if ! command -v az &> /dev/null; then
    echo "ERROR: Azure CLI is not installed!"
    echo "Install from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

echo "Azure CLI is installed"
echo ""
echo "Step 2: Checking Azure login..."

if ! az account show &> /dev/null; then
    echo "Not logged in. Logging you in..."
    az login
else
    echo "Already logged in"
fi

echo ""
echo "Current Subscription:"
az account show --query "{Name:name, ID:id, TenantID:tenantId}" -o table

echo ""
read -p "Is this the correct subscription? (y/n): " confirm
if [ "$confirm" != "y" ]; then
    echo "Please set the correct subscription:"
    echo "az account list --output table"
    echo "az account set --subscription <subscription-id>"
    exit 1
fi

echo ""
echo "Step 3: Creating Resource Group..."

if az group show --name $RESOURCE_GROUP &> /dev/null; then
    echo "Resource group '$RESOURCE_GROUP' already exists"
else
    echo "Creating resource group: $RESOURCE_GROUP in $LOCATION"
    az group create \
        --name $RESOURCE_GROUP \
        --location $LOCATION \
        --tags $TAGS \
        --output none
    echo "Resource group created"
fi

echo ""
echo "Step 4: Creating Storage Account..."
echo "This may take 1-2 minutes..."

if az storage account show --name $STORAGE_ACCOUNT --resource-group $RESOURCE_GROUP &> /dev/null; then
    echo "Storage account '$STORAGE_ACCOUNT' already exists"
else
    echo "Creating storage account: $STORAGE_ACCOUNT"
    az storage account create \
        --name $STORAGE_ACCOUNT \
        --resource-group $RESOURCE_GROUP \
        --location $LOCATION \
        --sku Standard_LRS \
        --kind StorageV2 \
        --encryption-services blob \
        --min-tls-version TLS1_2 \
        --tags $TAGS \
        --output none
    echo "Storage account created"
fi

echo ""
echo "Step 5: Creating Blob Container..."

ACCOUNT_KEY=$(az storage account keys list \
    --resource-group $RESOURCE_GROUP \
    --account-name $STORAGE_ACCOUNT \
    --query '[0].value' \
    --output tsv)

if az storage container show \
    --name $CONTAINER_NAME \
    --account-name $STORAGE_ACCOUNT \
    --account-key "$ACCOUNT_KEY" &> /dev/null; then
    echo "Container '$CONTAINER_NAME' already exists"
else
    echo "Creating container: $CONTAINER_NAME"
    az storage container create \
        --name $CONTAINER_NAME \
        --account-name $STORAGE_ACCOUNT \
        --account-key "$ACCOUNT_KEY" \
        --output none
    echo "Container created"
fi

echo ""
echo "Step 6: Enabling blob versioning (for state recovery)..."

az storage account blob-service-properties update \
    --account-name $STORAGE_ACCOUNT \
    --resource-group $RESOURCE_GROUP \
    --enable-versioning true \
    --output none

echo "Versioning enabled"

echo ""
echo "Step 7: Service Principal for Azure DevOps..."
read -p "Do you want to create a Service Principal for Azure DevOps? (y/n): " create_sp

if [ "$create_sp" = "y" ]; then
    SP_NAME="sp-terraform-azdo"
    SUBSCRIPTION_ID=$(az account show --query id -o tsv)
    
    echo "Creating Service Principal: $SP_NAME"

    SP_OUTPUT=$(az ad sp create-for-rbac \
        --name $SP_NAME \
        --role Contributor \
        --scopes "/subscriptions/$SUBSCRIPTION_ID" \
        --sdk-auth)
    
    echo ""
    echo "Service Principal created!"
    echo ""
    echo "SAVE THESE CREDENTIALS - NEEDED FOR AZURE DEVOPS!"
    echo ""
    echo "$SP_OUTPUT" | jq .
    echo "IMPORTANT: Copy these credentials and save them securely!"
    echo "You'll need them to create a Service Connection in Azure DevOps"
    echo ""

    SP_APP_ID=$(echo "$SP_OUTPUT" | jq -r .clientId)
    
    echo "Granting Service Principal access to storage account..."
    az role assignment create \
        --assignee $SP_APP_ID \
        --role "Storage Blob Data Contributor" \
        --scope "/subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP/providers/Microsoft.Storage/storageAccounts/$STORAGE_ACCOUNT" \
        --output none
    
    echo "Permissions granted"
fi

echo ""
echo "SETUP COMPLETE!"
echo ""
echo "Backend Configuration Summary:"
echo "Resource Group:    $RESOURCE_GROUP"
echo "Storage Account:   $STORAGE_ACCOUNT"
echo "Container:         $CONTAINER_NAME"
echo "Location:          $LOCATION"
echo ""
echo "Storage Account URL:"
echo "https://$STORAGE_ACCOUNT.blob.core.windows.net/$CONTAINER_NAME"
echo ""