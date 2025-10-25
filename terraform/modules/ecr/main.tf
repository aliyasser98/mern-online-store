resource "aws_ecrpublic_repository" "ecr_frontend" {
  repository_name = var.frontend_repository_name
}

resource "aws_ecrpublic_repository" "ecr_backend" {
  repository_name = var.backend_repository_name
}
