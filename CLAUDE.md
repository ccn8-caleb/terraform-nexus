# terraform-nexus

Reusable Terraform modules under `modules/<cloud>/<module>/`, released with version tags that
callers pin (`?ref=v0.1.0`). build-helpers' end-to-end test environment is the first caller.
Why: [decision 001](docs/decisions/001-nexus-owns-shared-terraform-modules.md).

Follow the AI build rules in the private repository `ccn8-caleb/org-philosophy`
(`ai-build-rules.md`); its `docs/project-conventions.md` holds the branch, version and changelog
conventions this repository shares with the other concatn8 projects. If this session can't read
that repository, say so before starting.

## Commands

- `make check`: change files, `terraform fmt`, validate and every module's tests (mock providers,
  no cloud access). Needs terraform and `bh` on `PATH`. CI runs it.
- Only `modules/` is checked. `terraform-aws/`, `terraform-az/` and `terraform-gcp/` are the
  older examples, kept as they were; they don't validate.

## Modules

- Each module has `versions.tf` (Terraform >= 1.9, minimum provider versions only), `main.tf`,
  `variables.tf`, `outputs.tf`, a `README.md` with an example, and `tests/*.tftest.hcl`.
- Every variable and output has a description: they're the module's reference, so READMEs link to
  them instead of repeating them.
- Validate inputs that would otherwise fail late in the cloud (`validation` blocks), and test the
  rejections with `expect_failures`.
- Tags come from the caller's provider `default_tags` (`env`, `owner`, `managed-by` for
  Kintsugi's policy), not from module inputs, on AWS.
- Renaming a resource address breaks callers' state: add a `moved` block, and call it out in the
  change file.
- Real-cloud checks happen in callers (build-helpers' `make e2e-aws`), only when the owner asks:
  they create billed resources.

## Releases

Don't edit `VERSION` or write `CHANGELOG.md` entries by hand. Every pull request into
`development` adds a change file under `changes/` (format: `changes/README.md`). Opening the
`development` → `master` pull request runs `.github/workflows/release.yml`, which prepares the
release with `bh changelog release`; every push to `master` is tagged `v<VERSION>` by
`tools/release-tag.sh`. Don't tag by hand. Only the owner merges to `master`.
