# Infrastructure-as-Code Root Repository

## Purpose

This repository contains Infrastructure-as-Code (IaC) for provisioning and managing cloud infrastructure resources across different regions and environments. It uses Terraform to define and deploy resources consistently across Azure.

## Structure

Each regional folder (e.g., `southafricanorth/`) contains the Terraform configuration for that specific region, including:
- Networking infrastructure
- Database resources
- App Service Plans and Web Apps
- Function Apps
- Key Vaults
- Storage accounts
- Log Analytics Workspaces
- Private DNS zones
- Secrets management

## Configuration Scope

### Top-Level Infrastructure Configuration
This repository contains **only top-level infrastructure configurations**. These are shared resources and foundational infrastructure that support multiple applications and services.

### Application-Level Configuration Exception
**Important:** Application or Function App specific configurations (environment variables, app settings, deployment configs, etc.) should **NOT** be stored in this repository. Instead:

- Each application should manage its own configuration in its respective GitHub repository
- Use deployment pipelines to inject configurations from application repositories
- Reference infrastructure outputs (e.g., connection strings) as needed, but avoid hardcoding app-specific settings here

## Migration Notes

### OUS Collector API and Frontend
Currently, the southafricanorth folder contains some configuration for the OUS Collector API and Frontend applications. This configuration needs to be refactored and migrated to:
- **OUS Collector API**: Move to the OUS Collector API application repository
- **Frontend**: Move to the Frontend application repository

This separation ensures each application owns and manages its own deployment and configuration, following the principle of separation of concerns.

## Getting Started

1. Navigate to the desired region folder
2. Review `variables.tf` for customizable parameters
3. Update `terraform.tfvars` with environment-specific values
4. Run `terraform init`, `terraform plan`, and `terraform apply`

## Security

- Never commit sensitive values (secrets, credentials, connection strings) directly
- Use `terraform.tfvars` for local development (ignored by .gitignore)
- Store secrets in Azure Key Vault and reference them appropriately
- Use managed identities where possible
