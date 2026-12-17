#!/usr/bin/env nextflow

include { INITDATA } from './modules/initdata/module_initdata'
include { HEADERFIX } from './modules/headerfix/module_headerfix'
include { CUTADAPT; CUTADAPTEVAL } from './modules/cutadapt/module_cutadapt'
//include { CUTADAPTSTRICT } from './modules/cutadaptstrict/module_cutadaptstrict'
include { CHOPPER } from './modules/chopper/module_chopper'
include { SAVONT } from './modules/savont/module_savont'
include { BLAST } from './modules/blast/module_blast'


workflow {

    input_ch = Channel.fromPath(params.indir)
    //fastaref_vch = Channel.value(file(params.ref))
    fastaref_vch = Channel.value(params.ref)

    INITDATA(input_ch) // Format data into downstream compatible format
    HEADERFIX(INITDATA.out.flatten()) // Reformat fastq headers
    CUTADAPT(HEADERFIX.out) // Trim Primers
    CHOPPER(CUTADAPT.out.reads) // Filter based on mean-read-quality and length
    CUTADAPTEVAL(CUTADAPT.out.report)
    //SAVONT(CHOPPER.out)
    //BLAST(SAVONT.out,fastaref_vch)

}
