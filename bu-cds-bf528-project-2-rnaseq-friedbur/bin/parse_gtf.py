#!/usr/bin/env python
import argparse

parser = argparse.ArgumentParser(description='Map Ensembl gene IDs to gene names ')
parser.add_argument('-i', dest='input', help='GTF file as input', required=True)
parser.add_argument('-o', dest='output', help='Name of output txt file containing gene IDs/gene names', required=True)
args = parser.parse_args()

f = open(args.input, "r")
out = open(args.output, "w")

for x in f:
    if x.startswith("#"):
        continue
    line = x.split('\t')
    if line[2] =="gene":
        answer = line[8]
        info = answer
        split = info.split('"')
        gene_id = split[1]
        gene_name = split[5]

        out.write(gene_id + '\t' + gene_name + '\n')

f.close()
out.close()



