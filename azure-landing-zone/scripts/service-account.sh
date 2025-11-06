#!/bin/bash

# Service Principal Creation Script for Azure Landing Zone
# Creates a service principal with management group permissions

set -euo pipefail

# Default values
DEFAULT_SP_NAME="alz-platform-svc"
DEFAULT_MG_ID="mg-root"
DEFAULT_ROLE="Contributor"
CREATE_SECRET=false

# Function to display usage
usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Creates an Azure service principal with management group permissions.

OPTIONS:
    -n, --name          Service principal name (default: $DEFAULT_SP_NAME)
    -m, --mg-id         Management group ID (default: $DEFAULT_MG_ID)
    -r, --role          Role assignment (default: $DEFAULT_ROLE)
    -s, --subscription  Subscription ID (optional, uses current if not specified)
    --create-secret     Create a client secret (default: no secret created)
    -h, --help          Display this help message

EXAMPLES:
    $0                                          # Use all defaults (no secret)
    $0 -n "my-sp" -m "my-mg-id"                # Custom name and MG ID (no secret)
    $0 -n "deploy-sp" --create-secret          # Custom name with client secret
    $0 --create-secret -r "Contributor"        # With secret and custom role

EOF
}

# Function to log messages
log() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

# Function to check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check if Azure CLI is installed
    if ! command -v az &> /dev/null; then
        log "ERROR: Azure CLI is not installed. Please install it first."
        exit 1
    fi
    
    # Check if logged in to Azure
    if ! az account show &> /dev/null; then
        log "ERROR: Not logged in to Azure. Please run 'az login' first."
        exit 1
    fi
    
    log "Prerequisites check passed."
}

# Function to validate management group exists
validate_management_group() {
    local mg_id="$1"
    
    log "Validating management group: $mg_id"
    
    if ! az account management-group show --name "$mg_id" &> /dev/null; then
        log "ERROR: Management group '$mg_id' not found or no access."
        log "Available management groups:"
        az account management-group list --query "[].{Name:name, DisplayName:displayName}" -o table 2>/dev/null || true
        exit 1
    fi
    
    log "Management group '$mg_id' validated successfully."
}

# Function to create service principal
create_service_principal() {
    local sp_name="$1"
    local mg_id="$2"
    local role="$3"
    
    log "Creating service principal: $sp_name"
    
    # Check if service principal already exists
    local existing_sp
    existing_sp=$(az ad sp list --display-name "$sp_name" --query "[0].appId" -o tsv 2>/dev/null || echo "")
    
    if [[ -n "$existing_sp" && "$existing_sp" != "null" ]]; then
        log "WARNING: Service principal '$sp_name' already exists with App ID: $existing_sp"
        read -p "Do you want to continue and update role assignments? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log "Operation cancelled."
            exit 0
        fi
        APP_ID="$existing_sp"
    else
        # Create new service principal
        log "Creating new service principal..."
        
        if [[ "$CREATE_SECRET" == true ]]; then
            log "Creating service principal with client secret..."
            local sp_output
            sp_output=$(az ad sp create-for-rbac --name "$sp_name" --skip-assignment --output json)
            
            if [[ $? -ne 0 ]]; then
                log "ERROR: Failed to create service principal with secret."
                exit 1
            fi
            
            APP_ID=$(echo "$sp_output" | jq -r '.appId')
            PASSWORD=$(echo "$sp_output" | jq -r '.password')
            TENANT_ID=$(echo "$sp_output" | jq -r '.tenant')
            
            log "Service principal created successfully with client secret!"
        else
            log "Creating service principal without client secret (certificate-based auth recommended)..."
            local sp_output
            sp_output=$(az ad sp create-for-rbac --name "$sp_name" --create-cert --skip-assignment --output json)
            
            if [[ $? -ne 0 ]]; then
                log "ERROR: Failed to create service principal."
                exit 1
            fi
            
            APP_ID=$(echo "$sp_output" | jq -r '.appId')
            TENANT_ID=$(echo "$sp_output" | jq -r '.tenant')
            
            log "Service principal created successfully without client secret!"
            log "NOTE: Use certificate-based authentication or managed identity for secure access."
        fi
        
        log "App ID: $APP_ID"
        log "Tenant ID: $TENANT_ID"
    fi
    
    # Assign role at management group scope
    log "Assigning '$role' role at management group scope: $mg_id"
    
    local scope="/providers/Microsoft.Management/managementGroups/$mg_id"
    
    # Wait a bit for service principal to propagate
    log "Waiting for service principal to propagate..."
    sleep 30
    
    # Assign role with retry logic
    local retry_count=0
    local max_retries=5
    
    while [[ $retry_count -lt $max_retries ]]; do
        if az role assignment create \
            --assignee "$APP_ID" \
            --role "$role" \
            --scope "$scope" &> /dev/null; then
            log "Role assignment completed successfully."
            break
        else
            retry_count=$((retry_count + 1))
            log "Role assignment attempt $retry_count failed. Retrying in 15 seconds..."
            sleep 15
        fi
    done
    
    if [[ $retry_count -eq $max_retries ]]; then
        log "ERROR: Failed to assign role after $max_retries attempts."
        log "You may need to assign the role manually:"
        log "az role assignment create --assignee $APP_ID --role '$role' --scope '$scope'"
        exit 1
    fi
    
    # Verify role assignment
    log "Verifying role assignment..."
    if az role assignment list --assignee "$APP_ID" --scope "$scope" --query "[?roleDefinitionName=='$role']" -o tsv | grep -q "$role"; then
        log "Role assignment verified successfully."
    else
        log "WARNING: Could not verify role assignment. Please check manually."
    fi
}

# Function to display service principal information
display_sp_info() {
    local sp_name="$1"
    local mg_id="$2"
    local role="$3"
    
    log "=== Service Principal Information ==="
    echo "Name: $sp_name"
    echo "App ID: $APP_ID"
    echo "Tenant ID: ${TENANT_ID:-$(az account show --query tenantId -o tsv)}"
    echo "Management Group: $mg_id"
    echo "Role: $role"
    echo "Scope: /providers/Microsoft.Management/managementGroups/$mg_id"
    
    if [[ -n "${PASSWORD:-}" ]]; then
        echo ""
        echo "=== Credentials (SAVE THESE SECURELY) ==="
        echo "Client Secret: $PASSWORD"
        echo ""
        echo "WARNING: The client secret will not be shown again!"
        echo "Store these credentials securely (e.g., in Azure Key Vault)."
        echo ""
        echo "=== Azure CLI Login Command ==="
        echo "az login --service-principal -u $APP_ID -p <CLIENT_SECRET> --tenant ${TENANT_ID:-$(az account show --query tenantId -o tsv)}"
    else
        echo ""
        echo "=== Authentication Notes ==="
        echo "No client secret was created. Consider using:"
        echo "1. Certificate-based authentication"
        echo "2. Managed Identity (when running in Azure)"
        echo "3. Azure CLI with 'az login' and then 'az account set'"
        echo ""
        echo "To add a client secret later:"
        echo "az ad sp credential reset --id $APP_ID"
    fi
}

# Main function
main() {
    local sp_name="$DEFAULT_SP_NAME"
    local mg_id="$DEFAULT_MG_ID"
    local role="$DEFAULT_ROLE"
    local subscription_id=""
    local create_secret="$CREATE_SECRET"
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -n|--name)
                sp_name="$2"
                shift 2
                ;;
            -m|--mg-id)
                mg_id="$2"
                shift 2
                ;;
            -r|--role)
                role="$2"
                shift 2
                ;;
            -s|--subscription)
                subscription_id="$2"
                shift 2
                ;;
            --create-secret)
                create_secret=true
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                log "ERROR: Unknown option $1"
                usage
                exit 1
                ;;
        esac
    done
    
    # Set global variable for create_secret
    CREATE_SECRET="$create_secret"
    
    # Set subscription if provided
    if [[ -n "$subscription_id" ]]; then
        log "Setting active subscription: $subscription_id"
        az account set --subscription "$subscription_id"
    fi
    
    log "Starting service principal creation process..."
    log "Service Principal Name: $sp_name"
    log "Management Group ID: $mg_id"
    log "Role: $role"
    log "Create Secret: $create_secret"
    
    # Execute main workflow
    check_prerequisites
    validate_management_group "$mg_id"
    create_service_principal "$sp_name" "$mg_id" "$role"
    display_sp_info "$sp_name" "$mg_id" "$role"
    
    log "Service principal creation completed successfully!"
}

# Run main function with all arguments
main "$@"