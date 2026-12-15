## Private functions imported from 'future' at package load time (.onLoad)
## so that upgrades to 'future' take effect without reinstalling 'future.callr'
## and stateful closures/environments are shared with 'future'.
assertOwner <- NULL
discardResultOfCanceledFuture <- NULL
readImmediateConditions <- NULL
signalEarly <- NULL
evalFuture <- NULL
getFutureData <- NULL
getFutureBackendConfigs <- NULL
waitForWorker <- NULL
sQuoteLabel <- NULL
immediateConditionsPath <- NULL
fileImmediateConditionHandler <- NULL
assert_no_references <- NULL
summarize_size_of_globals <- NULL
stop_if_not <- NULL
hpaste <- NULL
commaq <- NULL

## Debug functions imported from 'future'. Their output is controlled by
## argument 'debug', which defaults to R option 'future.debug'. Here, all
## calls are already conditioned on 'debug' by the caller, so we default
## to 'debug = TRUE'
import_future_debug <- function(name) {
  fcn <- import_future(name)
  formals(fcn)[["debug"]] <- TRUE
  fcn
}
mdebug <- NULL
mdebugf <- NULL
mdebug_push <- NULL
mdebugf_push <- NULL
mdebug_pop <- NULL
mdebugf_pop <- NULL
mprint <- NULL
mstr <- NULL

.debug <- NULL
FutureRegistry <- NULL
with_stealth_rng <- NULL
get_namespace_version <- NULL

import_future_functions <- function() {
  assertOwner <<- import_future("assertOwner")
  discardResultOfCanceledFuture <<- import_future("discardResultOfCanceledFuture")
  readImmediateConditions <<- import_future("readImmediateConditions")
  signalEarly <<- import_future("signalEarly")
  evalFuture <<- import_future("evalFuture")
  getFutureData <<- import_future("getFutureData")
  getFutureBackendConfigs <<- import_future("getFutureBackendConfigs")
  waitForWorker <<- import_future("waitForWorker")
  sQuoteLabel <<- import_future("sQuoteLabel")
  immediateConditionsPath <<- import_future("immediateConditionsPath")
  fileImmediateConditionHandler <<- import_future("fileImmediateConditionHandler")
  assert_no_references <<- import_future("assert_no_references")
  summarize_size_of_globals <<- import_future("summarize_size_of_globals")
  stop_if_not <<- import_future("stop_if_not")
  hpaste <<- import_future("hpaste")
  commaq <<- import_future("commaq")

  get_namespace_version <<- import_future("get_namespace_version", default = function(pkg) {
    if (!isNamespaceLoaded(pkg)) {
      stop(sprintf("Namespace is not loaded: %s", sQuote(pkg)), call. = FALSE)
    }
    v <- getNamespaceVersion(pkg)[[1L]]
    structure(list(as.integer(strsplit(v, "[.-]")[[1L]])),
              class = c("package_version", "numeric_version"))
  })

  mdebug <<- import_future_debug("mdebug")
  mdebugf <<- import_future_debug("mdebugf")
  mdebug_push <<- import_future_debug("mdebug_push")
  mdebugf_push <<- import_future_debug("mdebugf_push")
  mdebug_pop <<- import_future_debug("mdebug_pop")
  mdebugf_pop <<- import_future_debug("mdebugf_pop")
  mprint <<- import_future_debug("mprint")
  mstr <<- import_future_debug("mstr")

  .debug <<- import_future(".debug", mode = "environment")
  FutureRegistry <<- import_future("FutureRegistry")

  ## WORKAROUND: callr::r_bg() -> ... -> processx:::get_id() updates
  ## the RNG state. This was fixed in processx 3.8.6 (2025-02-21).
  with_stealth_rng <<- if (get_namespace_version("processx") >= "3.8.6") {
    identity
  } else {
    import_future("with_stealth_rng")
  }

  ## The generic is a private function in 'future', so the S3method()
  ## entry in NAMESPACE is not enough to register the method
  registerS3method("getFutureBackendConfigs", "CallrFuture", getFutureBackendConfigs.CallrFuture)
}
