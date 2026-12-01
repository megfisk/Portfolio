#!/usr/bin/env nextflow

nextflow.enable.types = true

record VerseInput {
    name: String
    bam: Path
}

process VERSE{
    label 'process_medium'
    container 'ghcr.io/bu-cds-bf528/verse:latest'

    input:
    ver: VerseInput
    gtf: Path

    output:
    record(
        name:    ver.name,
        counts:  file("${ver.name}.exon.txt"),
        summary: file("${ver.name}.exon.summary.txt")
    )

    script:
    """
    verse -S -a ${gtf} -o ${ver.name} ${ver.bam}
    """
    stub:
    """
    touch ${ver.name}.exon.txt
    touch ${ver.name}.exon.summary.txt
    """
}