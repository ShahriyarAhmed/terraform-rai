# OUS Collector API - South Africa North - Minimal Test Setup

**Environment:** Development  
**Region:** South Africa North (`southafricanorth`)  
**Purpose:** Minimal VNet + Function App deployment for testing  
**Status:** ✅ Ready for Testing

---

## 📋 Overview

This is a **minimal, focused Terraform configuration** to test the deployment of:
- ✅ Virtual Network (VNet) with proper CIDR
- ✅ Function App integration subnet with delegation
- ✅ Private link subnet for future private endpoints
- ✅ Network Security Groups (NSGs)
- ✅ Linux Function App with Python 3.11
- ✅ App Service Plan (B1 tier for dev)
- ✅ Storage Account for Function App

**Naming Convention Used:** `{prefix}-{region}-{type}-{name}-{env}`

---

## 🏗️ Resources Created

### Resource Naming Pattern
| Resource Type | Naming Pattern | Example |
|--------------|----------------|---------|
| Resource Group | `rai-san-rg-ouscoll-dev` | Main resource group |
| Virtual Network | `rai-san-vnet-ouscoll-dev` | VNet for all resources |
| Function Subnet | `asp-ouscollfunc-subnet-dev` | Function App integration |
| Private Link Subnet | `privatelink-subnet-dev` | For future private endpoints |
| NSG | `nsg-ouscollfunc-dev` | Network security group |
| Storage Account | `raisanstouscolldev` | Function storage (no hyphens) |
| App Service Plan | `asp-ouscollfunc-dev` | Linux service plan |
| Function App | `rai-san-func-ouscoll-dev` | Main function app |

### Network Configuration
```
VNet: 10.2.0.0/16 (South Africa North)
├── Function App Subnet: 10.2.1.0/24
│   ├── Service Endpoints: Storage, KeyVault, SQL
│   ├── Delegation: Microsoft.Web/serverFarms
│   └── NSG: nsg-ouscollfunc-dev
└── Private Link Subnet: 10.2.2.0/24
    ├── Private Endpoint Support
    └── NSG: nsg-privatelink-dev
```

---

## 🚀 Quick Start Guide

### Prerequisites

1. **Azure CLI** installed and authenticated
   ```bash
   az --version
   az login
   az account show
   ```

2. **Terraform** installed (>= 1.5.0)
   ```bash
   terraform --version
   ```

3. **Access to Azure Subscription**
   - Contributor role or higher
   - Access to `RG-IaC` resource group
   - Access to `saiacterraformstate` storage account

4. **Container exists in tfstate storage**
   ```bash
   # Verify container exists
   az storage container show \
     --account-name saiacterraformstate \
     --name tfstateouscoll
   
   # If not exists, create it:
   az storage container create \
     --account-name saiacterraformstate \
     --name tfstateouscoll \
     --auth-mode login
   ```

---

## 📝 Step-by-Step Deployment

### Step 1: Update Configuration

**Edit `terraform.tfvars`** and replace with your Azure subscription ID:
```bash
cd /Users/raisonance/audiblehealthai/ous-collector-api/terraform/environments/dev/southafricanorth-minimal

# Edit the file
code terraform.tfvars  # or use nano, vi, etc.
```

**Update this line:**
```hcl
subscription_id = "YOUR_SUBSCRIPTION_ID_HERE"  # Replace with actual ID
```

**Get your subscription ID:**
```bash
az account show --query id -o tsv
```

---

### Step 2: Initialize Terraform

Initialize Terraform and configure the backend:
```bash
cd /Users/raisonance/audiblehealthai/ous-collector-api/terraform/environments/dev/southafricanorth-minimal

terraform init
```

**Expected Output:**
```
Initializing the backend...
Successfully configured the backend "azurerm"!

Initializing provider plugins...
- Finding hashicorp/azurerm versions matching "~> 3.75.0"...
- Installing hashicorp/azurerm v3.75.0...

Terraform has been successfully initialized!
```

**Troubleshooting:**
- If backend init fails, verify you have access to `RG-IaC` and `saiacterraformstate`
- If container doesn't exist, create it using the command from Prerequisites

---

### Step 3: Plan the Deployment

Run `terraform plan` to preview changes:
```bash
terraform plan -out=tfplan
```

**Expected Output:**
You should see approximately **13-15 resources** to be created:
- 1 Resource Group
- 1 Virtual Network
- 2 Subnets (Function App + Private Link)
- 2 Network Security Groups
- 2 NSG associations
- 1-2 NSG rules
- 1 Storage Account
- 1 App Service Plan
- 1 Function App

**Review carefully:**
- ✅ Resource names follow naming convention
- ✅ Region is `southafricanorth`
- ✅ VNet CIDR is `10.2.0.0/16`
- ✅ No unexpected changes

---

### Step 4: Apply the Configuration

Deploy the infrastructure:
```bash
terraform apply tfplan
```

Or combine plan + apply (requires confirmation):
```bash
terraform apply
```

**Deployment time:** ~5-10 minutes

**Watch for:**
- Resource creation order
- Any errors or warnings
- Final outputs

---

### Step 5: Verify Deployment

After successful deployment, verify outputs:
```bash
terraform output
```

**Expected Outputs:**
```hcl
deployment_summary = {
  environment       = "dev"
  region            = "southafricanorth"
  resource_group    = "rai-san-rg-ouscoll-dev"
  vnet_name         = "rai-san-vnet-ouscoll-dev"
  function_app_name = "rai-san-func-ouscoll-dev"
  function_app_url  = "https://rai-san-func-ouscoll-dev.azurewebsites.net"
}
```

**Verify in Azure Portal:**
1. Navigate to Resource Group: `rai-san-rg-ouscoll-dev`
2. Check all resources are created
3. Open Function App and verify:
   - ✅ VNet integration enabled
   - ✅ Python 3.11 runtime
   - ✅ App Settings configured

**Verify via CLI:**
```bash
# Get resource group
az group show --name rai-san-rg-ouscoll-dev

# List all resources
az resource list --resource-group rai-san-rg-ouscoll-dev --output table

# Check VNet
az network vnet show \
  --resource-group rai-san-rg-ouscoll-dev \
  --name rai-san-vnet-ouscoll-dev

# Check Function App
az functionapp show \
  --resource-group rai-san-rg-ouscoll-dev \
  --name rai-san-func-ouscoll-dev
```

---

## 🧪 Testing the Function App

### Test 1: Check Function App Health
```bash
# Get Function App URL
FUNC_URL=$(terraform output -raw function_app_default_hostname)
echo "Function App URL: https://$FUNC_URL"

# Test health endpoint
curl https://$FUNC_URL
```

### Test 2: Verify VNet Integration
```bash
# Check VNet integration
az functionapp vnet-integration list \
  --resource-group rai-san-rg-ouscoll-dev \
  --name rai-san-func-ouscoll-dev
```

### Test 3: Check Network Configuration
```bash
# Verify outbound IP addresses (should route through VNet)
az functionapp show \
  --resource-group rai-san-rg-ouscoll-dev \
  --name rai-san-func-ouscoll-dev \
  --query "outboundIpAddresses" -o tsv
```

### Test 4: Deploy Sample Function
```bash
# Navigate to your function code
cd /Users/raisonance/audiblehealthai/ous-collector-api

# Deploy using Azure Functions Core Tools
func azure functionapp publish rai-san-func-ouscoll-dev
```

---

## 🔧 Common Issues & Solutions

### Issue 1: Backend Init Fails
**Error:** `Error: Failed to get existing workspaces`

**Solution:**
```bash
# Verify storage account access
az storage container show \
  --account-name saiacterraformstate \
  --name tfstateouscoll \
  --auth-mode login

# If access denied, check RBAC permissions
az role assignment list --assignee $(az account show --query user.name -o tsv)
```

### Issue 2: Subscription Not Found
**Error:** `Error: Error building account`

**Solution:**
```bash
# List available subscriptions
az account list --output table

# Set correct subscription
az account set --subscription "YOUR_SUBSCRIPTION_ID"

# Verify
az account show
```

### Issue 3: Resource Already Exists
**Error:** `A resource with the ID already exists`

**Solution:**
```bash
# Import existing resource
terraform import azurerm_resource_group.main /subscriptions/{sub-id}/resourceGroups/rai-san-rg-ouscoll-dev

# Or destroy and recreate
terraform destroy
terraform apply
```

### Issue 4: Function App Creation Timeout
**Error:** `waiting for creation of Linux Function App: context deadline exceeded`

**Solution:**
- Check Azure service health for South Africa North region
- Increase timeout or retry deployment
- Verify App Service Plan was created successfully

---

## 📊 Monitoring & Validation

### Check Terraform State
```bash
# Show current state
terraform show

# List resources in state
terraform state list

# Get specific resource
terraform state show azurerm_linux_function_app.main
```

### View Backend State
```bash
# Download state file (for inspection only, DO NOT EDIT)
az storage blob download \
  --account-name saiacterraformstate \
  --container-name tfstateouscoll \
  --name san.ouscolldev.terraform.tfstate \
  --file state-backup.tfstate \
  --auth-mode login
```

### Cost Estimation
**Expected Monthly Cost (Dev):**
- App Service Plan (B1): ~$13-15/month
- Storage Account (LRS): ~$0.50-2/month
- VNet: Free (no gateways)
- Function App: Included in App Service Plan

**Total:** ~$15-20/month for dev environment

---

## 🧹 Cleanup

### Destroy All Resources
```bash
# Preview what will be destroyed
terraform plan -destroy

# Destroy infrastructure
terraform destroy
```

**Type `yes` when prompted.**

**This will delete:**
- ❌ Resource Group
- ❌ VNet and Subnets
- ❌ NSGs
- ❌ Storage Account
- ❌ App Service Plan
- ❌ Function App

**This will NOT delete:**
- ✅ Terraform state (stored in `saiacterraformstate`)
- ✅ Backend storage account
- ✅ Container `tfstateouscoll`

### Selective Cleanup
```bash
# Destroy specific resource
terraform destroy -target=azurerm_linux_function_app.main

# Remove from state without destroying
terraform state rm azurerm_linux_function_app.main
```

---

## 📚 Next Steps

After successful deployment and testing:

1. **Deploy Application Code**
   ```bash
   func azure functionapp publish rai-san-func-ouscoll-dev
   ```

2. **Add Application Insights** (monitoring)
   - Uncomment AI configuration in `main.tf`
   - Run `terraform apply`

3. **Configure Private Endpoints**
   - Add private endpoint for Storage Account
   - Add private endpoint for Function App
   - Link Private DNS zones

4. **Add Key Vault**
   - Store secrets and connection strings
   - Grant Function App managed identity access

5. **Set up CI/CD**
   - GitHub Actions workflow
   - Azure DevOps pipeline

6. **Scale to Other Regions**
   - Copy configuration to `uswest3-minimal`
   - Update VNet CIDR to `10.1.0.0/16`
   - Adjust backend key to `usw3.ouscolldev.terraform.tfstate`

---

## 🔗 Related Documentation

- [Network Topology](../../../NETWORK_TOPOLOGY.md) - Full network architecture
- [Terraform Multi-Region Architecture](../../../AZURE_MULTI_REGION_ARCHITECTURE.md)
- [Function App Documentation](https://learn.microsoft.com/en-us/azure/azure-functions/)
- [VNet Integration](https://learn.microsoft.com/en-us/azure/azure-functions/functions-networking-options)

---

## 📞 Support

**Issues or Questions:**
- Infrastructure Team: infrastructure@audiblehealth.ai
- Slack: #infrastructure-support
- Documentation: [Confluence Wiki](https://wiki.internal)

---

## ✅ Checklist

Before deployment:
- [ ] Azure CLI authenticated
- [ ] Terraform installed (>= 1.5.0)
- [ ] Subscription ID updated in `terraform.tfvars`
- [ ] Access to `RG-IaC` resource group verified
- [ ] Container `tfstateouscoll` exists
- [ ] Reviewed `terraform plan` output

After deployment:
- [ ] All resources created successfully
- [ ] Function App URL accessible
- [ ] VNet integration verified
- [ ] Outputs captured
- [ ] Cost monitoring enabled
- [ ] Documentation updated

---

**Created:** 2025-10-15  
**Last Updated:** 2025-10-15  
**Version:** 1.0  
**Status:** ✅ Ready for Production Testing
