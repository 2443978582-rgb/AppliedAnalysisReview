# MathWorldReview

Mechanical review infrastructure for the MathWorld formalization project — **the guard scripts and CI configuration**, separated from the code so that the implementer cannot edit the checks that judge it.

## Relationship to the other repositories

| Repository | Content | Owner |
|------------|---------|-------|
| [MathWorld-Code](https://github.com/2443978582-rgb/MathWorld-Code) | Lean 4 proof code | AI writes, human reviews |
| [MathWorldRoadmap](https://github.com/2443978582-rgb/MathWorldRoadmap) | Markdown roadmap, target signatures, rubrics | human |
| `MathWorldReview` (this one) | guard scripts, CI configuration | infrastructure |

`MathWorld-Code` calls the reusable workflow here; the scripts are never edited from inside a code PR.

## Contents

```
MathWorldReview/
├── scripts/
│   ├── source-guard.sh     # forbidden constructs, axioms, import boundary, file size
│   └── pr-size-guard.sh    # PR size limits and out-of-scope file changes
└── .github/workflows/
    └── review.yml          # reusable workflow (workflow_call)
```

## What the guards check

| Guard | Checks | Fails when |
|-------|--------|-----------|
| `source-guard.sh` | `sorry` / `admit` / `native_decide` / `unsafe` / `extern` / `set_option`; new `axiom` / `constant` / `opaque`; imports of `Lean.*` / `Lake.*`; per-file length | any hit, a `.lean` file exceeds 1000 lines, or a listed target directory does not exist |
| `pr-size-guard.sh` | added lines ≤ 2000, changed files ≤ 50, new files ≤ 1000 lines, and every changed path is inside the AI-writable area | any limit exceeded, or a change outside `AppliedAnalysis/**`, `ProbabilityStatistics/**` and `AppliedAnalysis.lean` |

## Local usage

From the root of the `MathWorld-Code` repository, with this repository checked out next to it:

```bash
bash ../MathWorldReview/scripts/source-guard.sh AppliedAnalysis ProbabilityStatistics
bash ../MathWorldReview/scripts/pr-size-guard.sh   # uses PR_BASE, default origin/main
```

`source-guard.sh` takes one or more target directories (default `AppliedAnalysis`) and checks each of
them independently. A missing directory is a **failure**, not a skip: a typo in the target list must
not silently disable the guard.

## Used from CI

`MathWorld-Code/.github/workflows/ci.yml` contains:

```yaml
  review:
    uses: 2443978582-rgb/MathWorldReview/.github/workflows/review.yml@main
    with:
      target-dir: AppliedAnalysis ProbabilityStatistics
```

The reusable workflow checks out the caller repository first (so `git diff` sees the PR), then this repository into `.mathworld-review/`, and runs the guards from there.
