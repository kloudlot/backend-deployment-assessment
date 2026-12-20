# Backend Deployment Assessment – AWS | AltSchool Africa

## Project Overview

This project demonstrates the deployment of a containerized Go backend application to Amazon Web Services (AWS) using Terraform for Infrastructure as Code (IaC) and Docker for application containerization.

The infrastructure follows a secure, multi-tier architecture, separating public-facing resources from private application and database resources.

The backend application is deployed on a private EC2 instance and exposed to the internet through an Application Load Balancer (ALB). MongoDB is hosted on a separate private EC2 instance.

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure |
| Terraform | Infrastructure as Code |
| Amazon EC2 | Application, database and bastion servers |
| Amazon VPC | Network isolation |
| Application Load Balancer | Traffic distribution |
| Docker | Application containerization |
| Docker Compose | Container management |
| Go | Backend application |
| MongoDB | Database |
| Amazon Linux 2 | EC2 operating system |
| GitHub | Source control |

## Architecture

The infrastructure is deployed in the `eu-west-1` (Europe – Ireland) AWS region.

### Architecture Diagram

```text
                       INTERNET
                           |
                           |
                  Internet Gateway
                           |
             +-------------+-------------+
             |                           |
       Public Subnet 1              Public Subnet 2
             |                           |
       +-----------+             +----------------+
       |  Bastion  |             | Load Balancer  |
       |   Host    |             |      ALB       |
       +-----------+             +----------------+
                                          |
                                          |
                                  Private Subnet 1
                                          |
                                   +--------------+
                                   | Backend EC2  |
                                   | Docker / Go  |
                                   | Port 8080    |
                                   +--------------+
                                          |
                                          |
                                  Private Subnet 2
                                          |
                                   +--------------+
                                   | MongoDB EC2  |
                                   | Port 27017   |
                                   +--------------+

                    Private Subnets
                           |
                      NAT Gateway
                           |
                    Internet Gateway
```

### Network Configuration

- VPC CIDR: `10.0.0.0/16`
- Two public subnets distributed across different Availability Zones.
- Two private subnets distributed across different Availability Zones.
- Internet Gateway for public internet connectivity.
- NAT Gateway for outbound internet access from private subnets.
- Separate route tables for public and private subnets.

### Security Groups

| Security Group | Allowed Traffic |
|---|---|
| ALB Security Group | HTTP (80) and HTTPS (443) from the internet |
| Bastion Security Group | SSH (22) from the administrator's public IP |
| Backend Security Group | Application traffic (8080) from ALB; SSH (22) from Bastion |
| MongoDB Security Group | MongoDB (27017) from Backend; SSH (22) from Bastion |

The application and database instances are deployed in private subnets and are not directly exposed to the public internet.

## Infrastructure Provisioning with Terraform

Terraform provisions the AWS infrastructure, including:

- VPC and subnet configuration.
- Internet Gateway and NAT Gateway.
- Public and private route tables.
- Security groups.
- EC2 instances.
- SSH key pair.
- Elastic IP for the Bastion host.
- Application Load Balancer.
- Target group and listener configuration.

### Prerequisites

Before provisioning the infrastructure, ensure the following are installed and configured:

- AWS CLI
- Terraform (v1.6 or later)
- Docker
- Git
- An AWS account with the necessary IAM permissions.

### 1. Clone the Repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd backend-deployment-assessment
```

### 2. Configure AWS Credentials

Configure AWS CLI using an IAM identity with the required permissions.

```bash
aws configure
```

Set the AWS region to:

```text
eu-west-1
```

Verify the AWS identity:

```bash
aws sts get-caller-identity
```

### 3. Generate an SSH Key Pair

```bash
ssh-keygen -t ed25519 -f ~/.ssh/backend-assessment-key
```

### 4. Configure Terraform Variables

Navigate to the Terraform directory:

```bash
cd terraform
```

Create a local variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Update `terraform.tfvars` with your configuration:

```hcl
aws_region          = "eu-west-1"
project_name        = "backend-deployment-assessment"
environment         = "dev"
admin_cidr          = "YOUR_PUBLIC_IP/32"
public_key_path     = "~/.ssh/backend-assessment-key.pub"
mongo_root_username = "admin"
mongo_root_password = "YOUR_SECURE_PASSWORD"
```

**Important:** Never commit `terraform.tfvars` or other files containing credentials to GitHub.

### 5. Initialize Terraform

```bash
terraform init
```

The Terraform state is configured to use an encrypted Amazon S3 backend with state locking.

### 6. Format and Validate Configuration

```bash
terraform fmt -recursive
terraform validate
```

### 7. Review the Execution Plan

```bash
terraform plan
```

### 8. Provision the Infrastructure

```bash
terraform apply
```

Review the proposed resources and confirm with `yes`.

### 9. Retrieve Infrastructure Outputs

```bash
terraform output
```

Important outputs include:

- VPC ID
- Application Load Balancer DNS name
- Bastion public IP
- Backend private IP
- MongoDB private IP

## Docker Application Deployment

The Go backend application is packaged using a multi-stage Docker build.

The Dockerfile:

- Uses Go 1.25.1 as the build image.
- Downloads Go dependencies.
- Compiles the application.
- Uses Alpine Linux as the runtime image.
- Runs the application as a non-root user.
- Exposes port `8080`.
- Includes a Docker health check targeting `/health`.

### Docker Compose

Docker Compose manages the backend API container.

MongoDB runs separately on its own private EC2 instance.

To build and start the application:

```bash
docker compose build
docker compose up -d
```

Check the running container:

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs -f api
```

## Database Configuration

MongoDB is deployed on a separate EC2 instance in a private subnet.

The database runs inside a Docker container with persistent storage.

The application connects to MongoDB using an environment variable configured in the `.env` file.

Example configuration:

```env
PORT=8080
MONGO_URI=mongodb://USERNAME:PASSWORD@MONGODB_PRIVATE_IP:27017/much_todo_db?authSource=admin
DB_NAME=much_todo_db
JWT_SECRET_KEY=YOUR_SECURE_JWT_SECRET
JWT_EXPIRATION_HOURS=72
ENABLE_CACHE=false
LOG_LEVEL=INFO
LOG_FORMAT=json
INTEGRATION=true
```

Replace the placeholders with the actual configuration values.

The MongoDB root credentials are managed through Terraform variables and must not be committed to source control.

## Accessing the Backend EC2 Instance

The backend instance is located in a private subnet. Administrative access is provided through the Bastion host.

Connect to the Bastion:

```bash
ssh -i ~/.ssh/backend-assessment-key ec2-user@BASTION_PUBLIC_IP
```

Alternatively, connect directly to the backend using SSH ProxyJump:

```bash
ssh -i ~/.ssh/backend-assessment-key \
  -J ec2-user@BASTION_PUBLIC_IP \
  ec2-user@BACKEND_PRIVATE_IP
```

## Application Access and Verification

The application is exposed through the Application Load Balancer.

Retrieve the ALB DNS name:

```bash
terraform output alb_dns_name
```

Test the health endpoint:

```bash
curl -i http://ALB_DNS_NAME/health
```

Expected result: a successful HTTP response from the application's health endpoint.

### Container Health

On the backend EC2 instance:

```bash
docker compose ps
```

The API container should eventually report:

```text
Up (healthy)
```

### Application Load Balancer Target Health

Use AWS CLI to verify the target group:

```bash
aws elbv2 describe-target-health \
  --target-group-arn "$(aws elbv2 describe-target-groups \
    --names bda-backend-tg \
    --query 'TargetGroups[0].TargetGroupArn' \
    --output text)" \
  --region eu-west-1
```

The backend target should report:

```text
healthy
```

## Repository Structure

```text
backend-deployment-assessment/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── provider.tf
│   ├── versions.tf
│   ├── backend.tf
│   ├── terraform.tfvars.example
│   │
│   └── user_data/
│       ├── backend_setup.sh
│       └── mongodb_setup.sh
│
├── much-to-do/
│   └── Server/
│       └── MuchToDo/
│
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
├── .gitignore
├── evidence/
└── README.md
```

## Security Considerations

The following security practices were implemented:

1. Backend and MongoDB instances are deployed in private subnets.
2. Administrative SSH access is restricted to the administrator's public IP through the Bastion host.
3. Backend application traffic is allowed only from the ALB security group.
4. MongoDB access is restricted to the backend security group.
5. The backend Docker container runs as a non-root user.
6. MongoDB data is stored in a persistent Docker volume.
7. Terraform state is stored in an encrypted S3 backend.
8. Application secrets and credentials are excluded from source control.

## Cost Management

The deployment uses EC2 instances, an Application Load Balancer, NAT Gateway and other AWS networking resources.

These services may incur charges while running.

After completing the assessment and capturing the required evidence, the infrastructure can be removed using:

```bash
terraform destroy
```

Run this command from the Terraform directory and confirm the destruction when prompted.

**Warning:** Destroying the infrastructure removes the deployed resources. Ensure all required assessment evidence and backups have been collected before proceeding.

## Assessment Evidence

Screenshots and other supporting evidence are maintained in the `evidence/` directory.

Recommended evidence includes:

- Terraform initialization and validation.
- Terraform execution plan and successful apply.
- VPC and subnet configuration.
- Security group configuration.
- EC2 instances.
- Application Load Balancer.
- Healthy ALB target group.
- Docker build and running containers.
- Successful application health check.
- Bastion SSH access to private instances.
- Successful API response through the ALB.

## Conclusion

This project demonstrates practical cloud engineering skills through Infrastructure as Code, AWS networking, secure EC2 provisioning, Docker containerization, database deployment, and application delivery using an Application Load Balancer.

The solution provides a structured and repeatable approach to deploying a backend application on AWS while applying basic cloud security and infrastructure management practices.

---

**Author:** <YOUR NAME>

**Course:** AltSchool Africa – Cloud Engineering

**Assessment:** Third Semester – Assessment 1

**Cloud Provider:** Amazon Web Services (AWS)

**AWS Region:** `eu-west-1`

**Repository:** <YOUR_GITHUB_REPOSITORY_URL>
