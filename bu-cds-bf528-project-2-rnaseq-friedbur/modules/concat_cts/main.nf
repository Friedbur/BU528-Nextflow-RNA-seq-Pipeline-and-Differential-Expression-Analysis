#!/usr/bin/env nextflow

nextflow.enable.types = true

process CONCAT_CTS {
    label 'process_single'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    files: List<Path>

    output:
    file("counts_matrix.csv")

    script:
    """
    concat_cts.py -i *.exon.txt -o counts_matrix.csv
    """

    stub:
    """
    touch counts_matrix.csv
    """
}
