# IAM user for ecommerce app
resource "aws_iam_user" "ecommerce" {
  name = "ecommerce-app-user"
  tags = {
    Project = "amazona"
  }
}

# IAM policy for S3 access
resource "aws_iam_policy" "ecommerce_s3_policy" {
  name        = "ecommerce-s3-policy"
  description = "Allow ecommerce app to access its S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = aws_s3_bucket.ecommerce.arn
      },
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.ecommerce.arn}/*"
      }
    ]
  })
}

# Attach policy to user
resource "aws_iam_user_policy_attachment" "ecommerce_attach" {
  user       = aws_iam_user.ecommerce.name
  policy_arn = aws_iam_policy.ecommerce_s3_policy.arn
}

# Access keys for IAM user
resource "aws_iam_access_key" "ecommerce" {
  user = aws_iam_user.ecommerce.name
}

# Output credentials (⚠️ sensitive, don’t commit outputs)
output "ecommerce_aws_access_key_id" {
  value     = aws_iam_access_key.ecommerce.id
  sensitive = true
}

output "ecommerce_aws_secret_access_key" {
  value     = aws_iam_access_key.ecommerce.secret
  sensitive = true
}
