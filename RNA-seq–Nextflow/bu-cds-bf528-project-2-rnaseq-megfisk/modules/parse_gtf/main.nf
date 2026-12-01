#!/usr/bin/env nextflow

nextflow.enable.types = true


record ParseGTF {
    id: String
    gtf: Path

}

process PARSE_GTF{
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/biopython:latest'

    input:
    geneGTF: ParseGTF

    output:
    record(
        id: geneGTF.id,
        genes: file("${geneGTF.id}.genes.tsv"))
    
    script:
    """
    parse_gtf.py ${geneGTF.gtf} ${geneGTF.id}.genes.tsv
    """

    stub:
    """
    touch ${geneGTF.id}.genes.tsv
    """
}