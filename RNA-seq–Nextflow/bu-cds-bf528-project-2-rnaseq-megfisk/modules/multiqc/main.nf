#!/usr/bin/env nextflow

nextflow.enable.types = true

record MultiQC {
    id: String
    files: List<Path>
}

process MULTIQC{
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/multiqc:latest'

    input:
    qc: MultiQC

    output:
    file("multiqc_report.html")

    script:
    """
    multiqc -f .
    """

    stub:
    """
    touch multiqc_report.html
    """
}