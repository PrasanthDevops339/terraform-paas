# Terraform PaaS Platform

A self-service Platform-as-a-Service solution that enables application teams to deploy AWS infrastructure (ECS Fargate, Lambda, RDS) by simply submitting YAML configuration files. The platform uses Jinja2 templates to generate Terraform code and automatically provisions resources.

## 🎯 Overview

This platform abstracts away Terraform complexity and provides a simple, declarative interface for app teams to deploy their applications. Teams just need to fill out a YAML file with their requirements, and the platform handles:

- Generating Terraform code from templates
- Managing Terraform state
- Provisioning AWS resources
- Ensuring consistent configurations across deployments

## 🏗️ Architecture

```
┌─────────────────────┐
│  App Team           │
│  (Submits YAML)     │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  deploy.py          │
│  (Orchestrator)     │
└──────────┬──────────┘
           │
           ├──► Load & Validate YAML
           │
           ├──► Render Jinja2 Templates
           │
           ├──► Generate Terraform Files
           │
           └──► Execute Terraform
                  │
                  ▼
           ┌─────────────────┐
           │  AWS Resources  │
           │  • ECS Fargate  │
           │  • Lambda       │
           │  • RDS          │
           └─────────────────┘
```

## 📋 Prerequisites

- **Python 3.8+**
- **Terraform 1.0+**
- **AWS CLI** (configured with appropriate credentials)
- **Git**

## 🚀 Quick Start

### 1. Clone the Repository

```bash
cd /path/to/your/workspace
git clone <your-repo-url> terraform-paas
cd terraform-paas
```

### 2. Run Setup

```bash
chmod +x setup.sh
./setup.sh
```

This will:
- Create a Python virtual environment
- Install required dependencies (PyYAML, Jinja2)
- Verify prerequisites

### 3. Configure AWS Credentials

```bash
aws configure
```

Or set environment variables:
```bash
export AWS_ACCESS_KEY_ID="your-access-key"
export AWS_SECRET_ACCESS_KEY="your-secret-key"
export AWS_DEFAULT_REGION="us-east-1"
```

### 4. Create Your Configuration

Copy an example and customize it:

```bash
# For ECS Fargate
cp examples/ecs-fargate-app.yaml config/my-app.yaml

# For Lambda
cp examples/lambda-app.yaml config/my-function.yaml

# For RDS
cp examples/rds-database.yaml config/my-database.yaml
```

Edit the file with your specific requirements.

### 5. Deploy!

```bash
# Generate and plan (dry-run)
./deploy.sh -c config/my-app.yaml -a plan

# Apply changes
./deploy.sh -c config/my-app.yaml -a apply

# Destroy resources
./deploy.sh -c config/my-app.yaml -a destroy --auto-approve
```

## 📁 Project Structure

```
terraform-paas/
├── README.md                 # This file
├── requirements.txt          # Python dependencies
├── setup.sh                  # Setup script
├── deploy.sh                 # Quick deployment wrapper
│
├── scripts/
│   └── deploy.py            # Main orchestration script
│
├── templates/               # Jinja2 templates
│   ├── backend.tf.j2        # Terraform backend config
│   ├── ecs-fargate-main.tf.j2
│   ├── lambda-main.tf.j2
│   ├── rds-main.tf.j2
│   └── outputs.tf.j2
│
├── examples/                # Example YAML configs
│   ├── ecs-fargate-app.yaml
│   ├── lambda-app.yaml
│   └── rds-database.yaml
│
├── config/                  # Your custom configs (gitignored)
│   └── .gitkeep
│
└── deployments/            # Generated Terraform code
    └── <deployment-name>/
        ├── backend.tf
        ├── main.tf
        ├── outputs.tf
        └── config.yaml
```

## 📝 Configuration Reference

### Common Fields (All Service Types)

```yaml
deployment:
  name: "my-app"              # Unique deployment name
  environment: "dev"          # Environment (dev/staging/prod)
  region: "us-east-1"         # AWS region
  service_type: "ecs-fargate" # Service type

backend:
  bucket: "my-state-bucket"   # S3 bucket for Terraform state
  key: "path/to/state.tfstate"
  region: "us-east-1"
  dynamodb_table: "locks"     # DynamoDB table for state locking

tags:                         # Common tags
  Project: "MyApp"
  Team: "Engineering"
```

### ECS Fargate Configuration

See [examples/ecs-fargate-app.yaml](examples/ecs-fargate-app.yaml) for a complete example with:
- Cluster configuration
- Container definitions
- Auto-scaling policies
- Load balancer integration
- Networking setup

### Lambda Configuration

See [examples/lambda-app.yaml](examples/lambda-app.yaml) for a complete example with:
- Function configuration
- Runtime settings
- Environment variables
- VPC configuration
- Event triggers

### RDS Configuration

See [examples/rds-database.yaml](examples/rds-database.yaml) for a complete example with:
- Database engine settings
- Storage configuration
- Backup policies
- Performance insights
- Read replicas

## 🔧 Usage

### Using the Python Script Directly

```bash
# Activate virtual environment first
source venv/bin/activate

# Generate Terraform files only (no execution)
python scripts/deploy.py -c config/my-app.yaml -a generate

# Plan changes
python scripts/deploy.py -c config/my-app.yaml -a plan

# Apply changes (interactive)
python scripts/deploy.py -c config/my-app.yaml -a apply

# Apply with auto-approval
python scripts/deploy.py -c config/my-app.yaml -a apply --auto-approve

# Destroy infrastructure
python scripts/deploy.py -c config/my-app.yaml -a destroy --auto-approve

# Verbose output
python scripts/deploy.py -c config/my-app.yaml -a plan -v
```

### Using the Shell Wrapper

```bash
# The deploy.sh script automatically activates the venv
./deploy.sh -c config/my-app.yaml -a plan
./deploy.sh -c config/my-app.yaml -a apply
./deploy.sh -c config/my-app.yaml -a destroy --auto-approve
```

## 🔄 Workflow for App Teams

1. **Create Configuration**
   - Copy an example YAML file from `examples/`
   - Fill in your application details
   - Save to `config/your-app.yaml`

2. **Validate Configuration**
   ```bash
   ./deploy.sh -c config/your-app.yaml -a generate
   ```
   Review generated Terraform files in `deployments/your-app/`

3. **Review Changes**
   ```bash
   ./deploy.sh -c config/your-app.yaml -a plan
   ```

4. **Deploy**
   ```bash
   ./deploy.sh -c config/your-app.yaml -a apply
   ```

5. **Update**
   - Modify your YAML file
   - Run plan and apply again

6. **Teardown** (when needed)
   ```bash
   ./deploy.sh -c config/your-app.yaml -a destroy --auto-approve
   ```

## 🎓 Examples

### Deploy an ECS Fargate Application

```bash
# Use the example config
./deploy.sh -c examples/ecs-fargate-app.yaml -a apply
```

### Deploy a Lambda Function

```bash
# Customize and deploy
cp examples/lambda-app.yaml config/my-lambda.yaml
# Edit config/my-lambda.yaml
./deploy.sh -c config/my-lambda.yaml -a apply
```

### Deploy an RDS Database

```bash
# For a PostgreSQL database
./deploy.sh -c examples/rds-database.yaml -a plan
```

## 🔐 Security Best Practices

1. **State Management**
   - Always use S3 backend with encryption
   - Enable DynamoDB state locking
   - Restrict S3 bucket access

2. **Secrets**
   - Never store passwords in YAML files
   - Use AWS Secrets Manager or Parameter Store
   - Reference secrets by ARN in configs

3. **IAM Roles**
   - Create roles with least privilege
   - Use role ARNs in configurations
   - Regularly audit permissions

4. **Network Security**
   - Use private subnets for databases
   - Configure security groups properly
   - Enable VPC endpoints where applicable

## 🛠️ Troubleshooting

### Virtual Environment Issues

```bash
# Recreate the virtual environment
rm -rf venv
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Terraform State Lock

If you get a state lock error:

```bash
# Identify the lock
aws dynamodb get-item --table-name terraform-state-lock \
  --key '{"LockID": {"S": "your-state-bucket/your-state-key"}}'

# Force unlock (use with caution!)
cd deployments/your-app
terraform force-unlock <lock-id>
```

### AWS Credentials

```bash
# Verify credentials
aws sts get-caller-identity

# Check current configuration
aws configure list
```

### Template Rendering Issues

```bash
# Generate files only to debug
python scripts/deploy.py -c config/your-app.yaml -a generate -v

# Check generated files
cat deployments/your-app/main.tf
```

## 🤝 Contributing

To add support for new AWS services:

1. Create a new Jinja2 template in `templates/`
2. Add example YAML in `examples/`
3. Update the orchestrator script if needed
4. Test thoroughly
5. Update this README

## 📚 References

- [Terraform Modules Repository](https://github.com/PrasanthDevops339/AWS-Terraform-Playground)
- [Jinja2 Documentation](https://jinja.palletsprojects.com/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)

## 📄 License

This project is licensed under the MIT License.

## 👥 Support

For issues or questions:
1. Check the troubleshooting section
2. Review example configurations
3. Open an issue in the repository

---

**Built with ❤️ for Platform Engineering**
