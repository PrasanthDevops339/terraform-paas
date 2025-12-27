#!/bin/bash
# Quick deployment script wrapper

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if virtual environment is activated
if [ -z "$VIRTUAL_ENV" ]; then
    echo -e "${YELLOW}⚠️  Virtual environment not activated${NC}"
    echo "Activating virtual environment..."
    
    if [ -f "venv/bin/activate" ]; then
        source venv/bin/activate
    else
        echo -e "${RED}❌ Virtual environment not found. Run ./setup.sh first${NC}"
        exit 1
    fi
fi

# Default values
ACTION="plan"
CONFIG_FILE=""
AUTO_APPROVE=""

# Help function
show_help() {
    echo "Terraform PaaS Quick Deploy Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -c, --config FILE       Path to YAML configuration file (required)"
    echo "  -a, --action ACTION     Action to perform: generate|plan|apply|destroy (default: plan)"
    echo "  --auto-approve          Skip interactive approval (for apply/destroy)"
    echo "  -h, --help              Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -c examples/ecs-fargate-app.yaml"
    echo "  $0 -c config/my-app.yaml -a apply"
    echo "  $0 -c config/my-app.yaml -a apply --auto-approve"
    echo "  $0 -c config/my-app.yaml -a destroy --auto-approve"
    echo ""
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -c|--config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        -a|--action)
            ACTION="$2"
            shift 2
            ;;
        --auto-approve)
            AUTO_APPROVE="--auto-approve"
            shift
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo -e "${RED}Unknown option: $1${NC}"
            show_help
            exit 1
            ;;
    esac
done

# Validate required arguments
if [ -z "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ Configuration file is required${NC}"
    show_help
    exit 1
fi

if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${RED}❌ Configuration file not found: $CONFIG_FILE${NC}"
    exit 1
fi

# Run the deployment script
echo -e "${GREEN}🚀 Starting deployment with action: $ACTION${NC}"
echo ""

python scripts/deploy.py -c "$CONFIG_FILE" -a "$ACTION" $AUTO_APPROVE

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo ""
    echo -e "${GREEN}✅ Deployment completed successfully!${NC}"
else
    echo ""
    echo -e "${RED}❌ Deployment failed${NC}"
fi

exit $EXIT_CODE
