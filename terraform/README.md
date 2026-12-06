# Terraform remote state

This root module stores Terraform state in the S3 bucket configured in
`versions.tf` (`terraform-backend-s3-107651266549-ap-southeast-2-an`) in
`ap-southeast-2`, and uses an S3 lock file. Create the bucket before initializing
Terraform; the backend does not create it. Keep the bucket private, enable
versioning and encryption, and grant the Terraform identity only the required
access to this bucket and the state/lock objects.

For local use, configure AWS credentials with access to the bucket, then run:

```sh
terraform init
```

For GitHub Actions, configure the existing AWS credential secrets with an
identity authorized to access the configured state bucket and lock objects.
Runs without AWS credentials use backend-disabled initialization for validation
only.

If migrating an existing local state, back it up and run
`terraform init -migrate-state`. State may contain sensitive values, so do not
commit local state files or backend credentials.
