<p align="center">
  <a href="https://developer.hashicorp.com/terraform/intro">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="_assets/Terraform_onDark.png" width="512">
      <img alt="Terraform" title="Terraform" src="_assets/Terraform_onLight.png" width="512">
    </picture>
  </a>
</p>
<p align="center">Terraform Nexus: reusable, tested Terraform modules for AWS (Azure next), released with version tags you pin.</p>
<p align="center">
  <a href="CHANGELOG.md"><img alt="Version" src="https://img.shields.io/github/v/tag/ccn8-caleb/terraform-nexus?label=version&sort=semver"></a>
  <a href="https://github.com/ccn8-caleb/terraform-nexus/actions/workflows/check.yml"><img alt="Checks" src="https://github.com/ccn8-caleb/terraform-nexus/actions/workflows/check.yml/badge.svg?branch=master"></a>
</p>
<p align="center"><b><a href="modules/aws/README.md">AWS modules</a></b> · <a href="CHANGELOG.md">Changelog</a> · <a href="https://github.com/ccn8-caleb/terraform-nexus/issues">Report a problem</a></p>

| | |
| --- | --- |
| **Version** | The newest tag (badge above). 0.x is alpha: inputs and outputs may change between releases |
| **Tests** | Every module has plan-only tests with mock providers, run in CI. Real-cloud runs happen in [build-helpers' end-to-end tests](https://github.com/ccn8-caleb/build-helpers/blob/master/docs/guides/reference-environments.md), which use these modules |
| **Use** | `source = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/<module>?ref=v<version>"` |
| **Requires** | Terraform 1.9 or later; AWS provider 6.0 or later |

**Contents:** [Using the modules](#using-the-modules) · [Developing](#developing) ([Checks](#checks) · [Adding a module](#adding-a-module) · [Versions and releases](#versions-and-releases)) · [Older examples](#older-examples) · [Credits and licence](#credits-and-licence)

---

## Using the modules

| Module | What it creates |
| --- | --- |
| [`aws/network-public`](modules/aws/network-public/README.md) | A VPC with public subnets and no NAT gateway |
| [`aws/ecs-fargate`](modules/aws/ecs-fargate/README.md) | An ECS Fargate cluster whose services a deploy tool updates |
| [`aws/eks`](modules/aws/eks/README.md) | An EKS cluster with access entries and one node group |
| [`aws/github-oidc-role`](modules/aws/github-oidc-role/README.md) | An IAM role GitHub Actions assumes without stored keys |

Pin a tag with `?ref=`, so a new release only reaches you when you move the pin:

```hcl
module "network" {
  source = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/network-public?ref=v0.1.0"
  name   = "demo"
}

module "ecs" {
  source     = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/ecs-fargate?ref=v0.1.0"
  name       = "demo"
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids
  family     = "demo-app"
  services   = { demo-app = { desired_count = 1 } }
}
```

Tags come from your provider's `default_tags`: see [AWS modules](modules/aws/README.md).
The [changelog](CHANGELOG.md) says what changed in each release, including anything that breaks
existing callers.

---

## Developing

Plain Terraform, checked with [bh](https://github.com/ccn8-caleb/build-helpers)'s Terraform
helpers. Why the modules live here and how projects use them:
[decision 001](docs/decisions/001-nexus-owns-shared-terraform-modules.md).

### Checks

```sh
go install github.com/ccn8-caleb/build-helpers/cmd/bh@latest
make check
```

`make check` parses the change files, then runs `terraform fmt`, `init -backend=false` and
`validate` in every module, and every module's `terraform test`. The tests are plan-only with mock
providers, so they need no cloud account. CI runs the same on every push and pull request.

### Adding a module

`modules/<cloud>/<module>/` with `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, a
`README.md` with an example, and `tests/*.tftest.hcl`. Every variable and output has a
description, input checks that would otherwise fail late in the cloud are `validation` blocks,
and the tests cover their rejections. Renaming a resource needs a `moved` block, or callers'
next apply replaces it.

### Versions and releases

The version is in [`VERSION`](VERSION). Branches go `feature/*` → `development` (checked) →
`master` (released). Every pull request into `development` adds a change file under
[`changes/`](changes/README.md). Opening the pull request from `development` into `master`
prepares the release: the version bump and the [changelog](CHANGELOG.md) entry are written from
the change files. Merging it tags `v<VERSION>`. Nobody edits the version or tags by hand.

---

## Older examples

`terraform-aws/`, `terraform-az/` and `terraform-gcp/` are the repository's earlier examples, kept
as they were. They aren't checked, and most of them don't validate. Use `modules/` instead.

### Organization

An important consideration is ensuring that Terraform template files are organized in proper directories, and also within the files they use a repeatable set of variables and follow best practices.

The `environment` and `infrastructure-live` directories are heavily influenced by the work of Anton Putra, whose work can be found on his [YouTube channel](https://www.youtube.com/@AntonPutra) and also in his [dedicated GitHub repo](https://github.com/antonputra/tutorials).

#### Environments

Questions that arise when working out Terraform patterns are often related to the best way to manage environments. 

When you are working with multiple environments, if they need to look the same `terraform workspaces` can provide separate states for each environment using the same underlying IaC. 

However, if you have environments that have some fundamental differences, using `terraform workspaces` may not reduce difficulty keeping up with the environments. You can use separate directories to house your individual environments.

#### CI/CD

We can use GitHub Actions to automatically handle terraform functions, as long as we specify a remote location for containing our state. In the examples for AWS, I use S3 to keep the terraform state files. A DynamoDB table can be used to lock the state files to a specific version when the terraform runs are performed.

The benefit to using this remote state is that it can be referenced outside of the automated pipeline if needed, without sacrificing the integrity of the state. The main challenge here is that if you use the GitHub Actions history for audit purposes, allowing runs outside of the mandated pipeline would be inadvisable.

---

## Credits and licence

Part of the [concatn8](https://concatn8.com) projects. The `environment` and
`infrastructure-live` layout of the older examples follows Anton Putra's work (credited above).
The Terraform logo belongs to HashiCorp.

There is no licence file yet, so others may read the modules but not reuse them. Choosing one is the owner's call.
