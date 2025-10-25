provider "aws" {
  region = var.region
  profile = "default"
}
module "vpc" {
    source = "../../modules/vpc"
    vpc_cidr = var.vpc_cidr
    environment = var.environment
    region = var.region
    subnet_count = var.subnet_count
}
data "aws_iam_user" "app_user" {
  user_name = "ali"
}
data "aws_secretsmanager_secret" "aws_access" {
  name = "ecommerce/aws-creds"
  
}
locals {
  tags = {
    Example    = "ex-eks-mng"
    GithubRepo = "terraform-aws-eks"
    GithubOrg  = "terraform-aws-modules"
  }
}
module "eks_al2023" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "dev-al2023"
  cluster_version = "1.33"
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access = true
  cluster_addons = {
    coredns                = {}
    eks-pod-identity-agent = {}
    kube-proxy             = {}
    vpc-cni                = {}
  }
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids
  eks_managed_node_groups = {
    example = {
      instance_types = ["m6i.large"]
      ami_type       = "AL2023_x86_64_STANDARD"
      min_size = 2
      max_size = 5
      desired_size = 2
      disk_size    = 20
      iam_role_additional_policies = { AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy", 
                                      AmazonEKSWorkerNodePolicy = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"}
        
    }
  }
  access_entries = {
    ec2_role =    {
      principal_arn = module.ec2.ec2_role_arn
      type          = "EC2"
      policy_associations = {
        view = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
    app_user = {
      principal_arn = data.aws_iam_user.app_user.arn
      type          = "STANDARD"
      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }
  depends_on = [ module.ec2]
  tags = local.tags
}
resource "aws_security_group_rule" "allow_ec2_to_eks" {
  type                     = "ingress"
  from_port                = 443
  to_port                  = 443
  protocol                 = "tcp"
  security_group_id        = module.eks_al2023.cluster_security_group_id
  source_security_group_id = module.vpc.security_group_id
  description              = "Allow all traffic from EKS cluster to EC2 instance"
 depends_on = [ module.eks_al2023, module.ec2,module.vpc ] 
}
resource "null_resource" "bootstrap" {
  provisioner "remote-exec" {
    connection {
    type        = "ssh"
    user        = "ubuntu"
    host        = module.ec2.ec2_public_ip
    private_key = file(module.ec2.private_key_path)
  }
  inline = [ "aws eks update-kubeconfig --region ${var.region} --name ${module.eks_al2023.cluster_name}",
             "for i in {1..10}; do kubectl cluster-info && break || sleep 30; done",
             "for i in {1..15}; do [ $(kubectl get nodes --no-headers | grep -c Ready) -ge 1 ] && break || sleep 30; done",
             "helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx",
             "helm repo update",
             "kubectl create namespace ingress-nginx --dry-run=client -o yaml | kubectl apply -f -",
             "helm upgrade --install ingress-nginx ingress-nginx/ingress-nginx --namespace ingress-nginx --set controller.service.type=LoadBalancer --set controller.metrics.enabled=true --wait --timeout=600s",
             "helm repo add argo https://argoproj.github.io/argo-helm",
             "helm repo update",
             "kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -",
             "helm upgrade --install argocd argo/argo-cd --namespace argocd --set server.service.type=LoadBalancer --set server.extraArgs[0]=--insecure --set configs.params.\"server\\.insecure\"=true --wait --timeout=600s",
             "for i in {1..20}; do kubectl -n argocd get svc argocd-server -o jsonpath='{.status.loadBalancer.ingress[0]}' | grep -q . && break || sleep 30; done",
             "kubectl apply -k github.com/kubernetes-sigs/aws-ebs-csi-driver/deploy/kubernetes/overlays/stable/ecr/?ref=release-1.22",
             "kubectl create namespace ecommerce --dry-run=client -o yaml | kubectl apply -f -",
             "kubectl create serviceaccount app-secrets-sa -n ecommerce --dry-run=client -o yaml | kubectl apply -f -",
             "helm repo add external-secrets https://charts.external-secrets.io",
             "helm repo update",
             "helm install external-secrets external-secrets/external-secrets --namespace external-secrets --create-namespace --set installCRDs=true",
             "aws eks create-pod-identity-association --cluster-name ${module.eks_al2023.cluster_name} --role-arn ${aws_iam_role.secrets_access_role.arn} --namespace external-secrets --service-account external-secrets",
             "kubectl delete pods -n external-secrets --all",
             "sudo mkdir -p /var/lib/jenkins/.kube",
             "sudo cp /home/ubuntu/.kube/config /var/lib/jenkins/.kube/config",
             "sudo chown -R jenkins:jenkins /var/lib/jenkins/.kube",
             "chmod 600 /var/lib/jenkins/.kube/config",
             "ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath=\"{.data.password}\" | base64 -d)",
             "ARGOCD_ENDPOINT=$(kubectl -n argocd get svc argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')",
             "if [ -z \"$ARGOCD_ENDPOINT\" ]; then ARGOCD_ENDPOINT=$(kubectl -n argocd get svc argocd-server -o jsonpath='{.status.loadBalancer.ingress[0].ip}'); fi",
             "NGINX_ENDPOINT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')",
             "if [ -z \"$NGINX_ENDPOINT\" ]; then NGINX_ENDPOINT=$(kubectl -n ingress-nginx get svc ingress-nginx-controller -o jsonpath='{.status.loadBalancer.ingress[0].ip}'); fi",
             "echo 'ArgoCD Server: '$ARGOCD_ENDPOINT > /home/ubuntu/eks_setup_summary.txt",
             "echo 'ArgoCD Username: admin' >> /home/ubuntu/eks_setup_summary.txt",
             "echo 'ArgoCD Password: '$ARGOCD_PASSWORD >> /home/ubuntu/eks_setup_summary.txt",
             "echo 'NGINX Ingress Controller: '$NGINX_ENDPOINT >> /home/ubuntu/eks_setup_summary.txt",
             "echo 'EKS Setup Completed!' >> /home/ubuntu/eks_setup_summary.txt",
             "sudo usermod -aG docker jenkins",
             "sudo systemctl restart jenkins"
      ]
  }
  depends_on = [ module.eks_al2023 ]
}
module "ecr" {
    source = "../../modules/ecr"
    frontend_repository_name = var.frontend_repository_name
    backend_repository_name = var.backend_repository_name
    depends_on = [ module.vpc ]
}
module "ec2" {
    source = "../../modules/ec2"
    instance_type = var.instance_type
    ami_id = var.ami_id
    public_subnet_ids = module.vpc.public_subnet_ids
    security_group_id = module.vpc.security_group_id
    environment = var.environment
    depends_on = [ module.vpc]
}

# module "cloudwatch" {
#     source = "../../modules/cloudwatch"
#     environment = var.environment
#     instance_id = module.ec2.instance_id
#     cluster_name = module.eks_al2023.cluster_name
#     log_retention_days = var.log_retention_days
#     region = var.region
#     depends_on = [ module.ec2, module.eks_al2023, module.vpc ]
# }
module "s3" {
  source = "../../modules/s3"
  environment = var.environment
  depends_on = [ module.vpc ]
}
