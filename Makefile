ODIN ?= /opt/homebrew/bin/odin
PYTHON ?= python3

PACKAGES = src/sim/geometry src/sim/numeric src/sim/penalty src/sim/random \
           src/sim/records src/legacy/date src/legacy/match src/legacy/tactics

.PHONY: audit audit-all audit-known-red check annotations install-hooks

audit:
	$(PYTHON) tools/audit/run_checks.py --profile core --hash

audit-all:
	$(PYTHON) tools/audit/run_checks.py --profile all --hash

audit-known-red:
	$(PYTHON) tools/audit/run_checks.py --profile known-red --hash

check:
	@for p in $(PACKAGES); do echo "odin check $$p"; $(ODIN) check $$p -no-entry-point; done

annotations:
	$(PYTHON) tools/ghidra/apply_annotations.py --dry-run

install-hooks:
	git config core.hooksPath tools/audit/hooks
	@echo "hooks installed: tools/audit/hooks/pre-commit"
