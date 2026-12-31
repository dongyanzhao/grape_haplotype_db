# Paralogy annotation of grape_allele_db_v007

Made 2026-12-31 by `code/paralog_db_annotation.py` (dartag_crossspecies_synthesis), from ParalogApp DB placement run
`grape_allele_db_v007_20261223-111832` and the multi-copy flag (`code/paralog_multicopy_flag.py`). Reference genome: data/reference/grape/PN40024_assembly_v2_upper_rename.fa.

## Files
- `grape_allele_db_v007_marker_annotation.csv`: one row per marker.
- `grape_allele_db_v007_allele_annotation.csv`: one row per allele of `grape_allele_db_v007.fa`.

## Use
Keep the markers with `recommended_use == "keep"`; on those, keep the alleles with `recommended_use == "keep"`
(add `"sensitivity"` for the run with tied alleles). The database itself is unchanged; allele IDs are permanent.

```python
import pandas as pd
m = pd.read_csv("grape_allele_db_v007_marker_annotation.csv")
a = pd.read_csv("grape_allele_db_v007_allele_annotation.csv")
keep_markers = set(m.loc[m.recommended_use == "keep", "CloneID"])
keep_alleles = set(a.loc[a.recommended_use == "keep", "AlleleID"])
```

## Marker columns
- `recommended_use`: `keep`, or `exclude` (multi-copy, or mixed locus with an exact arm match at the other copy). Presence/absence use of an
  excluded marker only for alleles validated as diagnostic.
- `exclude_reason`: `multicopy`, `mixed_locus` (`;`-separated).
- `multicopy`, `flag_method`: multi-copy flag and how it was caught: `both`, `sites_only`, `samples_only`, `none`.
- `n_offtarget_sites`: distinct off-target sites of the marker's non-Ref/Alt alleles (>= 5 flags the marker).
- `share_samples_excess`, `samples_typed`, `sample_check_tested`: sample part of the flag (diversity samples with >= 3
  alleles and >= 3x their own median; flagged at >= 25% of >= 50 typed samples). Empty when untested.
- `flag_sources`: sample sets that flagged the marker. The flag only grows: a later MADC with >= 50 typed diversity
  samples can add markers, never remove any.
- `mixed_locus`: the marker's own Ref or Alt is paralog or tied where the arms bind (<= 2 edits per arm).
- `mixed_locus_exact`: as `mixed_locus`, with 0 arm edits at the other copy; only these are excluded.
- `design_duplicated`: the design sequence occurs more than once in the genome (annotation only; not excluded by itself).
- `haplotig_one_locus` (hop): the marker's single off-target site is the other haplotype of the target in the reference
  (segregation in Cascade progeny); such a marker is not excluded as a mixed locus.
- `target_from_best_hit`: marker not on the reference; target = the design's best hit.
- `target_chrom`, `target_start`, `target_end`: target locus. `alleles`, `share_allelic`: non-Ref/Alt alleles and the
  share placed at the marker. `design_copies` (when present): other genome sites matching the Ref design; describes
  repeat content, not a filter.

## Allele columns
- `call`, `call_detail`: allelic, paralog (better site elsewhere, arms could bind), offtarget_no_arm_site (better
  site elsewhere, arms could not bind), tied_arms_bind, tied_no_arm_site, no_hit, too_short, not_placed.
- `recommended_use`: `keep` (allelic), `remove` (paralog, offtarget_no_arm_site), `sensitivity` (tied),
  `unplaced` (no_hit, too_short, not_placed), `marker_excluded`.
- `haplotig_site` (hop): all off-target best sites of the allele are at its marker's haplotig site; such alleles are
  `keep` whatever their call.
- `best_site` (chrom:start-end:strand), `best_site_is_target`, `best_edits`: best genome site and its edits.
- `offtarget_arms_could_bind`, `offtarget_min_arm_edits`: probe-arm check at the competing site.
- `gapfill_len`: length of the gap-fill placed (probe arms removed).
- `gapfill_id`: the allele ID that stands for all IDs of the marker with this same gap-fill. IDs with one gapfill_id differ only
  in the probe arms (degenerate arm bases, synthesis), not in the sample's DNA: sum their reads before counting alleles or
  calling genotypes.
- `progeny_call`: how the allele is inherited in this study's mapping progeny (run grape_DG25_all_tags_MADC_flipRefAlt_snpID_rename_inherit_20261231-012421): `consistent` with one locus,
  `paralog_like` (an extra copy beyond the ploidy), `excess_tied`, `non_mendelian`, or `uninformative` (absent from the family,
  too rare or too few progeny). Empty when the panel has no family.
- `progeny_paralog_like`: `progeny_call` is `paralog_like`. A sensitivity flag: `recommended_use` does not take it into account,
  because one family can also show distorted segregation for other reasons. For a stricter set, drop the kept alleles that have
  it and are not Ref or Alt. On a Ref or Alt allele it says that the marker carries an extra copy in that family: check the
  marker, do not drop the allele.
