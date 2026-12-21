PYTHON ?= python3
JOURNAL ?= journal.dat
RULES ?= config/rules.toml

.PHONY: import review check test

import:
	@test -n "$(FILE)" || (echo "Usage: make import FILE=statements/statement.ofx" >&2; exit 2)
	$(PYTHON) -m accounting.importer --journal "$(JOURNAL)" --rules "$(RULES)" $(DRY_RUN) import "$(FILE)"

review:
	$(PYTHON) -m accounting.importer --journal "$(JOURNAL)" --rules "$(RULES)" review

check:
	$(PYTHON) -m accounting.importer --journal "$(JOURNAL)" --rules "$(RULES)" check
	ledger -f "$(JOURNAL)" source

test:
	$(PYTHON) -m unittest discover -s tests -v

