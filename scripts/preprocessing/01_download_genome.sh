#!/bin/bash

#SBATCH --job-name=download_genome   # A name for your job
#SBATCH --partition=small            # Or 'small' is likely fine
#SBATCH --cpus-per-task=1            # Downloading is not multi-threaded
#SBATCH --output=download_%j.out     # Standard output log
#SBATCH --error=download_%j.err      # Standard error log
#SBATCH --mail-type=ALL
#SBATCH --mail-user=p22bb002@iitj.ac.in

echo "======================================================"
echo "Download started on $(hostname) at $(date)"
echo "======================================================"

# --- 1. SETUP ---
# Load anaconda and activate your environment so it knows the 'datasets' command
module load anaconda3/2024
eval "$(conda shell.bash hook)"
conda activate rna_seq_env

# --- 2. DEFINE DIRECTORY ---
# Navigate to the directory where you want the download to happen
# This keeps your home directory clean
cd /iitjhome/p22bb002/ashish/

# --- 3. RUN THE DOWNLOAD COMMAND ---
datasets download genome accession GCF_000013265.1 --include gff3,genome

echo "======================================================"
echo "Download finished at $(date)"
echo "======================================================"
