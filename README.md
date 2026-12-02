# My Experiment

This experiment was created with [jbr](https://github.com/rubensworks/jbr.js).

## Requirements

* [Node.js](https://nodejs.org/en/) _(1.12 or higher)_

## Installation

Before this experiment can be used, its dependencies must be downloaded first:

```bash
$ npm install
```

## Usage

This experiment uses jbr experiments not yet present in the main repository. Due to this we need to run the following command:

```bash
mkdir node_modules/@rubeneschauzier &&
cp -r node_modules/@jbr-experiment/solidbench-derived-resources node_modules/@rubeneschauzier/solidbench-derived-resources && 
cp -r node_modules/solidbench node_modules/@rubeneschauzier/solidbench &&
cp -r node_modules/rdf-dataset-fragmenter node_modules/@rubeneschauzier/rdf-dataset-fragmenter
```
Generate combinations:

```bash
$ npm run jbr -- generate-combinations
```
Generate the dataset, queries, and pod HDT files:

```bash
$ npm run jbr -- prepare
$ npm run generate:hdt
```

Run the experiment locally:

```bash
$ npm run jbr -- run
```

The `output/` directory will now contain all experiment results.

## Usage if jbr is installed globally

If [jbr is installed globally](https://github.com/rubensworks/jbr.js/tree/master/packages/jbr#installation),
you can prepare and run this experiment as follows:

```bash
$ jbr prepare
$ jbr run
```

## Changes

**2026-11-30: rerun on the engine of 2026-11-30.**
* Engine image `rubeneschauzier/comunica-query-sparql-link-traversal-solid-derived-resources:dev` of 2026-11-30
  12:08 (digest `85e8d3040ea3`; its 1042 compiled files checked identical to the engine forks at 345306a and
  de70079954): hold-back off by default, and the fix for short-3. The configurations, the server image and the data
  are those of 2026-11-25. *Why:* measure the fixed engine; the run of 2026-11-25 is superseded.
* Run with `prepare-2026-11-30.sh` (backs up the results of 2026-11-25 to `output-bak/` on the VM, removes every
  container and image, prepares without `-f`) and `run-2026-11-30.sh`.

**2026-11-25: rerun on the engine of 2026-11-25, with a warm-up round and a configuration for the new switches.**
* Engine image `rubeneschauzier/comunica-query-sparql-link-traversal-solid-derived-resources:dev` of 2026-11-25
  (digest `bbed826964c6`; the run of 2026-11-18 used `88103334e24c` of 2026-11-16). New in the engine: virtual
  composites, claim-directed routing in the SteMs join, FILTER push-down into composite requests, no one-pattern
  composites, and the N-Triples fix of the SPARQL source. The server image (`community-server:dev`, `bb6e2a162b4d`)
  and the data are unchanged. *Why:* check the new engine for regressions and measure its optimizations.
* `queryRunnerWarmupRounds`: 1 (was 0). *Why:* no recorded execution pays the engine's start-up (JIT, caches), as
  in the FedShop experiment; the warm-up round is not recorded.
* `config` gains `adaptive-derived-resources-extended-bound` (combination 8, appended so the other combinations keep their index): the same engine
  config as `adaptive-derived-resources`, with `DERIVED_EXTEND_BLOCKS=1` and `DERIVED_BOUND_COMPOSITES=1` in its
  Dockerfile. *Why:* SolidBench's derived resources are parameterized templates, on which extended blocks and bound
  composites have nothing to act; this measures what switching them on costs where they cannot help.
* `dockerfileClient` is `input/dockerfiles/Dockerfile-client-%FACTOR-config%`: one Dockerfile per configuration,
  all the same except the new one.
* The outputs of the run of 2026-11-18 are in `~/previous-run-2026-11-18` on the VM. Run with `run-2026-11-25.sh`.
