# Set variables
$tenantID = "ddddd"
$mgmtSubID = "xxxxx"
$resourceGroupName = "rg-infops-prd-cc"
$storageAccountName = "stcompinfopsf6k9"

# Connect to Azure and set the current subscription
Clear-AzContext
Connect-AzAccount -TenantId $tenantID
Set-AzContext -Subscription $mgmtSubID

# Get storage account key
$ACCOUNT_KEY=(Get-AzStorageAccountKey -ResourceGroupName $resourceGroupName -Name $storageAccountName)[0].value
$env:ARM_ACCESS_KEY=$ACCOUNT_KEY

# Connect to Az CLI using service principal
az login --tenant $tenantID
