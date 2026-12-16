## Makefile

all:

REPO_USER    := conao3
PACKAGE_NAME := iceberg-theme
REPO_NAME    := iceberg-theme.el

EMACS        ?= emacs
SOLARIZED_DIR ?=
ELS          := iceberg-theme.el solarized-iceberg-dark-theme.el

GIT_HOOKS    := pre-commit

# An existing Solarized checkout or installed package is enough for offline
# byte compilation, Checkdoc, and ERT.  Cask also supplies package-lint.
ifeq ($(strip $(SOLARIZED_DIR)),)
DEPENDENCIES := .cask
EMACS_RUN := cask exec $(EMACS)
else
EMACS_RUN := $(EMACS)
DEPENDENCY_FLAGS := -L "$(SOLARIZED_DIR)"
endif

##################################################

.PHONY: all git-hook help build lint test check clean

all: git-hook help

git-hook: $(GIT_HOOKS:%=.git/hooks/%)

.git/hooks/%: git-hooks/%
	cp -a $< $@

help:
	$(info )
	$(info Commands)
	$(info ========)
	$(info   - make          # Install git-hook to your local .git folder)
	$(info   - make build    # Compile Elisp files)
	$(info   - make lint     # Check package metadata and documentation)
	$(info   - make test     # Compile Elisp files and test $(PACKAGE_NAME))
	$(info   - make check    # Run lint and tests)
	$(info )
	$(info Cleaning)
	$(info ========)
	$(info   - make clean    # Clean compiled files)
	$(info )
	$(info Use Cask, or pass SOLARIZED_DIR for offline checks.)
	$(info See https://github.com/$(REPO_USER)/$(REPO_NAME)#contribution)
	$(info )

##############################

%.elc: %.el $(DEPENDENCIES)
	$(EMACS_RUN) -Q --batch $(DEPENDENCY_FLAGS) -L . --eval '(setq byte-compile-error-on-warn t)' -f batch-byte-compile $<

.cask: Cask
	cask install
	touch $@

##############################

build: $(ELS:%.el=%.elc)

solarized-iceberg-dark-theme.elc: iceberg-theme.elc

CHECKDOC := (progn \
  (dolist (file command-line-args-left) \
    (with-current-buffer (find-file-noselect file) \
      (let ((checkdoc-pending-errors nil)) \
        (checkdoc-current-buffer t) \
        (when checkdoc-pending-errors \
          (with-current-buffer checkdoc-diagnostic-buffer (princ (buffer-string))) \
          (kill-emacs 1))))) \
  (setq command-line-args-left nil))

# The theme name follows Emacs' THEME-theme.el convention.
PACKAGE_LINT := (setq \
  package-user-dir (expand-file-name (format ".cask/%d.%d/elpa" emacs-major-version emacs-minor-version)) \
  package-lint-batch-fail-on-warnings t \
  package-lint--sane-prefixes \
  (rx (or (regexp package-lint--sane-prefixes) (seq string-start "iceberg" string-end))))

lint: $(DEPENDENCIES)
	$(EMACS_RUN) -Q --batch -l checkdoc --eval '$(CHECKDOC)' $(ELS) $(PACKAGE_NAME)-tests.el
ifeq ($(strip $(SOLARIZED_DIR)),)
	$(EMACS_RUN) -Q --batch -l package-lint --eval '$(PACKAGE_LINT)' \
	  -f package-lint-batch-and-exit $(PACKAGE_NAME).el
endif

test: build
	$(EMACS_RUN) -Q --batch $(DEPENDENCY_FLAGS) -L . \
	  -l $(PACKAGE_NAME)-tests.el -f ert-run-tests-batch-and-exit

check: lint test

clean:
	rm -rf $(ELS:%.el=%.elc) .cask
