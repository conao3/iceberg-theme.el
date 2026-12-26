# Stage 1 audit

The package contains two theme sources and seven ERT tests. The Makefile,
Cask manifest and pre-commit hook define the build and test paths.
The files under `sample-files/` illustrate syntax highlighting and do not
participate in the build or ERT suite.

## F1. The autoload test leaves a deleted package path in Emacs

`iceberg-theme-tests.el:91-96` loads the temporary copy, disables both
themes and deletes the directory. Loading the copy sets the global directory
in `iceberg-theme.el:35-36`. The compatibility function at lines 51-52
continues to register that path and return a file under it.

```sh
/tmp/ice-emacs/emacs -Q --batch -L /tmp/solarized -L . -l iceberg-theme-tests.el --eval "(progn (ert-run-tests-batch 'iceberg-theme-test-package-autoloads) (princ (list iceberg-theme--directory (file-readable-p (iceberg-theme-create-theme-file)))))"
```

The isolated test passes, then the probe prints a temporary package
directory and `nil` for readability. Replacing the selector with `t`
runs all seven tests and prints the checkout directory and `t`. The palette
test reloads the checkout after the autoload test in the default order.
Verify isolation in a fresh process before deciding on a cleanup strategy.

## F2. Two tests duplicate package fixture setup

`iceberg-theme-tests.el:82-84` and `:109-111` copy the same two files from
the checkout. A shared copy helper could keep the fixture lists in sync.
The tests exercise distinct behavior, autoload discovery and compilation
during init. Each needs its own temporary directory and cleanup.

## Checks with no findings

All seven tests assert observable results. The palette contrast check uses
expected values after checking both actual colors for equality, so it can
catch a low-contrast change to the expected pair. The compatibility alias
and alternate theme name have explicit coverage. The comments explain
display-dependent expansion, palette mapping and test isolation. No
redundant wrappers, dead compatibility paths, fixed sleeps or production
defects were identified. Both findings are for independent Stage 2 review.
