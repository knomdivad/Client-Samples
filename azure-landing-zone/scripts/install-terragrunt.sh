#!/usr/bin/env bash

set -euo pipefail

# Change this to the version you want
TERRAGRUNT_VERSION="v0.78.4"

# Detect OS and Architecture
OS=$(uname | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

if [[ "$ARCH" == "x86_64" ]]; then
  ARCH="amd64"
elif [[ "$ARCH" == "arm64" || "$ARCH" == "aarch64" ]]; then
  ARCH="arm64"
else
  echo "Unsupported architecture: $ARCH"
  exit 1
fi

# Download Terragrunt binary
DOWNLOAD_URL="https://github.com/gruntwork-io/terragrunt/releases/download/${TERRAGRUNT_VERSION}/terragrunt_${OS}_${ARCH}"

echo "Downloading Terragrunt from $DOWNLOAD_URL"
curl -L -o terragrunt "$DOWNLOAD_URL"

# Make it executable
chmod +x terragrunt

# Move to /usr/local/bin or ask for custom path
sudo mv terragrunt /usr/local/bin/terragrunt

echo "Terragrunt ${TERRAGRUNT_VERSION} installed successfully!"
terragrunt --version