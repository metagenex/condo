#!usr/bin/env nextflow

// Module: initdata
// Purpose: Handle different input formats. Concatenate binned read files to one fastq.gz file to be used as input for cutadapt

process INITDATA {

    publishDir params.outdir, mode: 'copy'

    container 'python:3.12-slim'

    input:
    path datadir

    output:
    path("*.fastq.gz")

    script:
    """
    1_format_input.py -i ${datadir} -o .
    """
    //python ${projectDir}/scripts/1_format_input.py -i ${datadir} -o .
}
