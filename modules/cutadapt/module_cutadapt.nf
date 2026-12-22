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
    -g "L14735=AAAAACCACCGTTGTTATTCAACTA;min_overlap=24" -a "L14735_rev=TAGTTGAATAACAACGGTGGTTTT;min_overlap=24" \
    -g "H15149=GCCCCTCAGAATGATATTTGTCCTCA;min_overlap=25"	-a "H15149_rev=TGAGGACAAATATCATTCTGAGGGGC;min_overlap=25" \
    -g "H15149long=AAACTGCAGCCCCTCAGAATGATATTTGTCCTCA;min_overlap=33"	-a "H15149long_rev=TGAGGACAAATATCATTCTGAGGGGCTGCAGTTT;min_overlap=33" \
    -g "H15149ad=GCNCCTCARAATGAYATTTGTCCTCA;min_overlap=25"	-a "H15149ad_rev=TGAGGACAAATRTCATTYTGAGGNGC;min_overlap=25" \
    -g "CEFH=TTATGGKTGRGTRYTDCGTTAT;min_overlap=21"	-a "CEFH_rev=ATAACGHARYACYCAMCCATAA;min_overlap=21" \
    -g "CytB1=CCATCCAACATCTCAGCATGATGAAA;min_overlap=25"	-a "CytB1_rev=TTTCATCATGCTGAGATGTTGGATGG;min_overlap=25" \
    -g "Bird1F=ATCAACAACTCCCTAATCGACC;min_overlap=21"	-a "Bird1F_rev=GGTCGATTAGGGAGTTGTTGAT;min_overlap=21" \
    -g "Hai1F=ATCCGAAAAACCCACCCAC;min_overlap=18"	-a "Hai1F_rev=GTGGGTGGGTTTTTCGGAT;min_overlap=18" \
    -g "Cyt01P=AAAAATCATCGTTGTATTTCAACTA;min_overlap=24"	-a "Cyt01P_rev=TAGTTGAAATACAACGATGATTTTT;min_overlap=24" \
    -g "Cyt02AP=GCTCCTCAAAAGGATATTTGGCCTCA;min_overlap=25"	-a "Cyt02AP_rev=TGAGGCCAAATATCCTTTTGAGGAGC;min_overlap=25" \
    -o "2_cutadapt_out_${infile.simpleName}.fastq" --info-file=info.tsv ${infile}

    mv info.tsv info_${infile.simpleName}.tsv
    """

}


process CUTADAPTEVAL {
    // Read in cutadapto output info_file_$bc.tsv and extract which two primers adhered to one read
    // awk step is necessary because the cutadapt output file is usually too broken to be read in by high level csv parsers like read.table or pd.read_csv
    publishDir params.outdir, mode: 'copy'

    container 'quay.io/biocontainers/pandas:2.2.3'

    input:
    path infile

    output:
    path "primerpairs_${infile.simpleName}.tsv"

    script:
    """
    awk  'BEGIN{FS="\t"; OFS="\t"} \$4!="" {print \$1,\$8}' ${infile} > processed_${infile.simpleName}.tsv
    summarize_cutadapt.py -i processed_${infile.simpleName}.tsv -o ./primerpairs_${infile.simpleName}.tsv
    rm processed_${infile.simpleName}.tsv

    """
    //python ${projectDir}/scripts/summarize_cutadapt.py -i processed_${infile.simpleName}.tsv -o ./primerpairs_${infile.simpleName}.tsv

}

