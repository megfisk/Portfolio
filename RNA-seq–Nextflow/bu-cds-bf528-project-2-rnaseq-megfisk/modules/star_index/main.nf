#!/usr/bin/env nextflow

nextflow.enable.types = true

record StarIndex {
    id: String
    gtf: Path
    fasta: Path
}

process STAR_INDEX{
    label 'process_high'
    container 'ghcr.io/bu-cds-bf528/star:latest'

    input:
    star: StarIndex

    output:
    record(
        id: star.id,
        index: file("star_index")
    )

    script:
    """
    mkdir star_index
    STAR --runMode genomeGenerate \\
         --genomeDir star_index \\
         --genomeFastaFiles ${star.fasta} \\
         --sjdbGTFfile ${star.gtf} \\
         --runThreadN ${task.cpus}
    """
    
    stub:
    """
    mkdir star_index
    touch star_index/SA star_index/Genome
    """
}