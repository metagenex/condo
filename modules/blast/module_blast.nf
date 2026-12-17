#!/usr/bin/env nextflow

// Module: BLAST. Blast asv's against reference database


process BLAST {
    debug true
    publishDir params.outdir, mode: 'copy'

    container 'quay.io/biocontainers/blast:2.17.0--hb02a186_1'

    input:
    path infile
    val fastaref

    output:
    path "5_alignment_${infile.baseName.split('_')[3]}.tsv"

    script:
    """
    # echo ${fastaref}
    # ls /db${fastaref}
    blastn -query ${infile} -db /db${fastaref} -max_hsps 1 -max_target_seqs 5 -outfmt 6 > 5_alignment_${infile.baseName.split('_')[3]}.tsv
    """
    //blastn -query ${infile} -subject ${fastaref} -max_hsps 1 -max_target_seqs 5 -outfmt 6 > 5_alignment_${infile.baseName.split('_')[3]}.tsv
}