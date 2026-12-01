#!/usr/bin/env nextflow

nextflow.enable.types = true

record StarAlign {
    name: String
    r1: Path
    r2: Path
    }

process STAR_ALIGN{
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    reads: StarAlign
    index: Path

    output:
    record(
        name: reads.name,
        bam: file("${reads.name}.Aligned.out.bam"),
        log: file("*.Log.final.out")
    )

    script:
    """
    STAR --runThreadN $task.cpus \\
         --genomeDir ${index} \\
         --readFilesIn ${reads.r1} ${reads.r2} \\
         --readFilesCommand zcat \\
         --outFileNamePrefix ${reads.name}. \\
         --outSAMtype BAM Unsorted
    """

    stub:
    """
    touch ${reads.name}.Aligned.out.bam
    touch ${reads.name}.Log.final.out
    """

}