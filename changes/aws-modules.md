### Added

- **AWS modules under `modules/`, versioned and tested.** `aws/network-public` (a VPC with
  public subnets and no NAT gateway), `aws/ecs-fargate` (a cluster whose services a deploy tool
  such as `bh release` updates), `aws/eks` (a cluster with one node group and access entries)
  and `aws/github-oidc-role` (a role GitHub Actions assumes without stored keys). They come
  from build-helpers' end-to-end test environment, which uses them from this release on.
