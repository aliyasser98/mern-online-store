packer {
    required_plugins {
        amazon = {
        version = ">= 1.0.0"
        source  = "github.com/hashicorp/amazon"
        }
        docker = {
        version = ">= 1.0.0"
        source  = "github.com/hashicorp/docker" 
        }
        ansible = {
        version = ">= 1.0.0"
        source  = "github.com/hashicorp/ansible"
        }
    }
}

locals {
  version   = "1.0.0"
}
source "amazon-ebs" "ec2" {
  ami_name      = locals.version
  instance_type = "t3.medium"
  region        = "us-east-1"
  source_ami= "ami-0360c520857e3138f"
  ssh_username  = "ubuntu"
  tags = {
    Name = "CICD-Server"
  }
}
build {
  sources = [
    "source.amazon-ebs.ec2"
  ]

  provisioner "ansible" {
    playbook_file = "./ansible/playbook.yml"
  }
}