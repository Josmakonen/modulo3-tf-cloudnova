terraform {
  /*Se define la versión de Terraform*/
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws" /*Fabricante de terraform*/
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  /*Se define la region donde se va a desplegar*/
  region = var.region
}

/*se va a crear el bucket S3*/
resource "aws_s3_bucket" "pagina_cloudnova" {
  bucket = var.bucket_name

  tags = {
    Environment = "dev"
    Owner       = "JoseManuel"
    Project     = "Betek"
  }
}

/*Permite que aws me reconzca como propetario del Bucket*/
resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.pagina_cloudnova.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

/* Permitir que S3 funcione como website*/
resource "aws_s3_bucket_website_configuration" "site_config" {
  bucket = aws_s3_bucket.pagina_cloudnova.id

  index_document {
    suffix = "index.html"
  }
}

/*Subir el index*/
resource "aws_s3_object" "index_file" {
  bucket       = aws_s3_bucket.pagina_cloudnova.id
  key          = "index.html"
  source       = "index.html"
  content_type = "text/html" 
  etag         = filemd5("index.html")
}

/*se da permisopara poder acceder a la pagina, se deja en FALSE para omitir restricciones*/
resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.pagina_cloudnova.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

/*esta politica permite que tenga una lectura publica*/
resource "aws_s3_bucket_policy" "allow_public_read" {
  bucket = aws_s3_bucket.pagina_cloudnova.id


  depends_on = [aws_s3_bucket_public_access_block.public_access]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.pagina_cloudnova.arn}/*"
      }
    ]
  })
}

