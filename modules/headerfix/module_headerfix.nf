#!usr/bin/env nextflow

// Module: headerfix: fastq headers have tabs in them which interferes with cutadapt info_file output formatting


process HEADERFIX {
    debug true
    publishDir params.outdir, mode: 'copy'

    container 'quay.io/biocontainers/seqkit:2.14.0--hb192632_0'

    input:
    path infile

    output:
    path("${infile.name}")

    script:
    """
    seqkit replace -p '\t' -r '_' ${infile} -o tmp.fastq.gz
    mv tmp.fastq.gz ${infile.name}
    echo ${infile.name}
    
    """
}












