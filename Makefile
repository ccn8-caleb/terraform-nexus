# Checks for the modules under modules/. CI runs `make check`.
# Needs terraform and bh (go install github.com/ccn8-caleb/build-helpers/cmd/bh@latest).
# Only modules/ is checked: the older terraform-aws, terraform-az and
# terraform-gcp folders are kept as they were and don't validate.

BH ?= bh
TERRAFORM ?= terraform
MODULES := $(sort $(dir $(wildcard modules/*/*/versions.tf)))

.PHONY: check fmt validate test changes

check: changes fmt validate test

# Change files in changes/ parse.
changes:
	$(BH) changelog check

fmt:
	$(BH) terraform fmt-check modules

# init -backend=false and validate in every module.
validate:
	$(BH) terraform validate-all modules

# Each module's own tests (tests/*.tftest.hcl), plan-only with mock providers:
# no cloud access needed.
test: validate
	@set -e; for m in $(MODULES); do echo "== $$m"; $(TERRAFORM) -chdir=$$m test -no-color; done
