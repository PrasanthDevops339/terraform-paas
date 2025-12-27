# Terraform PaaS Platform - Quick Start Guide

## 📋 Prerequisites Checklist

- [ ] Python 3.8 or higher
- [ ] Terraform 1.0 or higher
- [ ] AWS CLI configured with credentials
- [ ] Git

## 🚀 5-Minute Setup

### Step 1: Setup
```bash
cd terraform-paas
./setup.sh
```

### Step 2: Activate Environment
```bash
source venv/bin/activate
```

### Step 3: Create Your Config
```bash
# Choose a template based on your needs:

# For containerized apps (ECS Fargate)
cp examples/ecs-fargate-app.yaml config/my-app.yaml

# For serverless functions (Lambda)
cp examples/lambda-app.yaml config/my-function.yaml

# For databases (RDS)
cp examples/rds-database.yaml config/my-database.yaml
```

### Step 4: Edit Configuration
Open your config file and update:
- `deployment.name` - Your app/resource name
- `deployment.environment` - dev/staging/prod
- `backend.bucket` - Your S3 bucket for state
- Service-specific settings (ECS/Lambda/RDS)

### Step 5: Validate
```bash
./validate.sh config/my-app.yaml
```

### Step 6: Deploy
```bash
# Review changes first
./deploy.sh -c config/my-app.yaml -a plan

# Deploy
./deploy.sh -c config/my-app.yaml -a apply
```

## 📝 Common Commands

```bash
# Validate configuration
./validate.sh config/my-app.yaml

# Generate Terraform files only
./deploy.sh -c config/my-app.yaml -a generate

# Plan (dry run)
./deploy.sh -c config/my-app.yaml -a plan

# Apply changes
./deploy.sh -c config/my-app.yaml -a apply

# Destroy resources
./deploy.sh -c config/my-app.yaml -a destroy --auto-approve
```

## 🎯 Service-Specific Quick Starts

### ECS Fargate Application

Required fields in your YAML:
```yaml
deployment:
  name: "my-app"
  service_type: "ecs-fargate"

ecs:
  cluster_name: "my-cluster"
  container:
    name: "my-container"
    image: "your-ecr-repo/image:tag"
    port: 8080
  network:
    vpc_id: "vpc-xxx"
    subnets: ["subnet-xxx"]
```

### Lambda Function

Required fields:
```yaml
deployment:
  name: "my-function"
  service_type: "lambda"

lambda:
  function_name: "my-function"
  runtime: "python3.11"
  handler: "index.lambda_handler"
  code:
    script_path: "./src/function.py"
  iam:
    role_arn: "arn:aws:iam::xxx:role/lambda-role"
```

### RDS Database

Required fields:
```yaml
deployment:
  name: "my-db"
  service_type: "rds"

rds:
  identifier: "my-database"
  engine: "postgres"
  engine_version: "15.4"
  instance_class: "db.t3.medium"
  storage:
    allocated_storage: 100
  network:
    vpc_id: "vpc-xxx"
    subnet_ids: ["subnet-xxx", "subnet-yyy"]
```

## 🔧 Troubleshooting

### Issue: "Terraform not found"
```bash
# macOS
brew install terraform

# Verify
terraform version
```

### Issue: "AWS credentials not configured"
```bash
aws configure
# Enter your access key, secret key, and region
```

### Issue: "Virtual environment activation failed"
```bash
# Recreate the environment
rm -rf venv
./setup.sh
source venv/bin/activate
```

### Issue: "State lock error"
```bash
# Unlock (use with caution)
cd deployments/your-app-name
terraform force-unlock <lock-id>
```

## 📚 File Locations

- **Example configs**: `examples/`
- **Your configs**: `config/`
- **Generated Terraform**: `deployments/<your-app-name>/`
- **Templates**: `templates/`
- **Scripts**: `scripts/`

## 🎓 Learning Resources

1. Review example configs in `examples/` directory
2. Check generated Terraform in `deployments/` after running generate
3. Read the main README.md for detailed documentation

## 💡 Pro Tips

1. **Start with `generate`** - Always generate first to review Terraform code
2. **Use descriptive names** - Makes it easier to manage multiple deployments
3. **Tag everything** - Add meaningful tags in your YAML config
4. **Version your configs** - Keep YAML files in git (separate from this repo)
5. **Test in dev first** - Always test in a dev environment before prod

## 🆘 Getting Help

1. Run validation: `./validate.sh config/your-file.yaml`
2. Check the logs: Look for error messages in the output
3. Review generated files: `cat deployments/your-app/main.tf`
4. Check Terraform plan: Always run `plan` before `apply`

---

**You're ready to go! 🚀**

Start with: `./deploy.sh -c examples/ecs-fargate-app.yaml -a plan`
