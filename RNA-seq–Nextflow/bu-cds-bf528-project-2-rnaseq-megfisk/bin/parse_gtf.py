#!/usr/bin/env python

import sys

def parse_gtf(input_path, output_path):
    """Parse a GTF file and write gene_id and gene_name pairs."""
    with open(input_path, "r") as infile, open(output_path, "w") as outfile:
        for line in infile:
            if line.startswith("#"):
                continue

            fields = line.rstrip("\n").split("\t")
            if len(fields) < 9 or fields[2] != "gene":
                continue

            attributes = {}

            for item in fields[8].split(";"):
                item = item.strip()
                if not item:
                    continue

                parts = item.split(None, 1)
                if len(parts) != 2:
                    continue

                key, value = parts
                attributes[key] = value.strip('"')

            gene_id = attributes.get("gene_id")
            gene_name = attributes.get("gene_name")

            if gene_id and gene_name:
                outfile.write(f"{gene_id}\t{gene_name}\n")
if __name__ == "__main__":
    parse_gtf(sys.argv[1], sys.argv[2])