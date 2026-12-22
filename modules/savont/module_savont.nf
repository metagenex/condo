#!/usr/bin/env nextflow

// Module: SAVONT: Runs Savont on quality and length filtered reads and generates ASV's


process SAVONT {
    container 'quay.io/biocontainers/savont:0.9.0--hec9b1f2_0'
    errorStrategy 'ignore'

    //publishDir params.outdir, mode: 'copy', saveAs: { filename -> "4_savont_out_${infile.baseName.split('_')[3]}.fasta"}
    publishDir params.outdir, mode: 'copy'

    input:
    path infile

    output:
    //path "final_asvs.fasta"
    path "4_savont_out_${infile.baseName.split('_')[3]}.fasta"

    script:
    """
    savont asv ${infile} --min-read-length 150 -o .
    mv final_asvs.fasta 4_savont_out_${infile.baseName.split('_')[3]}.fasta
    """
}

