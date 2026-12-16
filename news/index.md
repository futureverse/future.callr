# Changelog

## Version (development version)

### Significant Changes

- **future** is now imported, not attached, when **future.callr** is
  loaded. Code that relied on
  [`library(future.callr)`](https://future.callr.futureverse.org) also
  attaching **future**, e.g. to call
  [`plan()`](https://future.futureverse.org/reference/plan.html) or
  [`future()`](https://future.futureverse.org/reference/future.html)
  unqualified, now needs
  [`library(future)`](https://future.futureverse.org) or `future::`
  prefixes.

### Bug Fixes

- Interrupting a `callr` future whose worker process had already exited
  signaled its raw PID unconditionally via
  [`tools::pskill()`](https://rdrr.io/r/tools/pskill.html), risking
  signaling an unrelated process if the OS had reused the PID. It now
  checks `process$is_alive()` and terminates via `process$kill()`.

- If [`callr::r_bg()`](https://callr.r-lib.org/reference/r_bg.html)
  threw an error while launching a `callr` future, the failed future
  remained registered in the backend’s worker registry, permanently
  leaking a worker slot.

- Waiting for a `callr` future to finish passed the polling timeout in
  seconds instead of milliseconds to `processx::process$wait()`, causing
  busy-spinning for the first ~460 iterations and uncapped timeout
  overshoots on long waits.

- A `callr` future could deadlock indefinitely if code in the worker
  (e.g. [`system()`](https://rdrr.io/r/base/system.html),
  [`system2()`](https://rdrr.io/r/base/system2.html), or compiled
  C/C++/Fortran code) wrote more than the OS pipe buffer (~64 KiB on
  Linux, 4 KiB on Windows) to OS-level standard output, because
  [`callr::r_bg()`](https://callr.r-lib.org/reference/r_bg.html) was
  launched with an unread `stdout = "|"` pipe.

- [`result()`](https://future.futureverse.org/reference/result.html) on
  a canceled `callr` future whose worker still produced a `FutureResult`
  (e.g. `cancel(f, interrupt = FALSE)` or after already collecting the
  result) returned the `FutureResult` instead of signaling a
  `FutureCanceledError`.

- `callr` futures still relayed `immediateCondition`s live even when
  immediate relaying was disabled via
  `conditions = structure(..., immediateConditionClasses = character(0L))`.

- [`result()`](https://future.futureverse.org/reference/result.html) and
  [`value()`](https://future.futureverse.org/reference/value.html) on a
  `callr` future silently dropped `immediateCondition`s (such as
  **progressr** progression updates) that had not already been relayed
  by a prior
  [`resolved()`](https://future.futureverse.org/reference/resolved.html)
  call, and did not record them in `result(f)$conditions`.

- [`result()`](https://future.futureverse.org/reference/result.html) on
  a canceled and interrupted `callr` future signaled a
  `FutureInterruptError` instead of a `FutureCanceledError`.

- When a `callr` future failed with a `FutureLaunchError` (e.g. failing
  to attach a missing package) or an `UnexpectedFutureResultError`, its
  state was left as `"running"` instead of `"failed"`.

## Version 1.0.2

CRAN release: 2026-11-22

### Bug Fixes

- [`listFutures()`](https://future.futureverse.org/reference/FutureBackend-class.html)
  did not list the active futures of the backend.

- Waiting for an available worker with a timeout greater than 60 seconds
  could take much longer than that.

- When waiting for an available worker, the callr backend used the
  current values of R options `future.wait.timeout`,
  `future.wait.interval`, and `future.wait.alpha`, instead of the ones
  recorded when the backend was set up via
  [`plan()`](https://future.futureverse.org/reference/plan.html). Also,
  the fallback interval was 0.2 seconds instead of 0.01 seconds.

## Version 1.0.1

CRAN release: 2026-10-11

### Documentation

- Clarify in
  [`help("callr")`](https://future.callr.futureverse.org/reference/callr.md)
  that callr futures always discard standard error (stderr).

### Bug Fixes

- Launching too many callr futures without removing them after they’ve
  been resolved could result in errors on “processx socketpair (system
  error 24, Too many open files) unix/processx.c:433
  (processx\_\_make_socketpair)”.

- The [`sys.calls()`](https://rdrr.io/r/base/sys.parent.html) stack it a
  ‘callr’ worker would carry the full future content, which would result
  in a deparsed call stacks to be unnecessarily large.

## Version 1.0.0

CRAN release: 2026-06-22

### Significant Changes

- Changed the package license to permissive Apache License (\>= 2).

### Deprecated and Defunct

- Use `r_process$cleanup()` instead of `r_process$finalize()` to align
  with **callr** updates.

- Remove unused `CallrFutureError()`.

- Adjust internal code on how to best clean up **callr** processes.

## Version 0.10.2

CRAN release: 2025-10-11

### Bug Fixes

- The ‘callr’ backend was holding on to temporary **callr** files longer
  than necessary. Such files were only removed when the future object
  itself was removed. This would result in a large number of temporary
  files accumulating where there were many futures processed. Now the
  ‘callr’ backend finalizes the ‘callr’ process as soon as the future
  results have been collected, which results in removing temporary files
  created by **callr** sooner. Previously, the finalizer was only run
  when the future object was removed and garbage collected.

## Version 0.10.1

CRAN release: 2025-07-10

### Bug Fixes

- [`resolved()`](https://future.futureverse.org/reference/resolved.html)
  for callr futures could throw a `FutureError` in some cases, e.g. a
  `FutureInterruptError` if the future was terminated abruptly.

## Version 0.10.0

CRAN release: 2025-06-05

### New Features

- Now ‘callr’ futures can be canceled using
  [`cancel()`](https://future.futureverse.org/reference/cancel.html),
  which also interrupts them by default, which in turn frees up compute
  resources sooner. Map-reduce API such as **future.apply**,
  **doFuture**, and **furrr** can take advantage of this by canceling
  all non-resolved futures whenever they detect an error in one of the
  futures. Also, canceled futures can be
  [`reset()`](https://future.futureverse.org/reference/reset.html) and
  thereafter relaunched, possibly on another future backend.

- A future that failed due to the ‘callr’ worker process being
  terminated is now considered interrupted, which for instance means
  that it can be
  [`reset()`](https://future.futureverse.org/reference/reset.html).

- Now ‘callr’ futures relay `immediateCondition`:s in near real-time,
  e.g. `progression` conditions signals by the **progressr** package.

## Version 0.8.2

CRAN release: 2023-08-09

### Bug Fixes

- If a ‘callr’ future failed, because the parallel process crashed, the
  corresponding parallel-worker slot was never released.

## Version 0.8.1

CRAN release: 2022-12-14

### Bug Fixes

- [`run()`](https://future.futureverse.org/reference/run.html) for
  `CallrFuture` would update the RNG state, because
  [`callr::r_bg()`](https://callr.r-lib.org/reference/r_bg.html), used
  to launch the future, does so. This would compromise numeric
  reproducibility, where the `callr` future backend would not give the
  same random numbers as other future backends. Now
  [`run()`](https://future.futureverse.org/reference/run.html) launches
  the future in stealth RNG mode, i.e. gives `r_bg()` a semi-random
  initial seed to work with (by removing `.Random.seed`) and then undoes
  the RNG state at the very end.

## Version 0.8.0

CRAN release: 2022-04-01

### New Features

- Now
  [`resolved()`](https://future.futureverse.org/reference/resolved.html)
  supports early signaling.

- Now [`result()`](https://future.futureverse.org/reference/result.html)
  and [`value()`](https://future.futureverse.org/reference/value.html)
  gives a slightly more informative error message in case the **callr**
  process failed with a non-zero exit code.

## Version 0.7.0

CRAN release: 2021-11-21

### New Features

- Add option to configure **callr** futures to be “supervised” by the
  **callr** package when setting up the plan,
  i.e. `plan(callr, supervise = TRUE)`.

- Now callr-specific orchestration errors are of class
  `CallrFutureError`, which provides information also on the future that
  failed.

## Version 0.6.1

CRAN release: 2021-05-04

### Bug Fixes

- A **callr** future that produces a large amount of standard error
  (stderr) could stall forever when collecting its results. The exact
  reason is unknown but the symptom is currently that the underlying
  **processx** process never terminates, resulting in a never-ending
  wait for the results. Since futures don’t capture stderr in other
  backends, the workaround for now is to discard all stderr output. Note
  that messages, warnings, etc. are still captured and relayed.

## Version 0.6.0

CRAN release: 2021-01-04

### Significant Changes

- Removed S3 generic function `await()`, which was used for internal
  purposes.

### New Features

- Add
  [`nbrOfFreeWorkers()`](https://future.futureverse.org/reference/nbrOfWorkers.html).

### Deprecated and Defunct

- Removed S3 generic function `await()`, which was used for internal
  purposes.

## Version 0.5.0

CRAN release: 2019-09-28

### Significant Changes

- [`resolved()`](https://future.futureverse.org/reference/resolved.html)
  for `CallrFuture` will launch lazy futures \[**future** (\>=
  1.15.0)\].

### New Features

- Debug messages are now prepended with a timestamp.

## Version 0.4.0

CRAN release: 2019-01-07

### New Features

- Now the future label is exposed in the process information
  (e.g. `top`) via a dummy `--future-label="<label>"` argument in the
  **callr** system call.

### Bug Fixes

- `plan(callr, workers)` where `workers` being a function would result
  in an error when a future was created.

## Version 0.3.1

CRAN release: 2018-07-18

### New Features

- The ‘callr’ backend supports the handling of the standard output as
  implemented in **future** (\>= 1.9.0).

### Bug Fixes

- Callr futures did not protect against recursive parallelism, e.g. with
  `plan(list(callr, callr))` the second layer of futures would use the
  same number of workers as the first layer.

## Version 0.3.0

CRAN release: 2018-05-03

### New Features

- Argument `workers` of future strategies may now also be a function,
  which is called without argument when the future strategy is set up
  and used as is. For instance, `plan(callr, workers = halfCores)` where
  `halfCores <- function() { max(1, round(availableCores() / 2)) }` will
  use half of the number of available cores. This is useful when using
  nested future strategies with remote machines.

- Gathering of results from background processes is made a little bit
  more robust against slow file systems by retrying a few times before
  accepting an error as an error.

### Code Refactoring

- Prepared code to gather a richer set of results from futures.

### Bug Fixes

- Callr futures did not acknowledge timeout option
  `future.wait.timeout`.

## Version 0.2.0

CRAN release: 2018-02-13

### New Features

- Producing errors of class `FutureError` where applicable.

### Documentation

- Minor updates to the vignette related to the **callr** package.

## Version 0.1.1

### Bug Fixes

- Number of workers in `plan(callr, workers = n)` was not respected.

## Version 0.1.0

### New Features

- Added ‘callr’ futures. Use `plan(callr)` or
  `plan(callr, workers = 4L)`.
