# Service Principal Requirements

## Create Service Principal
```
az ad sp create-for-rbac
  --name "<your-service-principal-name>" \
  --role Contributor \
  --scopes /subscriptions/<your-subscription-id>
```

## Get Service Principal ID
```
az ad sp list
   --display-name "<your-service-principal-name>" \
   --query "[0].appId" \
   -o tsv
```

## Create Service Principal Secret
```
az ad app credential reset \
  --id <SP_APP_ID> \
  --append --query password \
  -o tsv
```

## Set Service Princiapal Permissions on Management Group
```
az account management-group list --output table`
```

```
az role assignment create --assignee "<SP_APP_ID>" \
  --role "Contributor" \
  --scope "/providers/Microsoft.Management/managementGroups/<MGMT_GROUP_ID>"
```