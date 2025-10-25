# E-commerce-platform using MERN stack
## 📌 Project Overview
This project demonstrates an E-coomerce Website using MERN stack and deployed using IaC (Terraform), Automate the creation of AMI using  (Packer) , Configuration Management (Ansible), Container Orchestration EKS(Kubernetes on AWS), CI/CD automation (Jenkins), and GitOps workflows (ArgoCD).

## 🧱 Architecture Design
![Design Diagram](src/design.svg)

## Prerequisites 
*Before you begin, ensure the following tools are installed on your local machine:*
- Docker - for containerization and local debugging
- Terraform - for infrastructure provisioning
- Packer for EC2 Custom AMI Provisioning 
- AWS CLI - for managing AWS resources
- Ansible for EC2 Configuration Management
- kubectl for  connecting to eks cluster from your local machine
## 🚀 ArgoCD Implementation (GitOps)
### ⚙️ Core Components
### 1. **Application Controller**
- Continuously monitors applications and compares the **desired state** (from Git) with the **live state** (in the Kubernetes cluster).
- Automatically syncs or alerts when differences are detected.
### 2. **Repository Server**
- Manages and caches Git repository content.
- Generates Kubernetes manifests from declarative definitions such as Helm charts or Kustomize templates.
### 3. **API Server**
- Provides a **REST API** and **gRPC interface** for interaction with the ArgoCD UI, CLI, and CI/CD tools.
- Handles authentication, RBAC, and communication between components.
### 4. **GitOps Engine**
- The core engine responsible for **diffing** desired vs live states.
- Ensures that deployments are deterministic, auditable, and version-controlled.
---
## 🔄 CI/CD Pipeline Flow
## ⚙️ Pipeline Stages
### 1. **Code Commit**
- A **developer** pushes the latest application code to the **GitHub repository** (main or feature branch).
### 2. **Build and Push (Jenkins)**
- **Jenkins** automatically triggers a pipeline upon detecting a new commit.
- The pipeline:
  - Builds the application Docker image.
  - Tags the image (e.g., with commit SHA or version).
  - Pushes the image to **Amazon Elastic Container Registry (ECR)**.
### 3. **Manifest Update**
- Jenkins updates the **Kubernetes deployment manifests** (e.g., in a separate GitOps repo) with the **new image tag**.
- The updated manifests are committed and pushed to the GitOps repository monitored by ArgoCD.
### 4. **GitOps Synchronization (ArgoCD)**
- **ArgoCD** continuously monitors the GitOps repository for manifest changes.
- When updates are detected, ArgoCD syncs the **desired state** to the **EKS cluster**.
### 5. **Deployment to EKS**
- The updated manifests are applied to the **EKS cluster**.
- The application is **deployed or updated automatically**, ensuring the live cluster matches the Git-defined desired state.
---
## 🔐 Secrets Management

I used the **External Secrets Operator (ESO)** to securely manage sensitive data.  
ESO communicates with **AWS Secrets Manager** to retrieve secrets dynamically and inject them into Kubernetes as native `Secret` objects.  
This allows the application to access credentials, API keys, and other sensitive values without hardcoding them in manifests or Terraform code.
## 🚀 Deployment Steps
### 1. Provision Java Application AMI
Step 1: Configure AWS Profile using your AWS secret and access ids with prefered region.
```bash
aws configure
```
Step 2: Validate & Build AMI
```bash
packer validate ec2.pkr.hcl
packer build ec2.pkr.hcl
```
### 2. Create terraform input parameters
Step 1: Create terraform.tfvars in terraform/envs/dev
```hcl
# ================================
# 🌍 Environment Configuration
# ================================
region         = "us-east-1"          # AWS region to deploy resources
environment    = "dev"                # Environment name (e.g., dev, staging, prod)
cluster_name   = "${environment}-eks-cluster"

# ================================
# 🏗️ Networking Configuration
# ================================
vpc_cidr       = "10.0.0.0/16"        # CIDR block for the VPC
subnet_count   = 2                    # Number of subnets to create

# ================================
# 💻 Compute Configuration
# ================================
instance_type  = "t3.medium"          # EC2 instance type for worker nodes
ami_id         = "<AMI Produced by Packer>"  # Custom AMI

# ================================
# 🧩 Application Repositories
# ================================
frontend_repository_name = "${environment}-frontend-repo"
backend_repository_name  = "${environment}-backend-repo"

# ================================
# 🧾 Logging and Monitoring
# ================================
log_retention_days = 7                # CloudWatch log retention in days
```
### 3. Navigate to Secrets manager through management console and configure AWS Secret & Access keys used by application under aws/creds name 
### 4. Start Provisoning for VPC, EC2, ECR,EKS, S3 Bucket
Step 1: Provsion *AWS Resources*
```bash
cd terraform/envs/dev
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```
### 5. Accessing the Application via Custom Domain (Local Setup)
## ⿡ Get the Ingress Controller Service
Run the following command to list all services in the ingress-nginx namespace (or your ingress namespace):
```bash
kubectl get svc -n ingress-nginx
```
you will see an output containing the load balancer DNS name or other resource endpoints.
<your-load-balancer-dns>

## Verify IP with nslookup (optional)
You can also verify the IP address by running:
```bash
nslookup <your-load-balancer-dns>
```
This will return the internal cluster IP for confirmation.
---
## Map the IP to Your Custom Domain on Windows
Open the *hosts file* in Windows using Notepad (as Administrator):
C:\Windows\System32\drivers\etc\hosts
Add a line mapping your Ingress service IP to your custom domain, for example:
<Mapped-IP>  ecomemrce.local
Save the file.

## Access the Application
Now you can open your browser and access your site using the custom domain:
http://ecomemrce.local


## ✅ Example Summary

| Step | Command | Description |
|------|----------|-------------|
| 1 | kubectl get svc -n ingress-nginx | Get Ingress service |
| 2 | nslookup <your-load-balancer-dns> | Verify IP |
| 3 | Edit C:\Windows\System32\drivers\etc\hosts | Map IP to domain |
| 4 | Open http://ecomemrce.local | Access your app |

---
📘 *Tip:* You can add multiple domain mappings for different services if you are running multiple Ingress routes, e.g.:
<Mapped-IP>   ecomemrce.local api.ecomemrce.local

