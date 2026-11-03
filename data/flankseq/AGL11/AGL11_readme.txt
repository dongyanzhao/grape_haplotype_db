
# 2026.11.3

Summary of changes per file:

File	Bogus Ref/Alt replaced	IDs renamed	Duplicate dropped	Final unique AGL11 records
v001.fa	0 (already correct)	0	0	2
v002.fa	2	7	0	9
v003.fa	2	9	1	10
v004.fa	2	61	2	61
v005.fa	2	62	2	62
v006.fa	2	67	2	67
What was done:

AGL11Exon7_000000071|Ref_0001/Alt_0002 (the fabricated/mismatched sequences present from v002 onward) were replaced with the real canonical AGL11Exon7_000000109|Ref_0001/Alt_0002 records from your corrected FASTA — v001 already had the correct pair, so it was left untouched.
Every other AGL11 allele header was renamed to its corrected full ID per the lookup table (Other_000X → RefMatch_000Y/AltMatch_000Y/Other_000Y), matched by sequence identity rather than by the old label text, so it's robust even though allele numbering differs across versions.
Where renaming collapsed a true duplicate onto the canonical Ref_0001/Alt_0002 ID (e.g. the old Other_0009/Other_0050 entries in later versions), the redundant duplicate record was dropped to avoid duplicate FASTA headers — all other ~68,000+ non-AGL11 records in each file were left completely untouched (record counts match before/after except for the AGL11 changes noted above).