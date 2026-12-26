# Stage 2 independent review

Reviewed `7e22da894b8c3c1f27a887a55d503e3da1a0a307`. One finding survived, one was disproved and none required a veto. Cloud provisioning failed, so this review traces the pinned sources against Emacs 30.1. The runtime observations below come from Stage 1.

## F1 survived - autoload fixture leaks its directory

The strongest counterexample is the passing full suite. The legacy test explicitly reloads the checkout (iceberg-theme-tests.el:122-123), and the palette test at line 163 loads it again after the autoload test in the default order. Neither checks the state immediately after fixture cleanup.

1. The autoload test (lines 77-96) binds `custom-theme-load-path` to nil. The generated autoloads register the copy. The feature assertion precedes the actual theme loads.
2. Emacs 30.1 `load-theme` in lisp/custom.el loads the selected file. Loading `iceberg` evaluates the directory initializer in iceberg-theme.el:35-36. Even a preloaded checkout offers no protection because `defconst` always sets the value (src/eval.c, Fdefconst). The alternate theme requires the feature already provided by the copy.
3. `disable-theme` removes theme effects. The path binding unwinds and the directory is deleted, but nothing restores `iceberg-theme--directory`. The next call to `iceberg-theme-create-theme-file` adds the stale directory back and constructs a filename under it (iceberg-theme.el:51-52). The obsolete alias reaches the same function.

Stage 1 observed an unreadable file after the isolated test and a readable one after the suite. For a regression check, preload the checkout, record the compatibility path, run only the autoload test and check equality and readability immediately afterward without reloading. Also check a fresh process. Keep any fix confined to fixture isolation. Preserve both theme names, both provided features, autoload registration, the customization group and both compatibility entry points documented or exercised by consumers.

## F2 disproved - no actionable duplication

The loops at iceberg-theme-tests.el:82-84 and 109-111 are identical. One directory supports discovery and loading via generated autoloads. The other supports byte compilation from a separate init file with a local load path and feature list. Each needs both sources, including the sibling required by solarized-iceberg-dark-theme.el. A helper would still perform four copies. Sharing a populated directory could instead expose generated files across tests. There is no observed mismatch or measured gain to justify extraction.

## Timing and veto checks

The Makefile runs the suite in one Emacs process. The ten successful offline runs in baseline.json do not check post-suite isolation. No timeout or cancellation victim sleeps occur in the reviewed tests or build steps. The two load timings in 10wh.md compare supported names using the same face registration code. No paired change demonstrates a 1.5x gain. The eight jobs in .github/workflows/test.yml cover different Emacs versions. The cancellation estimate in ci-wins.md depends on overlapping runs and can be zero. No workflow action is warranted.
