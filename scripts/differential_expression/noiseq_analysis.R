# =============================================================================
# Automated NOISeq Analysis for All Comparisons
# =============================================================================

# =============================================================================
# Step 1: Load Libraries and Data
# =============================================================================
# Install packages if you don't have them
if (!requireNamespace("BiocManager", quietly = TRUE)) install.packages("BiocManager")
if (!requireNamespace("NOISeq", quietly = TRUE)) BiocManager::install("NOISeq")
if (!requireNamespace("rtracklayer", quietly = TRUE)) BiocManager::install("rtracklayer")

library(NOISeq)
library(rtracklayer)

# --- Load Data ---
# Load the final, correct count matrix (make sure the path is correct)
countData <- read.table("counts/raw_counts.txt", header = TRUE, row.names = 1, sep = "\t")

# Load the metadata file with the combined 'group' column
metaData <- read.csv("metadata.txt", row.names = 1)

# Load the GFF annotation file
gff <- rtracklayer::import("genomic.gff")


# =============================================================================
# Step 2: Prepare and Clean Data
# =============================================================================
# Remove the first 5 non-sample columns
countData <- countData[, 6:ncol(countData)]

# Clean the messy column names
colnames(countData) <- gsub(".sorted.bam", "", colnames(countData))
colnames(countData) <- gsub(".*bam_files.", "", colnames(countData))

# Ensure data is ordered correctly according to the metadata
countData <- countData[, rownames(metaData)]
print("Do column names match metadata row names?")
print(all(colnames(countData) == rownames(metaData))) # Should be TRUE


# =============================================================================
# Step 3: Create Annotation Map from GFF
# =============================================================================
# Build the annotation map BEFORE it is needed for zero-count gene annotation
gff_df <- as.data.frame(gff)
gff_cds <- subset(gff_df, type == "CDS")
annotation_map <- data.frame(
  locus_tag  = gff_cds$locus_tag,
  gene_symbol = gff_cds$gene,
  product    = gff_cds$product
)
annotation_map <- annotation_map[!duplicated(annotation_map$locus_tag), ]


# =============================================================================
# Step 4: Identify and Export Genes with Zero Counts
# =============================================================================
rows_with_zero <- apply(countData, 1, function(x) any(x == 0))
countData_with_zero <- countData[rows_with_zero, ]

if (nrow(countData_with_zero) > 0) {
  countData_with_zero$locus_tag <- rownames(countData_with_zero)

  annotated_zero_genes <- merge(countData_with_zero,
                                annotation_map,
                                by = "locus_tag",
                                all.x = TRUE)

  write.csv(annotated_zero_genes, file = "genes_with_zero_raw_counts.csv", row.names = TRUE)
  print(paste("Genes with zero counts exported:", nrow(annotated_zero_genes)))
}


# =============================================================================
# Step 5: Create NOISeq Data Object
# =============================================================================
myfactors  <- data.frame(group = metaData$group)
data_object <- readData(data = countData, factors = myfactors)


# =============================================================================
# Step 6: Define All Comparisons and Run Analysis in a Loop
# =============================================================================
# Each element is a vector of two conditions: c("Condition_A", "Condition_B")
comparisons <- list(
  # Biofilm treatments vs. Untreated Biofilm
  c("Methanol_Biofilm",  "Untreated_Biofilm"),
  c("Water_Biofilm",     "Untreated_Biofilm"),
  c("MDMSO_Biofilm",     "Untreated_Biofilm"),
  c("MMtOH_Biofilm",     "Untreated_Biofilm"),

  # Planktonic treatments vs. Untreated Planktonic
  c("Methanol_Planktonic",  "Untreated_Planktonic"),
  c("Water_Planktonic",     "Untreated_Planktonic"),
  c("MDMSO_Planktonic",     "Untreated_Planktonic"),
  c("MMtOH_Planktonic",     "Untreated_Planktonic"),

  # Biofilm vs. corresponding Planktonic
  c("Untreated_Biofilm",  "Untreated_Planktonic"),
  c("Water_Biofilm",      "Water_Planktonic"),
  c("Methanol_Biofilm",   "Methanol_Planktonic"),
  c("MDMSO_Biofilm",      "MDMSO_Planktonic"),
  c("MMtOH_Biofilm",      "MMtOH_Planktonic")
)

# Loop through each comparison
for (comp in comparisons) {
  condition_A <- comp[1]
  condition_B <- comp[2]

  # Create a clean filename for the output
  filename <- paste0("NOISeq_", condition_A, "_vs_", condition_B, ".csv")

  print(paste("Running analysis for:", condition_A, "vs", condition_B))

  # Run the NOISeq analysis for the current pair
  noiseq_results <- noiseq(data_object,
                           k          = 0.5,
                           norm       = "tmm",
                           replicates = "no",
                           factor     = "group",
                           conditions = c(condition_A, condition_B))

  # Extract significant genes (probability > 0.8)
  significant_results <- degenes(noiseq_results, q = 0.8, M = NULL)

  # Annotate the results if there are any significant genes
  if (nrow(significant_results) > 0) {
    significant_results$locus_tag <- rownames(significant_results)

    annotated_significant_results <- merge(significant_results,
                                           annotation_map,
                                           by = "locus_tag",
                                           all.x = TRUE)

    write.csv(annotated_significant_results, file = filename, row.names = FALSE)
  } else {
    # If no significant genes, create an empty file to indicate the analysis was run
    write.csv(data.frame(), file = filename, row.names = FALSE)
  }

  print(paste("Results saved to:", filename))
}

print("All analyses complete!")
