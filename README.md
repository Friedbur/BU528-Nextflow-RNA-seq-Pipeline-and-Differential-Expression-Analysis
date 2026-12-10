# RNA-seq Differential Expression Pipeline and Analysis

## Introduction

This project takes raw RNA-seq data from human cells and turns it into biological insight. The experiment compares 3 control and 3 experimental samples, each sequenced as paired-end reads (12 FASTQ files, roughly 85-119 million read pairs per sample), to find which genes and pathways change in response to the experimental condition.

A Nextflow pipeline handles the data processing. It runs quality control, aligns the reads to the human genome and counts reads per gene, producing a genes x samples counts matrix. An R Markdown report then takes that matrix through filtering, differential expression with DESeq2, sample-level QC and pathway enrichment with DAVID and fgsea. The results are also compared with a published study of the TYK2 gene in pancreatic cell development.

Overall, the experimental condition shifted cells away from a neuron-like, synaptic state toward an extracellular-matrix and stress-response (p53) state. The full methods, figures and interpretation are in `rnaseq-report.html`.

## Part 1: The pipeline

```
samplesheet ──► FASTQC ─────────────────────┐
                                            ├─► MULTIQC ─► multiqc_report.html
genome + GTF ─► STAR_INDEX ─► STAR_ALIGN ───┤
                                  │         (STAR logs)
                                  └─► VERSE ─► CONCAT_CTS ─► counts_matrix.csv
GTF ─► PARSE_GTF ─► gene_names.txt
```

The workflow is defined in `main.nf`, and each step is its own module under `modules/`. Samples are read from a samplesheet CSV, so the same code runs on the subsampled test data or the full data. Each process runs in a container with a fixed tool version, and each has a `stub:` block so the workflow wiring can be tested quickly with `-stub-run`.

| Step | Tool | What it does |
|---|---|---|
| `FASTQC` | FastQC | Scores the quality of every FASTQ file (12 reports) |
| `PARSE_GTF` | Python (pandas) | Builds a table mapping Ensembl gene IDs to gene names |
| `STAR_INDEX` | STAR | Builds a searchable index of the GRCh38 genome with the GENCODE v45 annotation |
| `STAR_ALIGN` | STAR | Aligns each sample's read pairs to the genome and writes a BAM and an alignment log |
| `MULTIQC` | MultiQC | Combines FastQC and STAR results into one report |
| `VERSE` | VERSE | Counts how many reads fall in the exons of each gene, per sample |
| `CONCAT_CTS` | Python (pandas) | Merges the per-sample count files into one genes x samples matrix |

**Outputs:** FastQC reports, STAR logs, a MultiQC report, per-sample VERSE counts, `counts_matrix.csv`, and `gene_names.txt`. They are published to `results/` (or `full_results/` for the full run).

**Running it:** the pipeline was developed for the BU Shared Computing Cluster (SGE scheduler, Singularity containers).

```bash
nextflow run main.nf -profile local,singularity -stub-run   # quick wiring test
nextflow run main.nf -profile cluster,singularity           # full run on the cluster
```

Reference paths and samplesheets are set in `params` in `nextflow.config`. `STAR_ALIGN` requests AVX2-capable nodes, because STAR crashed with illegal-instruction errors on older nodes.

## Analysis

The R Markdown report (`rnaseq-report.Rmd`, knitted to `rnaseq-report.html`) contains the read QC review, count filtering, DESeq2 results, PCA and distance heatmap, DAVID and fgsea enrichment, interpretation, and the comparison to the published study.

To re-knit, run the pipeline first so `full_results/counts/counts_matrix.csv` and `full_results/gene_names/gene_names.txt` exist. The R packages used are tidyverse, DESeq2, fgsea and pheatmap. Update the `gmtPathways()` path in the fgsea chunk to the `.gmt` file in this repo.

## Repository layout

```
main.nf                  workflow definition
nextflow.config          parameters and execution profiles
modules/                 one folder per process (fastqc, star_index, star_align, ...)
bin/                     helper scripts (parse_gtf.py, concat_cts.py)
full_samplesheet.csv     samplesheet for the full data
subset_samplesheet.csv   samplesheet for the subsampled test data
specifications.md        pipeline design specification
project-2-workflow-diagram.svg
rnaseq-report.Rmd/.html  analysis and knitted report
Reports/                 Nextflow run reports from earlier executions
*.gmt, *_genes.txt, DAVIDChartReport_*.csv   enrichment inputs and results
```
