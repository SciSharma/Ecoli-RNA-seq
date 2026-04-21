#!/bin/bash

#SBATCH --job-name=featureCounts    # Job name
#SBATCH --partition=medium          # Partition
#SBATCH --cpus-per-task=8           # Request 8 cores
#SBATCH --mem-per-cpu=2G            # Request 16GB of memory
#SBATCH --output=counts_%j.out      # Standard output log
#SBATCH --error=counts_%j.err       # Standard error log
#SBATCH --mail-type=ALL
#SBATCH --mail-user=p22bb002@iitj.ac.in

echo "======================================================"
echo "featureCounts started on $(hostname) at $(date)"
echo "======================================================"

# --- 1. SETUP ---
module load anaconda3/2024
eval "$(conda shell.bash hook)"
conda activate rna_seq_env_v2

# --- 2. DEFINE VARIABLES ---
# IMPORTANT: Make sure these paths are correct!
BAM_DIR="/iitjhome/p22bb002/ashish/bam_files"
ANNOTATION_GFF="/iitjhome/p22bb002/ashish/ncbi_dataset/data/GCF_000013265.1/genomic.gff"
OUTPUT_DIR="/iitjhome/p22bb002/ashish/counts"
OUTPUT_COUNTS="${OUTPUT_DIR}/raw_counts.txt"

# Create the output directory
mkdir -p ${OUTPUT_DIR}

# --- 3. RUN FEATURECOUNTS ---
featureCounts \
    -T 8 \
    -p \
    -t CDS \
    -g locus_tag \
    -a ${ANNOTATION_GFF} \
    -o ${OUTPUT_COUNTS} \
    ${BAM_DIR}/*.sorted.bam

echo "======================================================"
echo "featureCounts finished at $(date)"
echo "======================================================"
