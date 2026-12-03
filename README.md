# Azure Serverless Order Platform

An event-driven order API on Azure Functions. The infrastructure is built with Terraform and deployed by Azure DevOps pipelines that use workload identity federation, so no secrets are stored anywhere.

> Work in progress. This is my own portfolio build of patterns I've used in enterprise Azure work, not employer code.

## What it demonstrates

- **Terraform:** reusable modules, separate dev and prod state in a remote azurerm backend
- **Azure DevOps:** plan on every change, apply from main, manual approval before prod
- **Identity:** workload identity federation for the pipeline, managed identities for the apps, least-privilege RBAC
- **Key Vault:** secrets read through Key Vault references, never in code or Terraform state
- **Serverless:** Azure Functions on Flex Consumption with Service Bus, dead-lettering and alerts

## Status

- [ ] Bootstrap: remote state, environment resource groups, pipeline identity
- [ ] Infrastructure modules and pipeline
- [ ] Function code and app pipeline
- [ ] Break-and-fix write-ups

## Repository layout

- `bootstrap/`: one-time setup for state storage, resource groups and the pipeline identity
- `infra/modules/`: reusable Terraform modules
- `infra/envs/`: dev and prod environments
- `src/`: function app code
- `pipelines/`: Azure DevOps YAML pipelines
- `docs/`: architecture and break-and-fix notes