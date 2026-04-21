#!/bin/bash

#SBATCH --job-name=hisat2_index     # Job name
#SBATCH --partition=medium          # Partition
#SBATCH --cpus-per-task=8           # Request 8 cores
#SBATCH --mem-per-cpu=4G            # Request 32GB of memory (index building can be memory intensive)
#SBATCH --output=index_build_%j.out # Standard output log
#SBATCH --error=index_build_%j.err  # Standard error log
#SBATCH --mail-type=ALL
#SBATCH --mail-user=p22bb002@iitj.ac.in

echo "======================================================"
echo "Index building started on $(hostname) at $(date)"
echo "======================================================"

# --- 1. SETUP ---
# Load anaconda and activate your environment
module load anaconda3/2024
eval "$(conda shell.bash hook)"
conda activate rna_seq_env_v2

# --- 2. DEFINE VARIABLES ---
# IMPORTANT: Make sure these paths are correct!
GENOME_DIR="/iitjhome/p22bb002/ashish/ncbi_dataset/data/GCF_000013265.1"
GENOME_FASTA="${GENOME_DIR}/GCF_000013265.1_ASM1326v1_genomic.fna"
INDEX_NAME="ecoli_uti89_index"

# --- 3. RUN HISAT2-BUILD ---
# This creates the index files in the same directory as the genome
hisat2-build ${GENOME_FASTA} ${GENOME_DIR}/${INDEX_NAME}

echo "======================================================"
echo "Index building finished at $(date)"
echo "======================================================"
