# AppBase

Self-hosted, multi-tenant developer platform — Help Center, Changelog, Feedback & Roadmap modules with embeddable widgets.

## Repo layout

```
.
├── infra/             # Terraform (GCP + Firebase) + Supabase schema + CI/CD
├── api/               # NestJS API on Cloud Run (see APP-4)
├── admin/             # Angular admin dashboard on Firebase Hosting (see APP-5)
├── public/            # Angular public sites on Firebase Hosting (see APP-6)
├── sdk/               # Vanilla TS SDK core + Angular/Ionic wrappers
└── docs/              # Architecture notes
```

## Getting started

See [`infra/README.md`](infra/README.md) for environment provisioning. Each application directory has its own README for local dev.

## Architecture invariants

- Every API route is scoped by `organizationId` + `productId`. No global queries.
- Auth & admin via Supabase. Public modules are per-product and publicly accessible without login.
- Multi-language is manual translation only — no auto-translate.
- Widget SDK core is plain TypeScript with no framework lock-in.
- All infrastructure is Terraform. Nothing clicked-through in a console.

## Roadmap

- APP-1 — Founding engineer + hiring plan
- APP-2 — GitHub Pages landing site
- **APP-3 — Infra foundation (you are here)**
- APP-4 — NestJS API foundation
- APP-5 — Admin dashboard foundation
- APP-6 — Public sites foundation
