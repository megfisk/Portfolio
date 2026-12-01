#!/usr/bin/env python

import pandas as pd
import argparse
import os

def sample_name(path):
    return os.path.basename(path).removesuffix(".exon.txt")

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("-i", "--input", nargs = "+",
    required=True, help="VERSE .exon.txt files")
    parser.add_argument("-o", "--output", required=True,
    help="output counts matrix (TSV)")
    args = parser.parse_args()

    counts = [
        pd.read_csv(f, sep="\t", index_col=0).iloc[:,0].rename(sample_name(f))
        for f in args.input
    ]

    matrix = pd.concat(counts, axis=1).fillna(0).astype(int)
    matrix = matrix.sort_index().reindex(sorted(matrix.columns), axis =1)
    matrix.index.name ="gene"

    matrix.to_csv(args.output, sep="\t")

if __name__ == "__main__":
     main()
