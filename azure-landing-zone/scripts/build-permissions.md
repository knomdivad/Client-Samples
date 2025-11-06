# Permissions for Azure DevOps Service Principals

This document outlines the required Azure RBAC roles for Azure DevOps service principals to perform build and deployment operations.

## Management Groups

The following roles are required at the Management Group level:

- **Management Group Contributor** (`Microsoft.Management/managementGroups/write`)
- **Contributor** (`Microsoft.Authorization/*/write`)
- **User Access Administrator** (`Microsoft.Authorization/roleAssignments/write`) - for role assignments

## Storage Accounts - for Terraform State Files

The following roles are required at the Storage Account level:

- **Storage Account Key Operator Service Role** (`Microsoft.Storage/storageAccounts/listkeys/action`)
- **Storage Blob Data Contributor** (`Microsoft.Storage/storageAccounts/blobServices/containers/blobs/*`)

**Note:** Ensure the service principal has these roles assigned at the appropriate scopes. The full role names and IDs are based on Azure's built-in roles.