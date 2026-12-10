#!/usr/bin/env nextflow

nextflow.enable.types = true

process PARSE_GTF {
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    gtf: Path

    output:
    file("gene_names.txt")

    script:
    """
    parse_gtf.py -i $gtf -o gene_names.txt
    """

    stub:
    """
    touch gene_names.txt
    """
}