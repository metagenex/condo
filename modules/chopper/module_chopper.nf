#!/usr/bin/env nextflow

// Module: Chopper: Keep only reads exceeding the minimum per read mean phred quality
// Also filters read by min and max read lengths


process CHOPPER {
    
    container 'quay.io/biocontainers/chopper:0.15.0--h7f49ad2_0'

    publishDir params.outdir, mode: 'copy'//, saveAs: { filename -> "3_choppa_out_${infile.baseName.split('_')[3]}.fastq"}

    input:
    path infile

    output:
    path "3_choppa_out_${infile.baseName.split('_')[3]}.fastq"

    script:
    """
    chopper -i ${infile} -q ${params.minqval} --minlength ${params.minreadlen} --maxlength ${params.maxreadlen} > "3_choppa_out_${infile.baseName.split('_')[3]}.fastq"
    """
}
















