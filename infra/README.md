# AppBase infrastructure

Everything below is Terraform. The only clicked-through steps are the cold-start prerequisites in [§1](#1-manual-prerequisites-one-time-per-organization). After that, `terraform apply` from `main` provisions an empty-but-ready environment, and every change goes through PR → plan → apply.

## TL;DR for the CTO running this for the first time

1. Do the manual prereqs in §1.
2. Run the bootstrap stack once ([§2](#2-bootstrap-state-bucket)).
3. Add the required secrets/variables to the GitHub repo ([§3](#3-github-repo-configuration)).
4. Open a PR that touches `infra/terraform/**` and merge it. Dev applies automatically. Prod waits for a reviewer approval on the `prod` GitHub Environment ([§4](#4-applying-changes)).

## 1. Manual prerequisites (one-time, per organization)

These cannot be Terraformed because they create the credentials and accounts that Terraform itself runs as. Do them once and record the IDs in a vault.

### 1.1 GCP

- Create (or pick) a **GCP organization**. Note `org_id` (numeric).
- Create a **billing account** with budget alerts. Note the account ID (`XXXXXX-XXXXXX-XXXXXX`).
- Create the user/identity that will run the bootstrap stack and grant them:
  - `roles/resourcemanager.projectCreator` on the org.
  - `roles/billing.user` on the billing account.
- Install gcloud locally: `gcloud auth application-default login` before running the bootstrap.

### 1.2 GitHub

- Create the **GitHub organization** (or use an existing one) and the **repo** that hosts this monorepo.
- Create two **GitHub Environments** in the repo (Settings → Environments): `dev` and `prod`.
  - On `prod`, add yourself as a **required reviewer**. That is what gates prod applies.
- Decide on the GitHub user/role that the OIDC provider will trust. Default: any push to the configured repo, which is what `modules/github-oidc/main.tf` enforces with `attribute.repository`.

### 1.3 Supabase

- Create a Supabase **organization**.
- Create one **project per env**: `appbase-dev` and `appbase-prod`. Record the **project refs** and **db passwords**.
- Generate a **Supabase access token** (Account → Access Tokens) for CI use.

### 1.4 Firebase

- Firebase is enabled by Terraform (the `firebase-hosting-sites` module). The only manual step is picking a stable 4-char **site suffix** per env (e.g. `a1b2`, `c3d4`) so site IDs stay unique even across teardowns.

### 1.5 DNS / domains (deferred)

Real domains are out of scope for APP-3. Sites resolve at their default `*.web.app` URLs.

## 2. Bootstrap state bucket

```bash
cd infra/terraform/bootstrap
gcloud auth application-default login
terraform init
terraform apply \
  -var="project_id=appbase-tf-state" \
  -var="org_id=$GCP_ORG_ID" \
  -var="billing_account=$GCP_BILLING_ACCOUNT"
```

Record the `state_bucket` output. If you changed `project_id`, update `bucket = "..."` in `infra/terraform/envs/{dev,prod}/backend.tf` to match.

> Save the local `terraform.tfstate` for the bootstrap stack somewhere safe (1Password). It's tiny and rarely changes, but losing it means recreating the bucket project.

## 3. GitHub repo configuration

### 3.1 Repository secrets (Settings → Secrets and variables → Actions)

| Secret                     | Where it comes from                                                           |
| -------------------------- | ----------------------------------------------------------------------------- |
| `GCP_ORG_ID`               | §1.1                                                                          |
| `GCP_BILLING_ACCOUNT`      | §1.1                                                                          |
| `GCP_OIDC_PROVIDER_DEV`    | `terraform output -raw github_oidc_provider` from envs/dev after first apply  |
| `GCP_OIDC_PROVIDER_PROD`   | Same, from envs/prod                                                          |
| `GCP_DEPLOYER_SA_DEV`      | `terraform output -raw deployer_service_account_email` from envs/dev          |
| `GCP_DEPLOYER_SA_PROD`     | Same, from envs/prod                                                          |
| `FIREBASE_SITE_SUFFIX`     | §1.4 (dev suffix)                                                             |
| `FIREBASE_SITE_SUFFIX_PROD`| §1.4 (prod suffix)                                                            |
| `SUPABASE_ACCESS_TOKEN`    | §1.3                                                                          |
| `SUPABASE_PROJECT_REF_DEV` | §1.3 (dev)                                                                    |
| `SUPABASE_DB_PASSWORD_DEV` | §1.3 (dev)                                                                    |
| `SUPABASE_PROJECT_REF_PROD`| §1.3 (prod)                                                                   |
| `SUPABASE_DB_PASSWORD_PROD`| §1.3 (prod)                                                                   |

There's a chicken-and-egg here: the OIDC provider + deployer SA are *outputs* of the first apply, but the apply workflow needs them as *secrets*. Resolve it with a one-time **manual apply from a developer machine** (steps in §4.1). Subsequent applies go through CI.

### 3.2 Environments

- `dev` — no required reviewers. Applies on every push to `main` that touches `infra/`.
- `prod` — at least one required reviewer (you, until the team grows). Applies wait in the queue with a "Review pending" button.

## 4. Applying changes

### 4.1 First-time bootstrap of an env (manual, once per env)

```bash
cd infra/terraform/envs/dev
cp terraform.tfvars.example terraform.tfvars   # fill in real values
terraform init                                  # uses gcs backend; bucket must exist (§2)
terraform apply                                 # creates project, APIs, registry, run, hosting, oidc
# Capture outputs into the GitHub secrets table in §3.1.
```

Repeat for `envs/prod`.

### 4.2 Normal change flow

1. Open a PR touching `infra/terraform/**`.
2. `terraform-plan.yml` runs `plan` for dev and prod, posts the plan to the PR.
3. Merge → `terraform-apply.yml` applies dev automatically.
4. After dev succeeds, prod is queued and waits for an approving reviewer on the `prod` environment.
5. Reviewer approves → prod applies.

### 4.3 Supabase migrations

`supabase-migrate.yml` is triggered by changes under `infra/supabase/migrations/**`. Same dev-then-prod-with-approval pattern.

## 5. What "ready" means after first apply

Each env, after a successful initial apply, has:

- A GCP project with billing + the APIs we need.
- A `appbase-deployer` service account that CI uses (impersonated via OIDC).
- An Artifact Registry Docker repo for API images.
- A Cloud Run service (`appbase-api`) running the GCP hello container — placeholder until APP-4 ships a real image.
- A Firebase project with two Hosting sites (`admin`, `public`) — empty until APP-5/APP-6 deploy.
- A Workload Identity Federation pool/provider so GitHub Actions can deploy without long-lived JSON keys.
- A Supabase project (linked manually) with the multi-tenant schema (`organizations`, `products`, `memberships`, `api_keys`) and RLS enforced.
- Storage buckets for article + changelog images.

## 6. Tearing an env down

Don't, for prod. For dev, `terraform destroy` from `envs/dev` works **except** the state bucket itself (which has `prevent_destroy = true`). To recreate dev from scratch:

```bash
cd infra/terraform/envs/dev
terraform destroy
# Then re-run §4.1.
```

The Supabase project is **not** destroyed by Terraform (Supabase is provisioned manually in §1.3). Delete it from the Supabase dashboard if you really want it gone.

## 7. Open items / known gaps

- DNS / custom domains for Firebase Hosting (deferred — placeholder `*.web.app` URLs work for v1).
- Cloud Armor / WAF in front of Cloud Run (deferred until we have public traffic).
- Audit logging sink to BigQuery (deferred).
- Budget alerts at the billing account level (manual click-through in the GCP console — see §1.1).
- Cloud Run service is currently public (`allUsers` invoker). Auth happens at the application layer via Supabase JWT verification — see APP-4.
