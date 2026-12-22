
import pandas as pd
import re
import statistics
import math

# Given info_file of cutadapt read in the shizzle to convert it to tsv
# Calculate phread scores
# Fazit: ONT is full of shit. qs:f:[0-9]{1,2} is not equal to quality string information calculated with their formula. is fucking different. wtf is this.

p = "/home/david/ngs/tools/sand/anakin/cutadpt/relevant2.tsv"
#p = "/home/david/ngs/tools/sand/anakin/cutadpt/relevant1.tsv"
pout ="/home/david/ngs/tools/sand/anakin/cutadpt/futzdumm2.tsv"

d = pd.read_csv(p,sep="\t",dtype=str,on_bad_lines="warn")

d.columns = ["q","left","amplikon","right"]


def calc_phred_old(x):
    if pd.isna(x):
        return(x)
    arsch = [ord(char) - 33 for char in x]
    mean = sum(arsch) / len(arsch)
    return mean

def calc_phred(qstring):
    if pd.isna(qstring):
        return(qstring)
    qstr = qstring[60:] if len(qstring) > 60 else qstring
    errors = [10**(-(ord(char) - 33)/10) for char in qstr]
    # Calculate mean error
    mean_error = sum(errors) / len(errors)
    # Convert back to q-score
    mean_qscore = -10 * math.log10(mean_error)
    return mean_qscore

    

def get_q(x):
    pattern = "qs:f:([0-9]*.[0-9]*)_"
    m = re.search(pattern,x)
    return(m.group(1))

d["q"] = d["q"].apply(get_q)
d["entire"] = d["left"] + d["amplikon"] + d["right"]
d["entire"] = d["entire"].apply(calc_phred)
d["left"] = d["left"].apply(calc_phred)
d["amplikon"] = d["amplikon"].apply(calc_phred)
d["right"] = d["right"].apply(calc_phred)

d = d[d["entire"].notna()] # Remove lines where no cut was made cause messes with qs:f vs. manual phredval calc comparison

d.to_csv(pout,sep="\t")

#d["meanleft"] = statistics.mean(d["left"])
#d["meanamplikon"] = statistics.mean(d["amplikon"])
#d["meanright"] = statistics.mean(d["right"])

print(d)

