mummer4 4.0.1-r2

Purpose:
  Run the MUMmer4 command-line suite for whole-genome nucleotide or translated
  alignments, delta filtering, reports, dnadiff summaries, and file dotplots.

Usage:
  taf-mummer4 -- -p sample ref.fa qry.fa
  taf-mummer4 nucmer -p sample ref.fa qry.fa
  taf-mummer4 promer -p translated ref.fa qry.fa
  taf-mummer4 dnadiff -p comparison ref.fa qry.fa
  taf-mummer4 mummerplot -p plot -t png sample.delta

Default command:
  nucmer

  Use "taf-mummer4 -- ..." for option-leading nucmer arguments. In scripts,
  "taf-mummer4 nucmer ..." is usually clearer. A non-option packaged command
  name selects that command through TAFFISH command mode.

Common tasks:
  Filter a delta file:
      taf-mummer4 delta-filter -m sample.delta > sample.filtered.delta

  Write a coordinate table:
      taf-mummer4 show-coords -T -H sample.filtered.delta > sample.coords.tsv

  Write an SNP report:
      taf-mummer4 show-snps -T -H sample.delta > sample.snps.tsv

  Generate a PNG dotplot:
      taf-mummer4 mummerplot -p sample_plot -t png sample.delta

Inputs:
  ref.fa and qry.fa    FASTA inputs for nucmer, promer, and dnadiff
  *.delta              nucmer/promer output for delta-filter and show tools

Key outputs:
  PREFIX.delta         nucmer or promer alignments
  stdout               delta-filter and show-* text or tabular output
  PREFIX.report        main dnadiff comparison summary
  PREFIX.gp / .png     mummerplot script and rendered file plot

Backend selection:
  Docker:
      TAFFISH_CONTAINER_BACKEND=docker taf-mummer4 nucmer -p sample ref.fa qry.fa
  Podman:
      TAFFISH_CONTAINER_BACKEND=podman taf-mummer4 nucmer -p sample ref.fa qry.fa
  Apptainer:
      TAFFISH_CONTAINER_BACKEND=apptainer taf-mummer4 nucmer -p sample ref.fa qry.fa

  The CLI is the same on all three backends. Write outputs under the current
  writable working directory. No database/model mount, GPU, device, network,
  port, or custom runtime argument is required.

Immediate notes:
  Use a file terminal such as "-t png" or "-t svg" with mummerplot. This app
  includes gnuplot-nox and does not provide an interactive X11 session.

  If mummerplot from 4.0.1-r1 exits 129 after creating a plot under Apptainer,
  use r2; r2 prevents the non-X11 path from signaling container PID 1.

  Large genomes can require substantial CPU, memory, and temporary disk. The
  smoke-test settings are packaging checks, not scientific defaults.

Packaged command help:
  taf-mummer4 -- --help
  taf-mummer4 nucmer --help
  taf-mummer4 dnadiff -h
  taf-mummer4 mummerplot -h

More help:
  https://github.com/mummer4/mummer#readme
  https://github.com/taffish/mummer4

Wrapper options:
  taf-mummer4 --help       Show this TAFFISH help.
  taf-mummer4 --version    Show the TAFFISH wrapper version.
  taf-mummer4 --compile    Print the generated wrapper shell.
  taf-mummer4 -- ARGS      Pass option-leading ARGS to default nucmer.
