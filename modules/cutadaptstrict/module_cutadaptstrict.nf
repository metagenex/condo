#!/usr/bin/env nextflow

// Module: Cutadapt. Trim Reads with TiPf primers and stuff

// Notes: The middle part of a read has shown to be of higher quality than the end and most of all the beginning of a read
// This step should mitigate this effect and reduce some noise in read lengths due to random stuff on beginning and end of reads

process CUTADAPTSTRICT {

    publishDir params.outdir, mode: 'copy'

    container 'quay.io/biocontainers/cutadapt:5.2--py312hfabe715_2'

    input:
    path infile

    output:
    path "2_cutadapt_out_${infile.simpleName}.fastq", emit: reads
    path "info_${infile.simpleName}.tsv", emit: report

    script:
    """
    cutadapt --discard-untrimmed \
    -g "^AAAAACCACCGTTGTTATTCAACTA...TAGTTGAATAACAACGGTGGTTTT" \
    -g "^GCCCCTCAGAATGATATTTGTCCTCA...TGAGGACAAATATCATTCTGAGGGGC" \
    -g "^AAACTGCAGCCCCTCAGAATGATATTTGTCCTCA...TGAGGACAAATATCATTCTGAGGGGCTGCAGTTT" \
    -g "^GCNCCTCARAATGAYATTTGTCCTCA...TGAGGACAAATYTCATTRTGAGGNGC" \
    -g "^TTATGGKTGRGTRYTDCGTTAT...ATAACGDAYRACRCAKCCATAA" \
    -g "^CCATCCAACATCTCAGCATGATGAAA...TTTCATCATGCTGAGATGTTGGATGG" \
    -g "^ATCAACAACTCCCTAATCGACC...GGTCGATTAGGGAGTTGTTGAT" \
    -g "^ATCCGAAAAACCCACCCAC...GTGGGTGGGTTTTTCGGAT" \
    -g "^AAAAATCATCGTTGTATTTCAACTA...TAGTTGAAATACAACGATGATTTTT" \
    -g "^GCTCCTCAAAAGGATATTTGGCCTCA...TGAGGCCAAATATCCTTTTGAGGAGC" \
    -o "2_cutadapt_out_${infile.simpleName}.fastq" --info-file=info.tsv ${infile}

    mv info.tsv info_${infile.simpleName}.tsv
    """

}

