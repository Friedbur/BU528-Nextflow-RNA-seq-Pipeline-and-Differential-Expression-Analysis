#!/usr/bin/env nextflow

nextflow.enable.types = true


record StarAlignRec {
    name: String
    r1: Path
    r2: Path
}

process STAR_ALIGN {
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'
    clusterOptions '-P bf528 -l avx2' //I kept getting illegal instruction error on star align, reccomended i add this line?
    

    input:
    sample: StarAlignRec
    index: Path

    output:
    record(
        name: sample.name,
        bam: file("${sample.name}.Aligned.out.bam"),
        log: file("${sample.name}.Log.final.out")
    )

    script:
    """
    STAR --runThreadN $task.cpus --genomeDir $index --readFilesIn $sample.r1 $sample.r2 --readFilesCommand zcat --outFileNamePrefix ${sample.name}. --outSAMtype BAM Unsorted
    """

    stub:
    """
    touch ${sample.name}.Aligned.out.bam
    touch ${sample.name}.Log.final.out
    """
}