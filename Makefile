## Makefile

all:

REPO_USER    := conao3
PACKAGE_NAME := iceberg-theme
REPO_NAME    := iceberg-theme.el

EMACS        ?= emacs
ELS          := iceberg-theme.el solarized-iceberg-dark-theme.el

GIT_HOOKS    := pre-commit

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
	$(info This Makefile required `cask`)
	$(info See https://github.com/$(REPO_USER)/$(REPO_NAME)#contribution)
	$(info )

##############################

%.elc: %.el .cask
	cask exec $(EMACS) -Q --batch -L . --eval '(setq byte-compile-error-on-warn t)' -f batch-byte-compile $<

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

lint: .cask
	cask exec $(EMACS) -Q --batch -l checkdoc --eval '$(CHECKDOC)' $(ELS)
	cask exec $(EMACS) -Q --batch -l package-lint --eval '$(PACKAGE_LINT)' \
	  -f package-lint-batch-and-exit $(PACKAGE_NAME).el

test: build
	cask exec $(EMACS) -Q --batch -L . -l $(PACKAGE_NAME)-tests.el -f cort-test-run

check: lint test

clean:
	rm -rf $(ELS:%.el=%.elc) .cask
