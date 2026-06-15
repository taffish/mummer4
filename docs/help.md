mummer4 4.0.1-r1

MUMmer4 packaged for TAFFISH. MUMmer4 provides fast whole-genome
nucleotide and translated alignments plus delta filtering, coordinate/SNP
reports, dnadiff summaries, and gnuplot-based dotplots.

Usage:
  taf-mummer4 --help
  taf-mummer4 --version
  taf-mummer4 -- -p sample ref.fa qry.fa
  taf-mummer4 nucmer -p sample ref.fa qry.fa
  taf-mummer4 promer -p translated ref.fa qry.fa
  taf-mummer4 dnadiff -p comparison ref.fa qry.fa
  taf-mummer4 delta-filter -m sample.delta > sample.filtered.delta
  taf-mummer4 show-coords -T -H sample.filtered.delta > sample.coords.tsv
  taf-mummer4 mummerplot -p sample_plot -t png sample.delta

Wrapper options:
  -h, --help       Show this TAFFISH help text
  -v, --version    Show TAFFISH package version
  --compile        Print generated shell code instead of running
  --               Stop wrapper option parsing for option-leading nucmer args

Default upstream command:
  nucmer

Command mode:
  TAFFISH command mode is enabled. If the first argument is a non-option
  executable name, it is run inside the same MUMmer4 container environment:

      taf-mummer4 promer -p translated ref.fa qry.fa
      taf-mummer4 show-snps -T -H sample.delta > sample.snps.tsv
      taf-mummer4 mummerplot -p plot -t png sample.delta

  Because nucmer options start with "-", use "taf-mummer4 -- ..." for
  default-command option-leading calls, or use the explicit
  "taf-mummer4 nucmer ..." form in scripts.

Common workflows:
  Nucleotide whole-genome alignment:
      taf-mummer4 nucmer -p sample ref.fa qry.fa

  Filter alignments and write coordinate table:
      taf-mummer4 delta-filter -m sample.delta > sample.filtered.delta
      taf-mummer4 show-coords -T -H sample.filtered.delta > sample.coords.tsv

  Pairwise assembly/genome comparison summary:
      taf-mummer4 dnadiff -p comparison ref.fa qry.fa

  Dotplot from a delta file:
      taf-mummer4 mummerplot -p sample_plot -t png sample.delta

Packaged commands:
  nucmer          nucleotide alignment; default command
  promer          translated DNA alignment wrapper
  dnadiff         pairwise comparison summary wrapper
  mummer          lower-level exact match finder
  delta-filter    filter nucmer/promer delta alignments
  show-coords     tabular coordinate reports from delta files
  show-snps       SNP/substitution reports from delta files
  show-diff       breakpoint/difference summaries
  show-aligns     readable alignments from delta files
  show-tiling     query-to-reference tiling summaries
  mummerplot      gnuplot-based dotplot helper

Inputs and outputs:
  Inputs are FASTA files for nucmer/promer/dnadiff and .delta files for
  delta/show/mummerplot commands. nucmer and promer write PREFIX.delta;
  delta-filter writes to stdout; show-* commands write text/table reports;
  dnadiff writes a report bundle; mummerplot writes .gp/data files and,
  with a file terminal such as "-t png", a plot image.

Platform:
  Native container builds are requested for linux/amd64 and linux/arm64.
  No external database, GPU device, or network access is required at run time.
  The image includes perl, sed, gawk, bash/sh, and gnuplot for the installed
  upstream scripts.

Boundaries:
  This app packages the installed MUMmer4 command-line suite. It does not
  download genomes, run read mapping or assembly, choose scientific alignment
  parameters, or provide an interactive X11 plotting session.

License:
  TAFFISH app packaging: Apache-2.0.
  Upstream MUMmer4: Artistic-2.0.

Citation:
  Marcais et al. 2018. MUMmer4: A fast and versatile genome alignment system.
  DOI: 10.1371/journal.pcbi.1005944
