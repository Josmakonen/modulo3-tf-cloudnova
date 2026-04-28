output "sitio_web_url" {
  description = "URL para acceder a la web de CloudNova"
  value       = "http://${aws_s3_bucket_website_configuration.site_config.website_endpoint}"
}