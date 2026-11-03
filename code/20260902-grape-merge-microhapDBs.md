# Create a pipeline to merge microhaplotype databases from different amplicon-sequencing platforms

# 2026.9.3
# Convert primer sequences in .csv to .fasta
```bash
python3 /Users/dongyan.zhao/PycharmProjects/BI/microhaps_merge_platforms/code/util_primer2fasta.py \
--input /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/primers/Grape3k_probe_sequences.csv \
--output /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/primers/Grape3k_probe_sequences.fa
```


# Run BLAST on server cbsubi2:/workdir/dz359/grape/merge_microhapDBs
```bash
blastn -task blastn-short -dust no -soft_masking false -word_size 7 \
-db /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/ref/PN40024/PN40024_assembly_v2_upper_rename.fa \
-query /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/primers/Grape3k_probe_sequences.fa \
-out /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/primers/Grape3k_probe_sequences_PN40024.bn \
-evalue 1e-5 -num_threads 6 -max_target_seqs 10 -max_hsps 5 \
-outfmt '6 qseqid qlen qstart qend sseqid slen sstart send length qcovs pident evalue'
```

# Get the length of rhAmpSeq alleles
```bash
python3 /Users/dongyan.zhao/PycharmProjects/BI/microhaps_merge_platforms/code/util_fasta_cal_allele_length.py \
/Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/rhAmpSeq/HaplotypeAllele_new.fasta
```
=============================================
PROCESSING COMPLETE
=============================================
Allele details saved to : /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/rhAmpSeq/HaplotypeAllele_new_allele_lengths.csv
Marker summary saved to : /Users/dongyan.zhao/PycharmProjects/BI/grape_dartag_00_microhaplotype_db/data/rhAmpSeq/HaplotypeAllele_new_marker_summary.csv

---------------------------------------------
Total Unique Markers    : 2,150
Total Alleles Processed : 1,579,620
Global Avg Length       : 184.79 bp
Global Max Length       : 249 bp
Global Min Length       : 82 bp
=============================================


# Extract the BLAST hit with the longest coverage
```bash
python3 /Users/dongyan.zhao/PycharmProjects/BI/01_dartag_alleles/code/04_util/util_blast_longest_cov.py \
```