#!/usr/bin/env python3

import os
import argparse
import pandas as pd

# Given cutadapt output file info_file.tsv generate summary which primers paired with with other primer

parser = argparse.ArgumentParser()
parser.add_argument("-i","--infile",type=str,required = True)
parser.add_argument("-o","--outfile",type=str,required = True)
args = parser.parse_args()

if not os.path.exists(args.infile):
    print(f"Input file to CUTADAPTEVAL .py doesnt exist: {args.infile}")


d = pd.read_csv(args.infile,sep="\t",on_bad_lines="skip")
d.columns = ["readid","primer"]
d["primcomb"] = d.groupby("readid")["primer"].transform(lambda x: "-$-".join(x.dropna().astype(str)))
d = d[["readid","primcomb"]]
d = d.drop_duplicates()



d.to_csv(args.outfile,index=False,sep="\t")


# Pseudocode:
# Read file, for every unique readid, concatenate both primers to new column, then drop duplicates to have one primerpair assigned to every individual read




