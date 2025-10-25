
resource "aws_s3_bucket" "ecommerce" {
  bucket = "amazona-${var.environment}-${random_id.suffix.hex}"

  tags = {
    Name        = "ecommerce-bucket"
    Environment = var.environment
    Project     = "amazona688774"
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}
resource "aws_s3_bucket_ownership_controls" "ecommerce" {
  bucket = aws_s3_bucket.ecommerce.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}
resource "aws_s3_bucket_public_access_block" "ecommerce" {
  bucket = aws_s3_bucket.ecommerce.id

  block_public_acls       = false
  block_public_policy     = false 
  ignore_public_acls      = false
  restrict_public_buckets = false
}
resource "aws_s3_bucket_versioning" "ecommerce" {
  bucket = aws_s3_bucket.ecommerce.id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "ecommerce" {
  bucket = aws_s3_bucket.ecommerce.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Public read policy for static files
resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.ecommerce.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject",
        Effect    = "Allow",
        Principal = "*",
        Action    = "s3:GetObject",
        Resource  = "${aws_s3_bucket.ecommerce.arn}/*"
      }
    ]
  })
}