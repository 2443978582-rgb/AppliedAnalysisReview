# AppliedAnalysisReview

Mechanical review infrastructure for the AppliedAnalysis formalization project — **the guard scripts and CI configuration**, separated from the code so that the implementer cannot edit the checks that judge it.

## Relationship to the other repositories

| Repository | Content | Owner |
|------------|---------|-------|
| [AppliedAnalysis-Code](https://github.com/2443978582-rgb/AppliedAnalysis-Code) | Lean 4 proof code | AI writes, human reviews |
| [AppliedAnalysisRoadmap](https://github.com/2443978582-rgb/AppliedAnalysisRoadmap) | Markdown roadmap, target signatures, rubrics | human |
| `AppliedAnalysisReview` (this one) | guard scripts, CI configuration | infrastructure |

`AppliedAnalysis-Code` calls the reusable workflow here; the scripts are never edited from inside a code PR.

## Contents

```
AppliedAnalysisReview/
├── scripts/
│   ├── source-guard.sh     # forbidden constructs, axioms, import boundary, file size
│   └── pr-size-guard.sh    # PR size limits and out-of-scope file changes
└── .github/workflows/
    └── review.yml          # reusable workflow (workflow_call)
```

## What the guards check

| Guard | Checks | Fails when |
|-------|--------|-----------|
| `source-guard.sh` | `sorry` / `admit` / `native_decide` / `unsafe` / `extern` / `set_option`; new `axiom` / `constant` / `opaque`; imports of `Lean.*` / `Lake.*`; per-file length | any hit, or a `.lean` file exceeds 1000 lines |
| `pr-size-guard.sh` | added lines ≤ 2000, changed files ≤ 50, new files ≤ 1000 lines, and every changed path is inside the AI-writable area | any limit exceeded, or a change outside `AppliedAnalysis/**` and `AppliedAnalysis.lean` |

## Local usage

From the root of the `AppliedAnalysis-Code` repository, with this repository checked out next to it:

```bash
bash ../AppliedAnalysisReview/scripts/source-guard.sh AppliedAnalysis
bash ../AppliedAnalysisReview/scripts/pr-size-guard.sh   # uses PR_BASE, default origin/main
```

## Used from CI

`AppliedAnalysis-Code/.github/workflows/ci.yml` contains:

```yaml
  review:
    uses: 2443978582-rgb/AppliedAnalysisReview/.github/workflows/review.yml@main
    with:
      target-dir: AppliedAnalysis
```

The reusable workflow checks out the caller repository first (so `git diff` sees the PR), then this repository into `.applied-analysis-review/`, and runs the guards from there.
