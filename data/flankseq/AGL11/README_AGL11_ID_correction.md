# 2026.11.3

AGL11Exon7 Allele ID Correction — README

## Problem found
The AGL11 seedlessness marker (Arg197Leu, VviAGL11) had two bugs in the microhaplotype database:

1. **CloneID `AGL11Exon7_000000109` should be the canonical G/T for seedless trait
    CloneID, `AGL11Exon7_000000071` should be another SNP site (210 aa).
2. **Wrong Ref/Alt sequences, the
   `Ref_0001`/`Alt_0002` records were silently replaced by two fabricated sequences that
   don't match the true canonical Ref/Alt, nor any real "Other" haplotype. As a result,
   every real sample genotyped against these files showed **zero reads** for Ref/Alt —
   making the marker look entirely non-segregating, when in fact the real Arg197Leu
   mutation (CGC→CTC at position 62, 0-based) is present in 14 of the 67 real haplotypes.


## Correction logic
For every allele, compared against canonical Ref/Alt at the causal SNP (position 63, 1-based):

| Corrected ID | Criteria |
|---|---|
| `Ref` | Sequence identical to canonical Ref |
| `Alt` | Sequence identical to canonical Alt |
| `RefMatch_000N` | Carries Ref's base (G) at the causal SNP, plus off-target SNPs elsewhere |
| `AltMatch_000N` | Carries Alt's base (T) at the causal SNP, plus off-target SNPs elsewhere |
| `Other_000N` | Neither G nor T at the causal SNP position |

- All alleles renamed under the single unified locus `AGL11Exon7_000000109`.
- `RefMatch`, `AltMatch`, `Other` each numbered contiguously from `0001` (original allele
  order), independent of their old `Other_000X` numbers.
- True duplicates (sequence-identical to canonical Ref/Alt) collapsed onto `Ref_0001`/
  `Alt_0002` rather than kept as separate numbered entries.

## Files produced
- `AGL11_allele_ID_correction_lookup.csv` — all 69 original alleles, their SNP positions/
  changes (1-based, vs. canonical Ref), and corrected ID.
- `grape_allele_db_v006_AGL11_renamed.fa` — 67 unique corrected AGL11 records.

## Applied to production database
Propagated into `data/versions/grape_allele_db_v00{1-6}.fa` by **sequence match** (not by
old header text, since numbering differs across versions):
- Replaced the fabricated `Ref_0001`/`Alt_0002` records (v002–v006) with the true canonical
  pair.
- Renamed every other AGL11 header to its corrected ID.
- Dropped duplicate records created when a true-duplicate allele collapsed onto `Ref`/`Alt`
  (avoids duplicate FASTA headers).
- All non-AGL11 records (tens of thousands per file) left untouched; `v001.fa` needed no
  sequence fix (already correct), only header unification.
- Originals backed up to `data/versions/_backup_pre_AGL11_fix/*.fa.bak` before overwrite.

## Troubleshooting notes
- Genotype-vs-phenotype concordance checks must use the **real** `Ref`/`Alt`/`RefMatch`/
  `AltMatch` calls post-correction — the pre-fix files would show false "0% concordance"
  because the marker alleles never had reads.
- When matching across database versions, always match by **sequence**, not by allele
  number — the same numeric suffix can refer to different sequences in different versions.


All 6 matchCnt_lut.txt files updated and verified consistent (each version's col2 matches the next version's col3). Final state:

Version	Other	RefMatch	AltMatch
v001	0	0	0
v002	0	6	1
v003	0	7	1
v004	6	40	13
v005	6	41	13
v006	6	45	14

Verify matchCnt_lut row counts unchanged (only values edited) and spot check files
10 lines of output
All matchCnt_lut.txt files in data/versions/ are updated — same line counts as before (only the AGL11 rows' labels/values changed), now reflecting:

Unified locus AGL11Exon7_000000109 (replacing the old 000000071)
Real per-category counts (RefMatch/AltMatch/Other) instead of everything lumped under Other
Correct version-over-version growth tracking (col2 = this version's count, col3 = previous version's count), verified consistent across adjacent versions