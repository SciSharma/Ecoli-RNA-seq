# Ecoli-RNA-seq

*E. coli* RNA-seq pipeline — from raw FASTQ files to differential expression results — for a study of Fenugreek (Methi) treatment effects on *E. coli* UTI89 in biofilm and planktonic growth modes.

---

## Repository Structure

```
scripts/
├── preprocessing/                   # Linux / SLURM pipeline (Steps 1–4)
│   ├── 01_download_genome.sh        # Download E. coli UTI89 genome & GFF from NCBI
│   ├── 02_build_hisat2_index.sh     # Build HISAT2 genome index
│   ├── 03_align_hisat2.sh           # Align trimmed FASTQ files → sorted BAM files
│   └── 04_featurecounts.sh          # Count reads per gene → raw count matrix
└── differential_expression/
    └── noiseq_analysis.R            # NOISeq differential expression analysis (R)
```

---

## Pipeline Overview

### Part 1 — Preprocessing (SLURM cluster)

Run the scripts in numbered order. Each script is submitted as a SLURM job with `sbatch`.

| Step | Script | Tool | Description |
|------|--------|------|-------------|
| 1 | `01_download_genome.sh` | NCBI `datasets` | Download *E. coli* UTI89 genome (GCF_000013265.1) and GFF3 annotation |
| 2 | `02_build_hisat2_index.sh` | `hisat2-build` | Build HISAT2 alignment index from the downloaded genome FASTA |
| 3 | `03_align_hisat2.sh` | HISAT2 + SAMtools | Align paired-end trimmed FASTQ files to the genome; output sorted BAM files |
| 4 | `04_featurecounts.sh` | featureCounts (subread) | Count aligned reads per CDS feature using `locus_tag`; output `raw_counts.txt` |

**Before running Step 3**, ensure your trimmed FASTQ files follow the naming convention:
```
<sample_name>_R1.trimmed.fastq.gz
<sample_name>_R2.trimmed.fastq.gz
```

### Part 2 — Differential Expression (R)

Script: `scripts/differential_expression/noiseq_analysis.R`

**Required input files:**
| File | Description |
|------|-------------|
| `counts/raw_counts.txt` | Count matrix from featureCounts (Step 4) |
| `metadata.txt` | CSV with sample names as row names and a `group` column (e.g., `Methanol_Biofilm`) |
| `genomic.gff` | GFF3 annotation file downloaded in Step 1 |

**What the script does:**
1. Loads and cleans the count matrix and sample metadata
2. Builds a gene annotation map (locus_tag → gene symbol, product) from the GFF
3. Exports genes with zero counts to `genes_with_zero_raw_counts.csv`
4. Runs **NOISeq** (TMM-normalised, no-replicate mode) for **13 pairwise comparisons** covering:
   - Each treatment vs. Untreated control (biofilm and planktonic separately)
   - Biofilm vs. Planktonic for each treatment
5. Saves annotated significant DEGs (probability > 0.8) to per-comparison CSV files named `NOISeq_<ConditionA>_vs_<ConditionB>.csv`

**Comparisons performed:**

| Comparison | Description |
|---|---|
| Methanol_Biofilm vs. Untreated_Biofilm | Methanol effect in biofilm |
| Water_Biofilm vs. Untreated_Biofilm | Water effect in biofilm |
| MDMSO_Biofilm vs. Untreated_Biofilm | DMSO effect in biofilm |
| MMtOH_Biofilm vs. Untreated_Biofilm | Methanolic extract effect in biofilm |
| Methanol_Planktonic vs. Untreated_Planktonic | Methanol effect in planktonic |
| Water_Planktonic vs. Untreated_Planktonic | Water effect in planktonic |
| MDMSO_Planktonic vs. Untreated_Planktonic | DMSO effect in planktonic |
| MMtOH_Planktonic vs. Untreated_Planktonic | Methanolic extract effect in planktonic |
| Untreated_Biofilm vs. Untreated_Planktonic | Biofilm vs. planktonic (baseline) |
| Water_Biofilm vs. Water_Planktonic | Biofilm vs. planktonic (water) |
| Methanol_Biofilm vs. Methanol_Planktonic | Biofilm vs. planktonic (methanol) |
| MDMSO_Biofilm vs. MDMSO_Planktonic | Biofilm vs. planktonic (DMSO) |
| MMtOH_Biofilm vs. MMtOH_Planktonic | Biofilm vs. planktonic (methanolic extract) |

---

## Requirements

### Cluster environment
- Anaconda3/2024 with conda environments `rna_seq_env` (Step 1) and `rna_seq_env_v2` (Steps 2–4)
- Tools: `hisat2`, `samtools`, `featureCounts` (subread), NCBI `datasets` CLI

### R environment
```r
BiocManager::install(c("NOISeq", "rtracklayer"))
```

---

## Organism

**Species:** *Escherichia coli* UTI89  
**Genome accession:** [GCF_000013265.1](https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000013265.1/)
