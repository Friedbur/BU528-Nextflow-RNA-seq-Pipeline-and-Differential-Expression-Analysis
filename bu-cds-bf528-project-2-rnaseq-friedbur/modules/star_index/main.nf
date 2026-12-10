#!/usr/bin/env nextflow

nextflow.enable.types = true

record StarIndexRec {
    genome: Path
    gtf: Path
}

process STAR_INDEX {
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    ref: StarIndexRec

    output:
    file("star_index")

    script:
    """
    mkdir star_index
    STAR --runMode genomeGenerate --genomeDir star_index --genomeFastaFiles $ref.genome --sjdbGTFfile $ref.gtf --runThreadN $task.cpus
    """
    stub:
    """
    mkdir star_index
    """
}