# Deployment Instructions for Platform Team

## 🚀 Pushing to GitHub

### 1. Create a New Repository on GitHub

Go to GitHub and create a new repository:
- Repository name: `terraform-paas`
- Description: "Self-service Platform-as-a-Service for AWS infrastructure deployment"
- Keep it private initially (or public if you prefer)
- Don't initialize with README (we already have one)

### 2. Connect and Push

```bash
cd /Users/prasanthkorepally/Documents/GitHub/terraform-paas

# Add remote
git remote add origin https://github.com/YOUR_USERNAME/terraform-paas.git

# Or if using SSH
git remote add origin git@github.com:YOUR_USERNAME/terraform-paas.git

# Rename branch to main (if desired)
git branch -M main

# Push to GitHub
git push -u origin main
```

## 🔧 Initial Platform Setup

Before app teams can use the platform, complete these setup tasks:

### 1. AWS Infrastructure Prerequisites

Create the following resources in your AWS account:

#### S3 Bucket for Terraform State
```bash
aws s3 mb s3://your-terraform-state-bucket --region us-east-1
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket your-terraform-state-bucket \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

#### DynamoDB Table for State Locking
```bash
aws dynamodb create-table \
  --table-name terraform-state-lock \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region us-east-1
```

### 2. IAM Roles and Policies

Create IAM roles for different services:

#### ECS Task Execution Role
```bash
# Use AWS Console or CLI to create:
# - ecsTaskExecutionRole (with AmazonECSTaskExecutionRolePolicy)
# - Custom task roles with specific permissions for your apps
```

#### Lambda Execution Role
```bash
# Create with necessary permissions:
# - AWSLambdaBasicExecutionRole
# - Custom policies for VPC access, secrets, etc.
```

#### RDS Monitoring Role
```bash
# Create for Enhanced Monitoring:
# - AmazonRDSEnhancedMonitoringRole
```

### 3. Network Infrastructure

Ensure you have:
- ✅ VPCs configured in each region
- ✅ Public and private subnets
- ✅ NAT Gateways for private subnet internet access
- ✅ Security groups with appropriate rules
- ✅ VPC endpoints (optional, for cost optimization)

### 4. Update Example Configurations

Update the example YAML files with your actual resource IDs:

```bash
# Edit examples with your values
vim examples/ecs-fargate-app.yaml
vim examples/lambda-app.yaml
vim examples/rds-database.yaml

# Update these fields:
# - backend.bucket (your S3 bucket)
# - network.vpc_id
# - network.subnets
# - network.security_groups
# - iam.role_arn
```

### 5. Create a Config Template

Create a template for teams to copy:

```bash
cp examples/ecs-fargate-app.yaml config/TEMPLATE-ecs-fargate.yaml
cp examples/lambda-app.yaml config/TEMPLATE-lambda.yaml
cp examples/rds-database.yaml config/TEMPLATE-rds.yaml

# Update templates with your organization's defaults
```

## 📋 Team Onboarding Checklist

For each new team being onboarded:

### Prerequisites
- [ ] Team has AWS credentials configured
- [ ] Team members have access to the repository
- [ ] Team understands basic YAML syntax
- [ ] Team has attended platform overview session

### Access Setup
- [ ] Create IAM user/role for the team
- [ ] Grant necessary permissions (least privilege)
- [ ] Provide team with AWS credentials
- [ ] Add team to relevant AWS account/OU

### Repository Access
- [ ] Invite team members to GitHub repository
- [ ] Set up branch protection rules
- [ ] Configure required reviewers (if needed)
- [ ] Enable notifications for the team

### First Deployment
- [ ] Team clones repository
- [ ] Team runs `./setup.sh`
- [ ] Team validates setup with `./test.sh`
- [ ] Team creates first config in dev environment
- [ ] Platform team reviews config
- [ ] Team performs first deployment
- [ ] Team verifies resources in AWS Console

### Knowledge Transfer
- [ ] Share QUICKSTART.md with team
- [ ] Walk through example configurations
- [ ] Demonstrate deployment process
- [ ] Show how to troubleshoot common issues
- [ ] Provide contact for platform support

## 🔐 Security Configuration

### 1. Branch Protection Rules

Configure on GitHub:
- Require pull request reviews
- Require status checks to pass
- Restrict who can push to main branch
- Require signed commits (optional)

### 2. Secrets Management

**Never commit these to the repository:**
- AWS credentials
- Database passwords
- API keys
- Private keys

**Instead:**
- Use AWS Secrets Manager
- Reference secrets by ARN in YAML configs
- Use IAM roles for service-to-service auth

### 3. Access Control

Set up proper IAM policies:
```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject"
      ],
      "Resource": "arn:aws:s3:::your-terraform-state-bucket/apps/${aws:username}/*"
    }
  ]
}
```

## 📊 Monitoring and Observability

### CloudWatch Dashboards

Create dashboards for:
- Terraform state access patterns
- Deployment frequency
- Resource costs by team
- Error rates

### Logging

Enable CloudTrail logging for:
- S3 state bucket access
- DynamoDB state lock operations
- IAM role assumptions

### Alerting

Set up alerts for:
- Failed deployments
- State lock timeouts
- Unusual resource creation
- Cost thresholds

## 🧪 Testing the Platform

### Run the Test Suite
```bash
./test.sh
```

### Test Each Service Type

```bash
# ECS Fargate
./deploy.sh -c examples/ecs-fargate-app.yaml -a plan

# Lambda
./deploy.sh -c examples/lambda-app.yaml -a plan

# RDS
./deploy.sh -c examples/rds-database.yaml -a plan
```

### Validate Generated Terraform

```bash
# Generate files
./deploy.sh -c examples/ecs-fargate-app.yaml -a generate

# Review generated code
cat deployments/my-app/main.tf
cat deployments/my-app/backend.tf

# Validate Terraform
cd deployments/my-app
terraform validate
```

## 📝 Documentation Updates

Before going live, update:

1. **README.md**
   - Add your organization's contact information
   - Update S3 bucket names to your actual buckets
   - Add organization-specific policies

2. **QUICKSTART.md**
   - Update with your network IDs
   - Add organization-specific examples
   - Include internal support channels

3. **Examples**
   - Use real VPC/subnet IDs from your environment
   - Add realistic tagging schemes
   - Include cost center information

## 🚦 Go-Live Checklist

- [ ] AWS infrastructure prerequisites created
- [ ] IAM roles and policies configured
- [ ] Repository pushed to GitHub
- [ ] Branch protection rules enabled
- [ ] Examples updated with actual IDs
- [ ] Test script passes successfully
- [ ] Documentation reviewed and updated
- [ ] First test deployment successful
- [ ] Platform team trained
- [ ] Support process defined
- [ ] Monitoring and alerting configured
- [ ] Communication sent to app teams

## 📞 Support Model

Define how teams get help:

### Self-Service (Tier 0)
- Documentation
- Example configs
- Troubleshooting guides

### Platform Team Support (Tier 1)
- Slack channel: #terraform-paas
- Email: platform-team@company.com
- Office hours: Tuesday/Thursday 2-3pm

### Escalation (Tier 2)
- Complex AWS issues
- Module development
- Architecture reviews

## 🎓 Training Materials

Create and share:
- [ ] Platform overview presentation
- [ ] Video walkthrough of first deployment
- [ ] Common patterns guide
- [ ] Troubleshooting runbook
- [ ] FAQ document

## 📈 Success Metrics

Track these metrics:
- Number of teams onboarded
- Number of deployments per week
- Average deployment time
- Deployment success rate
- Time to first deployment for new teams
- Support ticket volume

## 🔄 Continuous Improvement

Schedule regular reviews:
- Weekly: Check deployment metrics
- Monthly: Review team feedback
- Quarterly: Evaluate new AWS services to support
- Annually: Platform architecture review

---

**Remember**: This platform is meant to enable teams, not restrict them. Be responsive to feedback and continuously improve the developer experience.

**Good luck with your Platform-as-a-Service rollout! 🚀**
