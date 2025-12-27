#!/bin/bash
# Validation script to check YAML configurations

set -e

if [ $# -eq 0 ]; then
    echo "Usage: $0 <config-file.yaml>"
    exit 1
fi

CONFIG_FILE="$1"

if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Configuration file not found: $CONFIG_FILE"
    exit 1
fi

# Activate virtual environment if needed
if [ -z "$VIRTUAL_ENV" ] && [ -f "venv/bin/activate" ]; then
    source venv/bin/activate
fi

echo "🔍 Validating configuration: $CONFIG_FILE"
echo ""

# Use Python to validate YAML structure
python3 << EOF
import yaml
import sys

try:
    with open('$CONFIG_FILE', 'r') as f:
        config = yaml.safe_load(f)
    
    # Check required fields
    if 'deployment' not in config:
        print("❌ Missing 'deployment' section")
        sys.exit(1)
    
    required = ['name', 'environment', 'service_type']
    for field in required:
        if field not in config['deployment']:
            print(f"❌ Missing deployment.{field}")
            sys.exit(1)
    
    service_type = config['deployment']['service_type']
    supported = ['ecs-fargate', 'lambda', 'rds']
    
    if service_type not in supported:
        print(f"❌ Invalid service_type: {service_type}")
        print(f"   Supported types: {', '.join(supported)}")
        sys.exit(1)
    
    # Check backend configuration
    if 'backend' not in config:
        print("❌ Missing 'backend' section")
        sys.exit(1)
    
    backend_required = ['bucket', 'key', 'region']
    for field in backend_required:
        if field not in config['backend']:
            print(f"❌ Missing backend.{field}")
            sys.exit(1)
    
    # Service-specific validation
    if service_type == 'ecs-fargate' and 'ecs' not in config:
        print("❌ Missing 'ecs' section for ECS Fargate deployment")
        sys.exit(1)
    
    if service_type == 'lambda' and 'lambda' not in config:
        print("❌ Missing 'lambda' section for Lambda deployment")
        sys.exit(1)
    
    if service_type == 'rds' and 'rds' not in config:
        print("❌ Missing 'rds' section for RDS deployment")
        sys.exit(1)
    
    print("✅ Configuration is valid!")
    print("")
    print(f"Deployment Name: {config['deployment']['name']}")
    print(f"Environment: {config['deployment']['environment']}")
    print(f"Service Type: {service_type}")
    print(f"Region: {config['deployment']['region']}")
    
except yaml.YAMLError as e:
    print(f"❌ YAML parsing error: {e}")
    sys.exit(1)
except Exception as e:
    print(f"❌ Validation error: {e}")
    sys.exit(1)

EOF
