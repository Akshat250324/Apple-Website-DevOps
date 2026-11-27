
resource "aws_ecr_repository" "apple_website" {
  name                 = "apple-website"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name        = "apple-website"
    Project     = "Apple-Website"
    Environment = "dev"
  }
}

resource "aws_ecr_lifecycle_policy" "apple_website" {
  repository = aws_ecr_repository.apple_website.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Keep latest 10 images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}
