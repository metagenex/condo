

import pandas as pd
import re
import statistics
import math

# 261216
# In direct alignment initiation step, every read is captured with read len and mean read qual. Cutadapt info file information can be appended to this metric file with information about which primer pairs were trimmed from each read



p = r"/home/minion2/ngs/condor/res/primerpairs_info_barcode04.tsv"
p2 = r"/home/minion2/ngs/nantor/workspace/experiments/D30_Wild/0_raw/read_metrics_barcode04.txt"

df = pd.read_csv(p,sep="\t")

df["readid"] = df["readid"].str.split("_").str[0]
df.columns = ["qseqid","primcomb"]

print(df)


metrics = pd.read_csv(p2,sep="\t")

print(metrics)



merged = metrics.merge(df,on="qseqid",how="left")

print(merged)


pout = r"/home/minion2/ngs/sand/cutadp/primpair/test/d30_bc04_primpair.tsv"

merged.to_csv(pout,sep="\t",index=False)



