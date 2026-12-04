# Change files

Every pull request into `development` adds a file here describing its change for someone using
the modules. Name it after the change (`eks-private-endpoint.md`), and use the sections of a
changelog entry:

```markdown
### Added

- **`aws/eks`: private API endpoint.** `endpoint_public_access = false` keeps the API server
  inside the VPC.
```

The sections are `### Added`, `### Changed`, `### Deprecated`, `### Removed`, `### Fixed` and
`### Security`, each with list items; nothing goes before the first heading. Start each item
with the module it's about. A change to a module's inputs or outputs that breaks existing
callers says so.

Don't change `VERSION` or add a `CHANGELOG.md` entry yourself. When the release pull request
from `development` into `master` opens, the Prepare release workflow runs
`bh changelog release`: it bumps the version, writes these files into the new entry and deletes
them. A pull request users won't notice (a typo, CI) can skip the file with the `no changelog`
label; if a release has nothing else, the `maintenance` label on the release pull request
releases it anyway.
