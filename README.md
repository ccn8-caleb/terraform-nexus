<p align="center">
  <a href="https://developer.hashicorp.com/terraform/intro">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="_assets/Terraform_onDark.png" width="512">
      <img alt="Terraform" title="Terraform" src="_assets/Terraform_onLight.png" width="512">
    </picture>
  </a>
</p>
<p align="center">Terraform Nexus: the concatn8 projects' reference Terraform. Tested modules, and the environments built from them, that you pin by commit.</p>
<p align="center">
  <a href="https://github.com/ccn8-caleb/terraform-nexus/actions/workflows/check.yml"><img alt="Checks" src="https://github.com/ccn8-caleb/terraform-nexus/actions/workflows/check.yml/badge.svg?branch=master"></a>
</p>
<p align="center"><b><a href="modules/aws/README.md">AWS modules</a></b> · <a href="environments/bh-e2e/README.md">Environments</a> · <a href="https://github.com/ccn8-caleb/terraform-nexus/issues">Report a problem</a></p>

| | |
| --- | --- |
| **Status** | Alpha: inputs and outputs may change. No versions or tags; pin a commit |
| **Tests** | Every module and environment has plan-only tests with mock providers, run in CI. Real-cloud runs happen in [build-helpers' end-to-end tests](https://github.com/ccn8-caleb/build-helpers/blob/master/docs/guides/reference-environments.md), which run `environments/bh-e2e` |
| **Use** | `source = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/<module>?ref=<commit>"` |
| **Requires** | Terraform 1.9 or later; AWS provider 6.0 or later |

**Contents:** [Using the modules](#using-the-modules) · [Environments](#environments) · [Developing](#developing) ([Checks](#checks) · [Adding a module](#adding-a-module) · [Branches and changes](#branches-and-changes)) · [Older examples](#older-examples) · [Credits and licence](#credits-and-licence)

---

## Using the modules

| Module | What it creates |
| --- | --- |
| [`aws/network-public`](modules/aws/network-public/README.md) | A VPC with public subnets and no NAT gateway |
| [`aws/ecs-fargate`](modules/aws/ecs-fargate/README.md) | An ECS Fargate cluster whose services a deploy tool updates |
| [`aws/eks`](modules/aws/eks/README.md) | An EKS cluster with access entries and one node group |
| [`aws/github-oidc-role`](modules/aws/github-oidc-role/README.md) | An IAM role GitHub Actions assumes without stored keys |

Pin a commit with `?ref=`, so a change only reaches you when you move the pin:

```hcl
module "network" {
  source = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/network-public?ref=<commit>"
  name   = "demo"
}

module "ecs" {
  source     = "git::https://github.com/ccn8-caleb/terraform-nexus.git//modules/aws/ecs-fargate?ref=<commit>"
  name       = "demo"
  vpc_id     = module.network.vpc_id
  subnet_ids = module.network.subnet_ids
  family     = "demo-app"
  services   = { demo-app = { desired_count = 1 } }
}
```

Tags come from your provider's `default_tags`: see [AWS modules](modules/aws/README.md). Before
moving a pin, read the commits since your old one: they say what changed, including anything
that breaks callers.

## Environments

Complete root configurations built from the modules, applied as they are.

| Environment | What it is |
| --- | --- |
| [`environments/bh-e2e`](environments/bh-e2e/README.md) | The AWS and Azure environments build-helpers' end-to-end tests deploy to (ECS, EKS, Container Apps, AKS), and the one-time GitHub OIDC identities its workflow signs in with |

---

## Developing

Plain Terraform, checked with [bh](https://github.com/ccn8-caleb/build-helpers)'s Terraform
helpers. This repository holds Terraform only: anything that deploys, releases or cleans up lives
in build-helpers. Why: [decision 001](docs/decisions/001-nexus-holds-the-reference-terraform.md).

### Checks

```sh
go install github.com/ccn8-caleb/build-helpers/cmd/bh@latest
make check
```

`make check` runs `terraform fmt`, `init -backend=false` and `validate` in every directory under
`modules/` and `environments/`, and every `tests/` folder's `terraform test`. The tests are
plan-only with mock providers, so they need no cloud account. CI runs the same on every push and
pull request.

### Adding a module

`modules/<cloud>/<module>/` with `versions.tf`, `main.tf`, `variables.tf`, `outputs.tf`, a
`README.md` with an example, and `tests/*.tftest.hcl`. Every variable and output has a
description, input checks that would otherwise fail late in the cloud are `validation` blocks,
and the tests cover their rejections. Renaming a resource needs a `moved` block, or callers'
next apply replaces it.

### Branches and changes

Branches go `feature/*` → `development` → `master`, checked the same way at each step. There
are no versions, changelog or tags: callers pin a commit, and the commit message says what
changed for them.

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
