#!/usr/bin/env python
import argparse
import pandas as pd

parser = argparse.ArgumentParser(description='Combine VERSE count files into one counts matrix')
parser.add_argument('-i', dest='input', nargs='+', help='VERSE .exon.txt files as input', required=True)
parser.add_argument('-o', dest='output', help='Name of output counts matrix CSV', required=True)
args = parser.parse_args()

all_counts = []

for x in args.input:
    
    sample_name = x.split('.')[0]

    counts = pd.read_csv(x, sep='\t', index_col=0)

    counts.columns = [sample_name]

    all_counts.append(counts)

matrix = pd.concat(all_counts, axis=1)

matrix.to_csv(args.output)

