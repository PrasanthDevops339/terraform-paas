#!/bin/bash
# Setup script for Terraform PaaS Platform

set -e

echo "========================================="
echo "Terraform PaaS Platform Setup"
echo "========================================="
echo ""

# Check for Python 3
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is required but not installed."
    exit 1
fi
echo "✅ Python 3 found: $(python3 --version)"

# Check for Terraform
if ! command -v terraform &> /dev/null; then
    echo "⚠️  Terraform not found. Please install Terraform from https://www.terraform.io/downloads"
    echo "   On macOS: brew install terraform"
    exit 1
fi
echo "✅ Terraform found: $(terraform version | head -n 1)"

# Check for AWS CLI (optional but recommended)
if ! command -v aws &> /dev/null; then
    echo "⚠️  AWS CLI not found. It's recommended for managing AWS credentials."
    echo "   On macOS: brew install awscli"
else
    echo "✅ AWS CLI found: $(aws --version)"
fi

# Create virtual environment
echo ""
echo "Creating Python virtual environment..."
python3 -m venv venv

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "Installing Python dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

echo ""
echo "========================================="
echo "✅ Setup Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "1. Activate the virtual environment:"
echo "   source venv/bin/activate"
echo ""
echo "2. Configure your AWS credentials:"
echo "   aws configure"
echo ""
echo "3. Review example configurations in the examples/ directory"
echo ""
echo "4. Create your own config file or use an example:"
echo "   cp examples/ecs-fargate-app.yaml config/my-app.yaml"
echo ""
echo "5. Run the deployment script:"
echo "   python scripts/deploy.py -c config/my-app.yaml -a plan"
echo ""
