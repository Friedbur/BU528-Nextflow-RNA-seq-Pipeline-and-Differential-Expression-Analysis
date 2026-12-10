> **Note:** Sections marked **Instructions:** are scaffolding to guide you. Delete every
> instruction block (and the Example Table) once you've filled in the section, so the final
> document contains only your specifications.

# Provided Diagram

```mermaid
flowchart TD
    samplesheet[/"Samplesheet (CSV)<br/>paired-end FASTQ reads"/]
    genome[/"Reference genome FASTA"/]
    gtf[/"GTF annotation"/]

    samplesheet --> fastqc["FASTQC"]
    genome --> index["STAR genomeGenerate"]
    gtf --> index
    samplesheet --> align["STAR align"]
    index --> align
    align -->|BAM| verse["VERSE"]
    gtf --> verse
    verse --> concat["Concatenate VERSE counts"]
    gtf --> parse["Parse GTF<br/>(gene IDs → gene names)"]

    fastqc --> multiqc["MultiQC"]
    align -->|logs| multiqc

    multiqc --> multiqc_out[("MultiQC report")]
    concat --> counts_out[("Counts matrix")]
    parse --> map_out[("Gene ID / name mapping")]
```


# Objective
>
> The pipeline we are creating takes reads from an RNAseq experiment and turns them into a gene and gene count table. aqs always we start with FastQC to do quality control on our reads. We then build an index of the human genome and align our reads using that index to analyze and see how many and what reads successfully align. We put together a table including the gene counts and the reads that fall into each gene, along with matches including the gene ID's and gene names.

# Inputs
>
> 1. How many samples? 
    - There are 6 samples, 3 controls and 3 experimental. Each sample is comprised of 2 FASTQ files named r1 and an r2.
> 2. Where and how are the samples recorded? (i.e. a samplesheet with columns named X, Y, Z, etc.)
    - The samples exist in a csv table samplesheet with the three column names: name, rq, and r2. 
>
# Outputs

Per Sample:
- A FastQC report
- A star log
- A verse counts 



Per pipeline run:
- A count matrix
- Table of genes name and ID
- A multiqc report

# Pipeline Steps


## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| FastQC  | FASTQ file | Samplesheet |
| Parse GTF | GTF | X |
| STAR index | Genome FASTA, GTF | X |
| STAR align | FASTQ files and STAR index | Samplesheet and STAR index |
| MultiQC | FastQC files, STAR log files | FastQC, STAR align |
| VERSE | BAM files, GTF | STAR align |
| Combined counts & Gene table | VERSE count files | VERSE | 
| Filter counts | Counts matrix | Combine counts |
| Differential expression| Filtered counts| Filter counts |
| Gene set enrichment | DE results, gene ID/name table | Differential expression, Parse GTF|
# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. All of
the stub runs should use the name from the CSV to identify outputs by their species
of origin.

# Environment and Reproducibility
For this project, we are switching over to using Docker containers through Singularity.

| Tool | Env file | Version |
|---|---|---|
| FastQC | `./modules/fastqc` | v0.12.1 |
| Python (parse_gtf.py) | `./modules/parse_gtf` | Python 3.14.3 |
| Star | `./modules/star_index` & `./modules/star_align` | v2.7.11b |
| MULTIQC | `./modules/multiqc` | v1.33 |
| Pandas | `./modules/concat_cts` & `./modules/parse_gtf`| v3.0.1 |
| VERSE | `./modules/verse` | v0.1.5 |



# Resource Requirements

| CPUs | RAM | Label | Process |
|---|---|---|---|
| 1 | Default  | process_single | MULTIQC, CONCAT_CTS |
| 4 | Default  | process_low | FASTQC, PARSE_GTF, STAR_INDEX |
| 8 | Default | process_medium | None currently |
| 16 | Default  | process_high | STAR_ALIGN, VERSE |

# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

# Out of Scope

- Read trimming or adapter removal
- Alignment to any genome other than human GRCh38 (GENCODE v45)
- Transcript-level / isoform quantification (counts are gene-level only)
- Running DESeq2 and gene set enrichment inside Nextflow (these are done in the R report)


# Validation Table

For differential expression, include the model design used in DESeq2 in place of the parameter
justification.

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Sequencing quality control | FastQC default settings, run on every R1 and R2 file | High | An HTML and zip report is made for all 12 FASTQ files and checked in MultiQC |
| Genome indexing | STAR genomeGenerate with the GRCh38 FASTA and GENCODE v45 GTF (default sjdbOverhang) | High | Index directory is created and STAR align runs with it without errors |
| Alignment | STAR with paired-end reads, `zcat` for gzipped input, unsorted BAM output | High | Uniquely mapped reads were about 92–94% for all 6 samples (STAR Log.final.out) |
| Quantification | VERSE with `-S` (paired-end) using the GENCODE GTF, gene-level exon counts | High | One `.exon.txt` count file is made per sample with counts for every gene |
| Counts concatenation | Python/pandas merges the 6 VERSE files on gene ID | High | `counts_matrix.csv` has 63,241 genes and 6 sample columns |
| GTF parsing | Python pulls `gene_id` and `gene_name` from gene lines of the GTF | High | `gene_names.txt` maps Ensembl IDs to gene names (e.g. ENSG00000223972.6 → DDX11L1) |
| QC aggregation & reporting | MultiQC default settings on FastQC zips and STAR logs | High | One `multiqc_report.html` includes all samples |
| Differential Expression | Design: `~ condition` (control vs exp), on counts filtered to remove low-count genes | Medium | Check results with PCA, sample distance heatmap, and volcano plot; controls and experimental samples should group apart |

