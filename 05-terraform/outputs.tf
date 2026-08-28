output "website_url" {
  description = "Open this in a browser after apply"
  value       = "http://${aws_instance.web.public_ip}"
}

output "s3_bucket_name" {
  value = aws_s3_bucket.backups.bucket
}
