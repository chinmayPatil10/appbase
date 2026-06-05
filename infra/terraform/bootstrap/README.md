# Terraform bootstrap

One-time bootstrap that creates the GCP project + GCS bucket holding remote Terraform state for every other environment.

Run this **once** with local state. After it succeeds you don't run it again — env stacks use the bucket as their backend.

```bash
cd infra/terraform/bootstrap
terraform init
terraform apply \
  -var="project_id=appbase-tf-state" \
  -var="org_id=$GCP_ORG_ID" \
  -var="billing_account=$GCP_BILLING_ACCOUNT"
```

The output `state_bucket` is what you wire into each env's `backend.tf`.

> Keep the resulting `terraform.tfstate` somewhere safe (1Password, encrypted vault). It bootstraps the rest of the world.
