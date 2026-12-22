#!/usr/bin/env python3

# Name: 1_format_input.py
# Date: 261207
# Affiliation: DGS AVS Aargau
# Author: David Schaer
# Purpose: Format input data, capturing multiple import formats as entry point to condor pipeline

import os
import argparse
import re
import subprocess
import shutil


script_dir = os.path.dirname(os.path.abspath(__file__))

############################### Arguments #############################

parser = argparse.ArgumentParser()
parser.add_argument("-i","--indir",type=str,required = True)
parser.add_argument("-o","--outdir",type=str,required = True)
args = parser.parse_args()


if not os.path.exists(args.indir):
    print(f"--ERROR: Provided data input directory does not exist: {args.indir}")
    sys.exit()

dirlist = os.scandir(args.indir)
if not dirlist:
    print(f"--ERROR: The provided input dir is empty: {args.indir}")
    sys.exit()


def get_bc_name(p):
    bc = os.path.basename(p)
    bc = bc if os.path.isdir(p) else os.path.splitext(bc)[0]
    return(bc)


def operate(bc_list):
    # Detect if .fastq, .fastq.gz or /x0.fastq.gz...x100.fastq.gz
    for i in bc_list:
        i = os.path.join(args.indir,i)
        print(f"Handling: {os.path.basename(i)}")
        bc = get_bc_name(i)
        
        if i.endswith(".fastq"):
            newziploc = os.path.join(args.outdir,os.path.basename(i))
            shutil.copy(i,newziploc)
            subprocess.run(["gzip",newziploc])

        elif i.endswith(".fastq.gz"):
            newziploc = os.path.join(args.outdir,os.path.basename(i))
            shutil.copy(i,newziploc)

        elif os.path.isdir(i):
            bc_dirlist = [i.path for i in os.scandir(i)]
            bc_dirlist = [i for i in bc_dirlist if not i.endswith("Identifier")] # Remove BS identifier files
            newloc = os.path.join(args.outdir,f"{bc}.fastq.gz")
            with open(newloc,"wb") as dest: 
                subprocess.run(["cat",*map(str,bc_dirlist)],stdout=dest) # Unpackdirlist so can be interpreted correctly in subprocess
        else:
            print(f"--ERROR: Unexpected format: {i}")


def gen_bc_list():
    bcl_do = None
    bcl_dont = None

    bc_list = [os.path.basename(i.path) for i in os.scandir(args.indir)]
    bc_list = [re.sub(".fastq.gz","",i) for i in bc_list]
    bc_list = sorted(bc_list) # Sort alphabetically
    # Custom barcode selection
    if bcl_do is not None:
        bc_list = [i for i in bc_list if i in bcl_do]
    if bcl_dont is not None:
        bc_list = [i for i in bc_list if i not in bcl_do]
    
    return(bc_list)

def main():
    bc_list = gen_bc_list()
    operate(bc_list)

if __name__ == "__main__":
    main()
