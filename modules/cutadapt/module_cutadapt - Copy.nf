#!/usr/bin/env nextflow

// Module: Cutadapt. Trim Reads with TiPf primers and stuff

// Notes: The middle part of a read has shown to be of higher quality than the end and most of all the beginning of a read
// This step should mitigate this effect and reduce some noise in read lengths due to random stuff on beginning and end of reads

process CUTADAPT {

    publishDir params.outdir, mode: 'copy'

    container 'quay.io/biocontainers/cutadapt:5.2--py312hfabe715_2'

    input:
    path infile

    output:
    path "2_cutadapt_out_${infile.simpleName}.fastq", emit: reads
    path "info_${infile.simpleName}.tsv", emit: report

    script:
    """
    cutadapt --discard-untrimmed --times 2 \
    -g "AAAAACCACCGTTGTTATTCAACTA;min_overlap=24" -a "TAGTTGAATAACAACGGTGGTTTT;min_overlap=24" \
    -g "GCCCCTCAGAATGATATTTGTCCTCA;min_overlap=25"	-a "TGAGGACAAATATCATTCTGAGGGGC;min_overlap=25" \
    -g "AAACTGCAGCCCCTCAGAATGATATTTGTCCTCA;min_overlap=33"	-a "TGAGGACAAATATCATTCTGAGGGGCTGCAGTTT;min_overlap=33" \
    -g "GCNCCTCARAATGAYATTTGTCCTCA;min_overlap=25"	-a "TGAGGACAAATYTCATTRTGAGGNGC;min_overlap=25" \
    -g "TTATGGKTGRGTRYTDCGTTAT;min_overlap=21"	-a "ATAACGDAYRACRCAKCCATAA;min_overlap=21" \
    -g "CCATCCAACATCTCAGCATGATGAAA;min_overlap=25"	-a "TTTCATCATGCTGAGATGTTGGATGG;min_overlap=25" \
    -g "ATCAACAACTCCCTAATCGACC;min_overlap=21"	-a "GGTCGATTAGGGAGTTGTTGAT;min_overlap=21" \
    -g "ATCCGAAAAACCCACCCAC;min_overlap=18"	-a "GTGGGTGGGTTTTTCGGAT;min_overlap=18" \
    -g "AAAAATCATCGTTGTATTTCAACTA;min_overlap=24"	-a "TAGTTGAAATACAACGATGATTTTT;min_overlap=24" \
    -g "GCTCCTCAAAAGGATATTTGGCCTCA;min_overlap=25"	-a "TGAGGCCAAATATCCTTTTGAGGAGC;min_overlap=25" \
    -o "2_cutadapt_out_${infile.simpleName}.fastq" --info-file=info.tsv ${infile}

    mv info.tsv info_${infile.simpleName}.tsv
    """

}

