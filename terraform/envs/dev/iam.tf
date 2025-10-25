resource "aws_iam_role" "secrets_access_role" {
  name = "secrets-access-role-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid= "AllowEksAuthToAssumeRoleForPodIdentity"
        Effect= "Allow",
        Principal= {
          Service= "pods.eks.amazonaws.com"
        },
        Action= [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
        }
    ]
  })
}
resource "aws_iam_role_policy" "secrets_access_policy" {
  role = aws_iam_role.secrets_access_role.name
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
                "secretsmanager:ListSecrets",
                "secretsmanager:GetSecretValue",
                "secretsmanager:DescribeSecret",
                "secretsmanager:ListSecretVersionIds"
        ],
        Resource = "*"
      }
    ]
  })
}