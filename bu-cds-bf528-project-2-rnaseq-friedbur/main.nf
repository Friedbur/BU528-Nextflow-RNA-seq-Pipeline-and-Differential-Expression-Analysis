#!/usr/bin/env nextflow

nextflow.enable.types = true


// use include to make your module processes available here
include { FASTQC } from './modules/fastqc'
include { PARSE_GTF } from './modules/parse_gtf'
include { STAR_INDEX } from './modules/star_index'
include { STAR_ALIGN } from './modules/star_align'
include { MULTIQC }    from './modules/multiqc'
include { VERSE } from './modules/verse'
include { CONCAT_CTS } from './modules/concat_cts'

workflow {
    main:

    samples_ch = channel.fromPath(params.full_reads).splitCsv(header: true).map { row -> record(name: row.name, r1: file(row.r1), r2: file(row.r2)) }

    fastq_ch = samples_ch.flatMap { s -> [ record(name: s.name, fastq: s.r1),record(name: s.name, fastq: s.r2) ]}

    fastqc_out = FASTQC(fastq_ch)

    gene_map = PARSE_GTF(file(params.gtf))

    star_index = STAR_INDEX(record(genome: file(params.genome), gtf: file(params.gtf)))

    align_out = STAR_ALIGN(samples_ch, star_index)

    multiqc_in = align_out.map { r -> r.log}.mix( fastqc_out.map {r -> r.zip}).collect()

    multiqc_out = MULTIQC(multiqc_in)

    verse_out = VERSE(align_out, file(params.gtf))

    counts_matrix = CONCAT_CTS(verse_out.collect())

    
     publish:

    fastqc     = fastqc_out

    star_logs  = align_out.map { r -> r.log }

    multiqc    = multiqc_out

    verse      = verse_out

    counts     = counts_matrix

    gene_names = gene_map
}

output {
    
    fastqc{path 'fastqc'}
   
    star_logs{path 'star_logs'}

    multiqc{path 'multiqc'}

    verse{path 'verse'}

    counts{path 'counts'}
    
    gene_names{path 'gene_names'}

}