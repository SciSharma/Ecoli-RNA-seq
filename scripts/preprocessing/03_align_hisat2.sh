#!/bin/bash

#SBATCH --job-name=hisat2_align     # Job name
#SBATCH --partition=medium          # Partition
#SBATCH --cpus-per-task=8           # Request 8 cores
#SBATCH --mem-per-cpu=3G            # Request 24GB of memory
#SBATCH --output=align_%j.out       # Standard output log
#SBATCH --error=align_%j.err        # Standard error log
#SBATCH --mail-type=ALL
#SBATCH --mail-user=p22bb002@iitj.ac.in

echo "======================================================"
echo "Alignment started on $(hostname) at $(date)"
echo "======================================================"

# --- 1. SETUP ---
module load anaconda3/2024
eval "$(conda shell.bash hook)"
conda activate rna_seq_env_v2

# --- 2. DEFINE VARIABLES ---
# IMPORTANT: Make sure these paths are correct!
TRIMMED_DIR="/iitjhome/p22bb002/ashish/trimmed_fastq"
INDEX_PATH="/iitjhome/p22bb002/ashish/ncbi_dataset/data/GCF_000013265.1/ecoli_uti89_index"
BAM_DIR="/iitjhome/p22bb002/ashish/bam_files"

# Create the output directory
mkdir -p ${BAM_DIR}

# --- 3. RUN ALIGNMENT IN A LOOP ---
for R1_FILE in ${TRIMMED_DIR}/*_R1.trimmed.fastq.gz
do
    # Get the R2 filename by replacing R1 with R2
    R2_FILE=${R1_FILE/_R1.trimmed.fastq.gz/_R2.trimmed.fastq.gz}

    # Get a clean sample name for the output BAM file
    SAMPLE_NAME=$(basename ${R1_FILE} _R1.trimmed.fastq.gz)

    echo "Aligning sample: ${SAMPLE_NAME}"

    # Align with HISAT2 and pipe directly to samtools to create a sorted BAM file
    hisat2 -p 8 -x ${INDEX_PATH} -1 ${R1_FILE} -2 ${R2_FILE} | samtools sort -o ${BAM_DIR}/${SAMPLE_NAME}.sorted.bam -
done

echo "======================================================"
echo "Alignment finished at $(date)"
echo "======================================================"
