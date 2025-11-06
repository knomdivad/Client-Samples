#!/usr/bin/env bash

# Terraform Helper Script (Optimized for Ubuntu)
# Usage: ./terraform-helper.sh <command> [args]
# Example: ./terraform-helper.sh init

set -e  # Exit on error

# Ensure Terraform is installed
if ! command -v terraform &>/dev/null; then
    echo "❌ Terraform is not installed. Please install it first." >&2
    exit 1
fi

# Function to print and execute commands
run_command() {
    echo "👉 Running: $*"  # Display the full command
    eval "$@"
}

# Function to initialize Terraform
tf_init() {
    clear
    echo "🚀 Initializing Terraform..."
    run_command terraform init "$@"
}

# Function to apply Terraform configuration
tf_apply() {
    clear
    echo "⚡ Applying Terraform changes..."
    run_command terraform apply -auto-approve "$@"
}

# Function to apply a Terraform plan from <variable>.out
tf_apply_plan() {
    clear
    if [[ -z "$2" ]]; then
        echo "❌ Error: Please provide a plan file name (without .out). Usage: $0 apply-plan <name>" >&2
        exit 1
    fi

    plan_file="$2.out"

    if [[ ! -f "$plan_file" ]]; then
        echo "❌ Error: Plan file '$plan_file' not found!" >&2
        exit 1
    fi

    echo "🚀 Applying Terraform plan from: $plan_file ..."
    run_command terraform apply "$plan_file"
    echo "✅ Plan applied successfully!"
}

# Function to destroy Terraform infrastructure
tf_destroy() {
    clear
    echo "🔥 Destroying Terraform infrastructure..."
    run_command terraform destroy -auto-approve "$@"
}

# Function to validate Terraform configuration
tf_validate() {
    clear
    echo "🔍 Validating Terraform configuration..."
    run_command terraform validate "$@"
}

# Function to plan Terraform changes and save to <variable>.out
tf_plan() {
    clear
    if [[ -z "$2" ]]; then
        echo "❌ Error: Please provide a plan name. Usage: $0 plan <name> [ -var-file=<tfvars> ]" >&2
        exit 1
    fi

    plan_file="$2.out"
    shift 2  # Move past the first two arguments

    echo "📖 Planning Terraform changes and saving to: $plan_file ..."
    run_command terraform plan -out="$plan_file" "$@"
    echo "✅ Plan saved to: $plan_file"
}

# Help function
show_help() {
    echo "Usage: $0 <command> [args]"
    echo ""
    echo "Available commands:"
    echo "  init              - Initialize Terraform"
    echo "  apply             - Apply Terraform configuration"
    echo "  apply-plan <name> - Apply a saved Terraform plan <name>.out"
    echo "  destroy           - Destroy Terraform infrastructure"
    echo "  validate          - Validate Terraform configuration"
    echo "  plan <name> [ -var-file=<tfvars> ] - Show Terraform execution plan and save as <name>.out"
    echo ""
    echo "Example: $0 apply -var-file=myvars.tfvars"
    echo "         $0 plan myplan -var-file=myvars.tfvars"
    echo "         $0 apply-plan myplan"
}

# Check for input
if [[ $# -lt 1 ]]; then
    show_help
    exit 1
fi

# Parse input commands
case "$1" in
    init) tf_init "${@:2}" ;;
    apply) tf_apply "${@:2}" ;;
    apply-plan) tf_apply_plan "$@" ;;
    destroy) tf_destroy "${@:2}" ;;
    validate) tf_validate "${@:2}" ;;
    plan) tf_plan "$@" ;;
    *) show_help ;;
esac