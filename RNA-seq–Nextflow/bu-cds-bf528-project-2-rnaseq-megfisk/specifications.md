> **Note:** Sections marked **Instructions:** are scaffolding to guide you. Delete every
> instruction block (and the Example Table) once you've filled in the section, so the final
> document contains only your specifications.

# Provided Diagram

```mermaid
flowchart TD
    samplesheet[/"Samplesheet (CSV)<br/>paired-end FASTQ reads"/]
    genome[/"Reference genome FASTA"/]
    gtf[/"GTF annotation"/]

    samplesheet --> fastqc["FASTQC"]
    genome --> index["STAR genomeGenerate"]
    gtf --> index
    samplesheet --> align["STAR align"]
    index --> align
    align -->|BAM| verse["VERSE"]
    gtf --> verse
    verse --> concat["Concatenate VERSE counts"]
    gtf --> parse["Parse GTF<br/>(gene IDs → gene names)"]

    fastqc --> multiqc["MultiQC"]
    align -->|logs| multiqc

    multiqc --> multiqc_out[("MultiQC report")]
    concat --> counts_out[("Counts matrix")]
    parse --> map_out[("Gene ID / name mapping")]
```


# Objective

A nextflow pipeline that takes paired-end FASTQ reads and aligns them to a human 
reference genome to create a single counts matrix made of all of the gene level counts. A GTF annotation will be parsed to obtain the gene ids and names for each identified gene in the counts matrix.
The human reference genome will be crafted using mapped ensembl id reads and the genome
index is created using STAR. FASTQC will be used to perform basic quality control
on the sequencing reads and MultiQC will be used to generate a report of the quality
metrics for both the sequences and the alignments. 

# Inputs

 We are using a samplesheet csv that contains columns with the name and two short paired-end FASTQ reads. 

# Outputs

Per Sample:
- FASTQC for paired-end reads
- STAR alignment with human reference genome
- Gene level count using VERSE


Per pipeline run:
- MultiQC Report
- Gene counts matrix
- Gene ID / name mapping

# Pipeline Steps

## Pipeline Table

| Step | Input type | Depends on |
|---|---|---|
| Download reference genome FASTA | Accession ID | - |
| Quality control (FASTQC) on samplesheet reads | Samplesheet csv | - |
| Create gene ID/ name mapping | GTF annotation| -|
| Generate STAR reference genome | Reference FASTA and GTF annotation | Download reference genome |
| STAR alignment of reads to reference genome |Samplesheet csv and STAR reference genome | Generate STAR reference genome |
| Generate MultiQC report | FASTQC and STAR alignment logs | Quality control and STAR alignment |
| Generate gene level counts for each sample using VERSE | STAR Alignment and GTF annotation | STAR alignment |
| Create gene level counts matrix  | VERSE gene level counts | VERSE |

# Development Workflow

Every process defines a `stub:` run that produces placeholder output files. All of
the stub runs should use the name from the CSV to identify outputs by their species
of origin.

# Environment and Reproducibility
For this project, we are switching over to using Docker containers through Singularity.

| Tool | Env file | Version |
|---|---|---|
| fastqc | ghcr.io/bu-cds-bf528/fastqc:latest | 0.12.1 |
| star | ghcr.io/bu-cds-bf528/star:latest | 2.7.11b |
| multiqc | ghcr.io/bu-cds-bf528/multiqc:latest | 1.33 |
| verse | ghcr.io/bu-cds-bf528/verse:latest | 0.1.5 |
| pandas | ghcr.io/bu-cds-bf528/pandas:latest| 3.0.1 |
| biopython| ghcr.io/bu-cds-bf528/biopython:latest | 1.86 |


# Resource Requirements

| CPUs | RAM | Label | Process |
|---|---|---|---|
| 4 | 2G | low | PARSE_GTF |
| 16 | 35G | high | STAR_ALIGN |
| 16 | 35G | high | STAR_INDEX |
| 8 | 5G | medium | VERSE |
| 4 | 5G | low |CONCAT_CTS|
| 4 | 5G | low | FASTQC |
| 4 | 5G | low | MULTIQC

# Success Criteria

The stub-run correctly produces named placeholder outputs for each row in the original CSV.

# Out of Scope


# Validation Table

For differential expression, include the model design used in DESeq2 in place of the parameter
justification.

| Step | Parameter justification | Confidence | Validation |
|---|---|---|---|
| Sequencing quality control | Default FastQC parameters; adapter trimming skipped since STAR soft-clips at alignment | High | Per-base quality >Q30 across all cycles |
| Genome indexing | --sjdbGTFfile at index time so the splice-junction database is built in, making alignment splice-aware. --sjdbOverhang = readLength − 1 per the STAR manual | High | Index directory contains SA, SAindex, Genome, chrName.txt, sjdbList.out.tab, exonInfo.tab. sjdbList.out.tab must be non-empty |
| Alignment | Default STAR parameters, appropriate for 100bp paired-end reads | Medium | 88-92% uniquely-mapped across samples |
| Quantification | Standard parameters | Medium | Reads have high alignment scores |
| Counts concatenation |Join all per-sample VERSE outputs on gene_id| Medium | each column's sum equals that sample's "assigned" total in its VERSE summary  |
| GTF parsing |Parse only $3 == "gene" rows so you get one row per gene; Key on gene_id, not gene_name| Medium  | Row count must equal awk '$3=="gene"' annotation.gtf | wc -l. Assert gene_id is unique. Count empty/missing gene_name |
| QC aggregation & reporting | Default parameters |High| MultiQC report has two reads for each of its three control and experimental samples, as well as alignments for all 6 |
| Differential Expression | Model design: ~ condition | Medium |Confirm gene is the first column of counts_matrix |
