#!/usr/bin/env nextflow

nextflow.enable.types = true

process CONCAT_CTS{
    label 'process_low'
    container 'ghcr.io/bu-cds-bf528/pandas:latest'

    input:
    counts: List<Path>

    output:
    file("counts_matrix.tsv")

    script:
    """
    concat_cts.py -i ${counts.join(' ')} -o counts_matrix.tsv
    """

    stub:
    """
    touch counts_matrix.tsv
    """

}