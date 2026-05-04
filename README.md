# 🚀 DevOps Automation Suite — Ansible · Terraform · Jenkins · AWS

> End-to-end Infrastructure Automation — from provisioning to deployment, fully automated using industry-standard DevOps tools.

---

## 📌 Project Overview

This project demonstrates a **complete DevOps automation pipeline** that covers:

- **Infrastructure Provisioning** using Terraform (AWS)
- **Configuration Management** using Ansible
- **CI/CD Pipeline** using Jenkins
- **Cloud Automation** using AWS CLI & native services

Everything is code-driven, repeatable, and production-ready.

---

## 🏗️ Architecture

```
Developer pushes code
        │
        ▼
┌──────────────────┐
│   GitHub Repo    │  ← Source of Truth
└────────┬─────────┘
         │ Webhook Trigger
         ▼
┌──────────────────┐
│  Jenkins Server  │  ← CI/CD Orchestrator
│  (EC2 Instance)  │
└────────┬─────────┘
         │
    ┌────┴────┐
    │         │
    ▼         ▼
┌───────┐  ┌──────────────────┐
│ Build │  │ Terraform Plan/  │
│ Test  │  │ Apply            │
└───┬───┘  └────────┬─────────┘
    │               │ Provisions AWS Resources
    │               ▼
    │    ┌──────────────────────────────┐
    │    │         AWS Cloud            │
    │    │  ┌──────┐  ┌──────────────┐ │
    │    │  │ VPC  │  │   EC2 / ASG  │ │
    │    │  └──────┘  └──────────────┘ │
    │    │  ┌──────┐  ┌──────────────┐ │
    │    │  │  S3  │  │  RDS / ELB   │ │
    │    │  └──────┘  └──────────────┘ │
    │    └────────────────┬─────────────┘
    │                     │
    ▼                     ▼
┌─────────────────────────────────────┐
│           Ansible Playbooks         │
│  • Install dependencies             │
│  • Configure servers                │
│  • Deploy application               │
│  • Manage secrets & env vars        │
└─────────────────────────────────────┘
```

---

## 🛠️ Tech Stack

| Tool          | Purpose                              | Version  |
|---------------|--------------------------------------|----------|
| **Terraform** | Infrastructure as Code (IaC)         | >= 1.5.x |
| **Ansible**   | Configuration Management & Deployment| >= 2.14  |
| **Jenkins**   | CI/CD Pipeline Orchestration         | >= 2.400 |
| **AWS**       | Cloud Infrastructure                 | -        |
| **GitHub**    | Source Code Management + Webhooks    | -        |

---

## 📁 Project Structure

```
devops-automation/
│
├── terraform/                    # Infrastructure as Code
│   ├── main.tf                   # Main resource definitions
│   ├── variables.tf              # Input variables
│   ├── outputs.tf                # Output values
│   ├── provider.tf               # AWS provider config
│   └── modules/
│       ├── vpc/                  # VPC, subnets, routing
│       ├── ec2/                  # EC2 instances & ASG
│       ├── rds/                  # Database layer
│       └── alb/                  # Load balancer
│
├── ansible/                      # Configuration Management
│   ├── inventory/
│   │   ├── hosts.ini             # Static inventory
│   │   └── aws_ec2.yml           # Dynamic inventory (AWS)
│   ├── playbooks/
│   │   ├── setup.yml             # Server baseline setup
│   │   ├── deploy.yml            # Application deployment
│   │   └── rollback.yml          # Rollback playbook
│   ├── roles/
│   │   ├── common/               # Base packages & hardening
│   │   ├── nginx/                # Web server setup
│   │   ├── app/                  # Application setup
│   │   └── monitoring/           # Monitoring agents
│   └── group_vars/
│       ├── all.yml               # Global variables
│       └── prod.yml              # Production overrides
│
├── jenkins/                      # CI/CD Pipeline
│   ├── Jenkinsfile               # Declarative pipeline
│   ├── jenkins-setup.sh          # Jenkins bootstrap script
│   └── plugins.txt               # Required Jenkins plugins
│
├── scripts/                      # Utility Scripts
│   ├── bootstrap.sh              # First-run setup
│   ├── aws-setup.sh              # AWS CLI configuration
│   └── cleanup.sh                # Teardown resources
│
└── docs/                         # Documentation
    ├── architecture.md
    ├── runbook.md
    └── troubleshooting.md
```

---

## ✅ Prerequisites

Before you begin, ensure you have the following installed:

- [ ] AWS CLI configured (`aws configure`)
- [ ] Terraform >= 1.5.x (`terraform --version`)
- [ ] Ansible >= 2.14 (`ansible --version`)
- [ ] Jenkins server running (EC2 or local)
- [ ] Python 3.8+ (for Ansible)
- [ ] Git

---

## 🚀 Quick Start

### Step 1 — Clone the Repository

```bash
git clone https://github.com/yourusername/devops-automation-suite.git
cd devops-automation-suite
```

### Step 2 — Configure AWS Credentials

```bash
aws configure
# Enter: AWS Access Key ID
# Enter: AWS Secret Access Key
# Enter: Default region (e.g. ap-south-1)
# Enter: Output format (json)
```

### Step 3 — Provision Infrastructure with Terraform

```bash
cd terraform/

# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Apply infrastructure
terraform apply -auto-approve
```

**Resources Created:**
- VPC with public & private subnets
- EC2 instances (web + app layer)
- RDS database (MySQL/PostgreSQL)
- Application Load Balancer
- Security Groups & IAM Roles
- S3 bucket for state & artifacts

### Step 4 — Configure Servers with Ansible

```bash
cd ../ansible/

# Test connectivity
ansible all -m ping -i inventory/aws_ec2.yml

# Run baseline setup
ansible-playbook playbooks/setup.yml -i inventory/aws_ec2.yml

# Deploy application
ansible-playbook playbooks/deploy.yml -i inventory/aws_ec2.yml
```

### Step 5 — Setup Jenkins Pipeline

```bash
cd ../jenkins/

# Run Jenkins setup script
bash jenkins-setup.sh

# Access Jenkins at: http://<jenkins-ec2-ip>:8080
# Create a new pipeline job and point to this repo's Jenkinsfile
```

### Step 6 — Trigger Your First Pipeline

Push a commit to `main` branch — Jenkins webhook will automatically:

1. Pull latest code
2. Run tests
3. Run Terraform plan/apply
4. Execute Ansible deploy playbook
5. Notify on Slack/email

---

## 🔁 Jenkins Pipeline Stages

```groovy
pipeline {
    agent any
    stages {
        stage('Checkout')       { ... }  // Pull source code
        stage('Lint & Test')    { ... }  // Run tests
        stage('Terraform Plan') { ... }  // Preview infra changes
        stage('Terraform Apply'){ ... }  // Provision resources
        stage('Ansible Deploy') { ... }  // Configure & deploy
        stage('Health Check')   { ... }  // Verify deployment
        stage('Notify')         { ... }  // Send notifications
    }
}
```

---

## 🔐 Environment Variables & Secrets

All secrets are managed via Jenkins Credentials / AWS Secrets Manager. Never hardcode credentials.

| Variable               | Description                  | Source                  |
|------------------------|------------------------------|-------------------------|
| `AWS_ACCESS_KEY_ID`    | AWS Access Key               | Jenkins Credentials     |
| `AWS_SECRET_ACCESS_KEY`| AWS Secret Key               | Jenkins Credentials     |
| `DB_PASSWORD`          | Database password            | AWS Secrets Manager     |
| `ANSIBLE_VAULT_PASS`   | Ansible vault password       | Jenkins Credentials     |
| `SLACK_WEBHOOK_URL`    | Slack notification URL       | Jenkins Credentials     |

---

## 🌍 AWS Resources Managed

| Resource          | Tool      | Description                        |
|-------------------|-----------|------------------------------------|
| VPC + Subnets     | Terraform | Network isolation & routing        |
| EC2 Instances     | Terraform | Web & application servers          |
| IAM Roles         | Terraform | Least-privilege access             |
| Security Groups   | Terraform | Network firewall rules             |

---

## 📊 Key Features

- **Idempotent** — Run playbooks and Terraform multiple times safely
- **Modular** — Terraform modules are reusable across environments
- **Dynamic Inventory** — Ansible auto-discovers EC2 instances via AWS tags
- **Rollback Support** — Ansible rollback playbook for instant recovery
- **Secrets Management** — Ansible Vault + AWS Secrets Manager integration
- **Multi-Environment** — Dev, Staging, Prod separation via Terraform workspaces

---

## 🐛 Troubleshooting

| Issue                          | Solution                                              |
|--------------------------------|-------------------------------------------------------|
| `terraform init` fails         | Check AWS credentials & region configuration          |
| Ansible ping fails             | Verify EC2 security groups allow SSH (port 22)        |
| Jenkins can't reach EC2        | Check Jenkins IAM role & VPC security group rules     |
| Terraform state lock error     | Run `terraform force-unlock <lock-id>`                |
| Ansible vault error            | Ensure `ANSIBLE_VAULT_PASS` is set correctly          |

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/my-feature`)
3. Commit your changes (`git commit -m 'Add some feature'`)
4. Push to the branch (`git push origin feature/my-feature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Your Name**  
🔗 [LinkedIn](https://linkedin.com/in/yourprofile) | 🐙 [GitHub](https://github.com/yourusername)

---

> ⭐ If this project helped you, please give it a star! It helps others discover it.
