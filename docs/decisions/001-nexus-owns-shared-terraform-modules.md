# 001 terraform-nexus owns shared Terraform modules, and projects pin them by tag

## Status

Decided (2026-12-04).

## Context

build-helpers' end-to-end test environment (`testenv/` there) holds the only Terraform in the
concatn8 projects that has been applied and checked against real clouds: a public-only VPC,
ECS Fargate, EKS, Azure Container Apps, AKS, and the GitHub OIDC roles CI uses. Kintsugi plans
its own Terraform modules (account IAM, networking, Kubernetes) but hasn't started them.
terraform-nexus held examples that no longer validate.

The owner wanted those pieces available for other projects from terraform-nexus.

## Criteria

- One source of truth: no hand-kept copies that drift apart (AI build rule 7).
- A real user from the start, so the modules stay correct (payoff before complexity).
- Callers choose when to take a change.
- Little extra machinery for one maintainer.

## Options

1. **Nexus owns versioned modules; build-helpers' testenv uses them at a pinned tag.** One copy,
   and every e2e run exercises the modules against real clouds. A change to a module needs a
   nexus release, then a pull request in the caller to move the pin.
2. **Copies in nexus as examples; testenv unchanged.** Quick, with no dependency between the
   repositories, but two copies that drift, and the nexus copies are never applied.
3. **Nexus documents the patterns and links to testenv.** No new code; nexus gains no Terraform.

## Decision

Option 1. Modules live under `modules/<cloud>/<module>/`, each with plan-only tests using mock
providers. terraform-nexus follows the shared project conventions: `feature/*` → `development` →
`master`, change files, a release prepared by `bh changelog release` on the release pull request,
and a `v<VERSION>` tag on every push to `master`. Callers use
`git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/<cloud>/<module>?ref=v<x.y.z>`.

AWS comes first (network, ECS Fargate, EKS, GitHub OIDC role). Azure follows once AWS has been
switched over and checked with a real e2e run.

## Consequences

- build-helpers' e2e runs now depend on GitHub serving terraform-nexus at `terraform init`; a
  failure there stops the run before anything is created.
- Changing a module is two steps: a nexus release, then a pin bump in each caller.
- Parts that only one caller needs (build-helpers' e2e IAM permissions, its OpenBao user, ECR
  naming) stay with that caller.
- Kintsugi's planned modules are expected to start here rather than in Kintsugi's `infra/`.
  **[guess]** Not yet decided for Kintsugi; decide when its Terraform work starts.
- bh 0.1.11 adds plain `VERSION` files to `bh changelog release` for this repository.
