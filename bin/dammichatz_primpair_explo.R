
library(dplyr)
library(reshape2)
library(ggplot2)
library(plotly)

# Eval cutadapt output
# Maybe close in on fragmentation effect and why


p <- "/home/minion2/ngs/sand/cutadp/testinfo/naming/figlebe.tsv"
p <- "/home/minion2/ngs/sand/cutadp/testinfo/naming/siechkuleg.tsv" # Mit adapter sequence

t <- read.table(p,sep="\t")
colnames(t) <- c("readid","nmismatch","adapterstart","adapterend","primername")

tbl <- table(t$primername)




salimani <- function(x){
  #if(length(x)==1){return("")}
  x <- paste(sort(x),collapse="-$-")
    return(x)
    }

siech <- t |> 
  group_by(readid) |> 
  mutate(sali=salimani(primername))
  


as.data.frame(sort(table(siech$sali),decreasing=T)) |> 
  View()

bruh <- as.data.frame(sort(table(siech$sali),decreasing=T)) 




plot_ly(bruh,y=~Var1,x=~Freq)




# check readlen primpair group ------------------------------------------

head(siech)

unique(siech$sali)

onlymost <- siech |> 
  filter(sali=="Cyt02AP-$-L14735_rev")

u <- "/home/minion2/ngs/sand/cutadp/testinfo/naming/getheaders/sieche.txt"
writeLines(as.character(onlymost$readid),u)














# delta adapter start and end ---------------------------------------------



tt <- t |> 
  mutate(deltastart=adapterend-adapterstart)

table(tt$deltastart)



tt |> 
  filter(deltastart>26) |> 
  View()



plot(density(tt$nmismatch))









# 4 and 5 -----------------------------------------------------------------

#D30 bc 4 and 5

p4 <- "/home/minion2/ngs/condor/res/primerpairs_info_barcode04.tsv"
p5 <- "/home/minion2/ngs/condor/res/primerpairs_info_barcode05.tsv"





t4 <- read.table(p4,sep="\t",header=T)
t5 <- read.table(p5,sep="\t",header=T)


table4 <- as.data.frame(sort(table(t4$primcomb),decreasing=T))
table5 <- as.data.frame(sort(table(t5$primcomb),decreasing=T))

table4 <- table4 |> filter(Freq>80)
table5 <- table5 |> filter(Freq>80)


plot_ly(table4,y=~Var1,x=~Freq) |> layout(title="D30_bc04")
plot_ly(table5,y=~Var1,x=~Freq) |> layout(title="D30_bc05")






# primpair test -----------------------------------------------------------

pp <- "/home/minion2/ngs/sand/cutadp/primpair/test/d30_bc04_primpair.tsv"


primp <- read.table(pp,sep="\t",header=T)

primp_freq <- as.data.frame(sort(table(primp$primcomb),decreasing=T))

primp_freq <- primp_freq |> filter(Freq>100)




partitionplot_mod <- function(metric_path){
  bc_metric <- read.table(metric_path,sep="\t",header=T)
  
  primpair_freq <- as.data.frame(sort(table(bc_metric$primcomb),decreasing=T)) |> filter(Freq>100)
  
  metric_hit <- bc_metric %>% 
    filter(!is.na(sseqid)) %>% 
    filter(sseqid!="DCS_Lambda") |> 
    filter(primcomb %in% primpair_freq$Var1)
  xmax <- max(metric_hit$length)
  xmin <- min(metric_hit$length)
  ymax <- max(metric_hit$meanqual)
  ymin <- min(metric_hit$meanqual)
  uniqhits <- length(unique(metric_hit$primcomb))
  #uniqhits <- length(unique(metric_hit$sseqid))
  p <- plot_ly(metric_hit,x=~length,y=~meanqual,type="scatter",mode="markers",showlegend=T,color=~primcomb, colors = rainbow(uniqhits)) %>%
    layout(xaxis=list(title="Read Length",showgrid=F,showticklabels=T,range=c(xmin,xmax)),
           yaxis=list(title="Average Read Quality",showgrid=F,showticklabels=T,zeroline=T,range=c(ymin,ymax)),title="D30bc04 Colored by Trimmed Primer Pairs for >100n Instances")
  return(p)
}


p <- partitionplot_mod(pp)

p_path <- "/home/minion2/ngs/sand/cutadp/primpair/test/D30bc04_Primpair.html"
saveWidget(p,p_path,selfcontained = T)




# facette per primpair single vs double -----------------------------------

# Split dataset into reads wit single vs two primers cut

pp <- "/home/minion2/ngs/sand/cutadp/primpair/test/d30_bc04_primpair.tsv"
primp <- read.table(pp,sep="\t",header=T)

primp_single <- primp |> 
  filter(!str_detect(primcomb,fixed("-$-")))

primp_double <- primp |> 
  filter(str_detect(primcomb,fixed("-$-")))
  

primp_single |> 
  group_by(primcomb) |> 
  filter(n()>80) |> 
  ungroup() |> 
  ggplot() + 
  geom_point(aes(length,meanqual,col=primcomb)) + 
  facet_wrap(~primcomb) + 
  xlim(200,750)


primp_double |> 
  group_by(primcomb) |> 
  filter(n()>100) |> 
  ungroup() |> 
  ggplot() + 
  geom_point(aes(length,meanqual,col=primcomb)) + 
  facet_wrap(~primcomb) + 
  xlim(250,750)




# subset only double primpair ---------------------------------------------




primp_double <- primp |> 
  mutate(double=str_detect(primcomb,fixed("-$-"))) |> 
  filter(double==T)

writeLines(primp_double$qseqid,"/home/minion2/ngs/sand/cutadp/primpair/onlydoubletrim/headers.txt")



































































