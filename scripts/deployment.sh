#!/usr/bin/env bash
set -euo pipefail

echo "=== HA Architecture Demo deploy script ==="
echo "This script demonstrates basic steps. Review templates before running."

# 1) CloudFormation deploy (example)
STACK_NAME="ha-architecture-demo"
CFN_TEMPLATE="infrastructure/cloudformation-template.yaml"

echo "Deploying CloudFormation stack: $STACK_NAME ..."
aws cloudformation deploy --stack-name "$STACK_NAME" \\
  --template-file "$CFN_TEMPLATE" \\
  --capabilities CAPABILITY_NAMED_IAM

echo "CloudFormation deployment requested. Use AWS Console or CLI to monitor."

# 2) Terraform deploy (example)
echo "Initializing Terraform in infrastructure/terraform ..."
pushd infrastructure/terraform > /dev/null
if [ ! -d ".terraform" ]; then
  terraform init
fi
terraform apply -auto-approve
popd

echo "Deployment scripts finished. Clean up resources when done to avoid charges."
