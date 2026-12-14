# Resume build and release targets.
#
# Requirements: latexmk, pdflatex (TeX Live or MiKTeX), poppler-utils (pdfinfo), git.
# Releases: `make deploy VERSION=vYYYY.MM.PATCH` tags the current commit and pushes the tag;
# the GitHub Actions workflow in .github/workflows/render.yml then publishes the PDFs.

VARIANTS     := ai php ts
VARIANT      ?= ai
BUILD_DIR    := build
OUTPUT_FLAGS  = -outdir=$(BUILD_DIR) -auxdir=$(BUILD_DIR)/aux
PDFS         := $(VARIANTS:%=$(BUILD_DIR)/resume-%.pdf)
EXPECTED_PAGES := 2
VERSION      ?=
VERSION_PATTERN := ^v[0-9]{4}\.[0-9]{2}\.[0-9]+$$

.PHONY: pdf dev verify check-version check-clean deploy clean

pdf:
	latexmk -g -pdf -interaction=nonstopmode -halt-on-error $(OUTPUT_FLAGS) $(VARIANTS:%=resume-%.tex)

dev:
	latexmk -pdf -pvc -view=none -interaction=nonstopmode $(OUTPUT_FLAGS) resume-$(VARIANT).tex

verify: pdf
	@for pdf in $(PDFS); do \
		pages=$$(pdfinfo $$pdf | awk '/^Pages:/ {print $$2}'); \
		if [ "$$pages" != "$(EXPECTED_PAGES)" ]; then \
			echo "$$pdf must be exactly $(EXPECTED_PAGES) pages, found $$pages" >&2; \
			exit 1; \
		fi; \
		echo "OK: $$pdf has $(EXPECTED_PAGES) pages"; \
	done

check-version:
	@if [ -z "$(VERSION)" ]; then \
		echo "VERSION is required, e.g. make deploy VERSION=v2026.11.1" >&2; \
		exit 1; \
	fi
	@if ! echo "$(VERSION)" | grep -Eq '$(VERSION_PATTERN)'; then \
		echo "VERSION must look like vYYYY.MM.PATCH, got '$(VERSION)'" >&2; \
		exit 1; \
	fi
	@if git rev-parse -q --verify "refs/tags/$(VERSION)" >/dev/null; then \
		echo "tag $(VERSION) already exists" >&2; \
		exit 1; \
	fi

check-clean:
	@if [ -n "$$(git status --porcelain)" ]; then \
		echo "uncommitted or untracked files; commit or stash before deploying" >&2; \
		exit 1; \
	fi

deploy: check-version check-clean verify
	git tag -a $(VERSION) -m "Resume $(VERSION)"
	git push origin $(VERSION)

clean:
	rm -rf $(BUILD_DIR)
