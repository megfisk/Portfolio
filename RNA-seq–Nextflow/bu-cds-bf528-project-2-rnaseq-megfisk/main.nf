#!/usr/bin/env nextflow

nextflow.enable.types = true


// use include to make your module processes available here
include {FASTQC} from './modules/fastqc'
include {PARSE_GTF} from './modules/parse_gtf'
include {STAR_INDEX} from './modules/star_index'
include {STAR_ALIGN} from './modules/star_align'
include {MULTIQC} from './modules/multiqc'
include {VERSE} from './modules/verse'
include {CONCAT_CTS} from './modules/concat_cts'

workflow {
    main:
    
        read_pairs_ch = channel.of(file(params.full_reads)).splitCsv(header:true).map {row -> record(name:row.name, r1: file(row.r1), r2: file(row.r2))}
        fastqc_ch = read_pairs_ch.flatMap {it -> [record(name: it.name, fastq: it.r1), record(name: it.name, fastq: it.r2)]}
        gtf_ch = channel.of(record(id: 'GRCh38', gtf: file(params.gtf)))
        star_index_ch = channel.of(record(id: 'GRCh38', gtf: file(params.gtf), fasta: file(params.genome)))
        

        fastqc_out = FASTQC(fastqc_ch)

        parse_gtf_out = PARSE_GTF(gtf_ch)
        star_index_out = STAR_INDEX(star_index_ch)
        star_align_out = STAR_ALIGN(read_pairs_ch, star_index_out.map { r -> r.index }.first())
       
        multiqc_ch = fastqc_out.map{ r -> r.zip }.mix( star_align_out.map { r -> r.log } ).collect().map{files -> record(id: 'all', files: files)}
       
        multiqc_out = MULTIQC(multiqc_ch)

        verse_ch = star_align_out.map {r -> record(name: r.name, bam: r.bam)}
        verse_out = VERSE(verse_ch, file(params.gtf))
        
        concat_cts_ch = verse_out.map{r -> r.counts }.collect() .map { files -> files instanceof Map ? (files.keySet() as List) : (files as List)}
        concat_cts_out = CONCAT_CTS(concat_cts_ch)

    
        publish:
            parsed_gtf = parse_gtf_out
            multiqc_report = multiqc_out
            counts_matrix = concat_cts_out

    
}

output {
    parsed_gtf {
        path("results/")
    }
    
    multiqc_report {
        path("results/")
    }

    counts_matrix {
        path("results/")
    }
}