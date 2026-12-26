# CI execution time

The sole workflow, `.github/workflows/test.yml`, runs one `make check` per
Emacs version across eight versions. All four actions use release tags.
There is no duplicate build within a job, explicit source build of tools,
Nix or Cargo workload, or forced single-job flag. The workflow has no
explicit Cask dependency cache, PR concurrency group or job timeout.

## One opportunity for superseded PR runs

Group pull request runs by workflow and PR number and cancel in-progress
runs on newer revisions. Keep pushes and manual runs independent. If a
superseded job stops just before checks, the measured offline check portion
costs a median of 1.14249334 runner seconds per job. Eight such cancellations
at that rate save 9.13994672 runner seconds. With no overlap the saving is
zero. This scenario uses the VM baseline for all eight jobs and excludes
queue time, setup, Cask installation and package-lint. Actual hosted
savings depend on cancellation timing and Emacs version.

The Makefile installs dependencies once per fresh job. Cache restore cost
and Cask install time are unmeasured. A cache needs separate keys for Emacs
versions and dependency inputs. A timeout bounds hangs without speeding up
successful runs. Neither is counted as a measured win. No workflow changes.
