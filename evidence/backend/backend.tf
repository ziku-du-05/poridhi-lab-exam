terraform {
  # The S3 backend is configured via partial configuration.
  # The values live in backend.hcl and are supplied at init time:
  #   terraform init -backend-config=backend.hcl
  backend "s3" {}
}
