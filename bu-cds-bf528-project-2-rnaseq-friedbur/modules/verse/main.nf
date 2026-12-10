#!/usr/bin/env nextflow

nextflow.enable.types = true

record AlignRec {
    name: String
    bam: Path
    log: Path
}

process VERSE {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/verse:latest'

    input:
    aln: AlignRec
    gtf: Path

    output:
    file("${aln.name}.exon.txt")

    script:
    """
    verse -S -a $gtf -o ${aln.name} $aln.bam
    """

    stub:
    """
    touch ${aln.name}.exon.txt
    """
}