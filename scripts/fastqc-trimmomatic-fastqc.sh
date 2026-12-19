#!/bin/bash

THREADS=8
SRRS=(SRR23759442 SRR23759437 SRR23759435 SRR23759431 SRR23759434 SRR23759424)
ADAPTERS="$CONDA_PREFIX/share/trimmomatic/adapters/TruSeq3-PE.fa"

mkdir -p fastqc_przed

fastqc -o fastqc_przed -t "$THREADS" raw_fastq/*.fastq.gz
multiqc fastqc_przed -o fastqc_przed/multiqc_przed



mkdir -p trimmed

for srr in "${SRRS[@]}"; do
  trimmomatic PE -threads "$THREADS" -phred33 \
    raw_fastq/${srr}_1.fastq.gz raw_fastq/${srr}_2.fastq.gz \
    trimmed/${srr}_1_paired.fastq.gz trimmed/${srr}_1_unpaired.fastq.gz \
    trimmed/${srr}_2_paired.fastq.gz trimmed/${srr}_2_unpaired.fastq.gz \
    ILLUMINACLIP:${ADAPTERS}:2:30:10 SLIDINGWINDOW:4:20 MINLEN:60

  rm -f trimmed/${srr}_*_unpaired.fastq.gz
done


mkdir -p fastqc_trimmed
fastqc -o fastqc_trimmed -t "$THREADS" trimmed/*_paired.fastq.gz
multiqc fastqc_trimmed -o fastqc_trimmed/multiqc_po
