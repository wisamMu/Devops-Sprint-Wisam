resource "aws_ecr_repository" "app" {
  name                 = "day13"
  image_tag_mutability = "IMMUTABLE"
  force_delete         = true
}
