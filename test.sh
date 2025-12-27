#!/bin/bash
# Quick test to verify the platform setup

echo "🧪 Testing Terraform PaaS Platform Setup"
echo "=========================================="
echo ""

SUCCESS=0
FAIL=0

# Test 1: Check Python
echo -n "1. Checking Python... "
if command -v python3 &> /dev/null; then
    echo "✅ $(python3 --version)"
    ((SUCCESS++))
else
    echo "❌ Python 3 not found"
    ((FAIL++))
fi

# Test 2: Check Terraform
echo -n "2. Checking Terraform... "
if command -v terraform &> /dev/null; then
    echo "✅ $(terraform version | head -n 1)"
    ((SUCCESS++))
else
    echo "❌ Terraform not found"
    ((FAIL++))
fi

# Test 3: Check AWS CLI
echo -n "3. Checking AWS CLI... "
if command -v aws &> /dev/null; then
    echo "✅ $(aws --version 2>&1 | cut -d' ' -f1)"
    ((SUCCESS++))
else
    echo "⚠️  AWS CLI not found (optional but recommended)"
fi

# Test 4: Check Virtual Environment
echo -n "4. Checking virtual environment... "
if [ -d "venv" ]; then
    echo "✅ Virtual environment exists"
    ((SUCCESS++))
else
    echo "❌ Virtual environment not found. Run ./setup.sh"
    ((FAIL++))
fi

# Test 5: Check Python packages (if venv exists)
if [ -d "venv" ]; then
    echo -n "5. Checking Python dependencies... "
    source venv/bin/activate
    if python -c "import yaml, jinja2" 2>/dev/null; then
        echo "✅ All dependencies installed"
        ((SUCCESS++))
    else
        echo "❌ Dependencies missing. Run ./setup.sh"
        ((FAIL++))
    fi
fi

# Test 6: Check AWS credentials
echo -n "6. Checking AWS credentials... "
if aws sts get-caller-identity &> /dev/null; then
    ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
    echo "✅ Credentials configured (Account: $ACCOUNT)"
    ((SUCCESS++))
else
    echo "⚠️  AWS credentials not configured or invalid"
fi

# Test 7: Validate example configs
echo ""
echo "7. Validating example configurations..."
if [ -f "validate.sh" ]; then
    for config in examples/*.yaml; do
        echo -n "   $(basename $config)... "
        if ./validate.sh "$config" &> /dev/null; then
            echo "✅"
            ((SUCCESS++))
        else
            echo "❌"
            ((FAIL++))
        fi
    done
else
    echo "   ❌ validate.sh not found"
    ((FAIL++))
fi

# Test 8: Check required directories
echo ""
echo "8. Checking directory structure... "
REQUIRED_DIRS=("templates" "examples" "scripts" "config" "deployments")
for dir in "${REQUIRED_DIRS[@]}"; do
    echo -n "   $dir/... "
    if [ -d "$dir" ]; then
        echo "✅"
        ((SUCCESS++))
    else
        echo "❌"
        ((FAIL++))
    fi
done

# Test 9: Check required files
echo ""
echo "9. Checking required files... "
REQUIRED_FILES=(
    "README.md"
    "QUICKSTART.md"
    "requirements.txt"
    "setup.sh"
    "deploy.sh"
    "validate.sh"
    "scripts/deploy.py"
)
for file in "${REQUIRED_FILES[@]}"; do
    echo -n "   $file... "
    if [ -f "$file" ]; then
        echo "✅"
        ((SUCCESS++))
    else
        echo "❌"
        ((FAIL++))
    fi
done

# Test 10: Check template files
echo ""
echo "10. Checking Jinja2 templates... "
TEMPLATES=(
    "templates/backend.tf.j2"
    "templates/ecs-fargate-main.tf.j2"
    "templates/lambda-main.tf.j2"
    "templates/rds-main.tf.j2"
    "templates/outputs.tf.j2"
)
for template in "${TEMPLATES[@]}"; do
    echo -n "    $(basename $template)... "
    if [ -f "$template" ]; then
        echo "✅"
        ((SUCCESS++))
    else
        echo "❌"
        ((FAIL++))
    fi
done

# Summary
echo ""
echo "=========================================="
echo "Test Results:"
echo "  ✅ Passed: $SUCCESS"
echo "  ❌ Failed: $FAIL"
echo "=========================================="
echo ""

if [ $FAIL -eq 0 ]; then
    echo "🎉 All tests passed! Platform is ready to use."
    echo ""
    echo "Next steps:"
    echo "  1. Review examples: ls examples/"
    echo "  2. Create your config: cp examples/ecs-fargate-app.yaml config/my-app.yaml"
    echo "  3. Deploy: ./deploy.sh -c config/my-app.yaml -a plan"
    exit 0
else
    echo "⚠️  Some tests failed. Please fix the issues above."
    echo ""
    echo "Common fixes:"
    echo "  - Run ./setup.sh to install dependencies"
    echo "  - Run 'aws configure' to set up AWS credentials"
    echo "  - Install Terraform: brew install terraform"
    exit 1
fi
