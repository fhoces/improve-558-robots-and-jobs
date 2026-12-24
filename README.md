# Improvement of "Robots and Jobs: Evidence from US Labor Markets" (Acemoglu and Restrepo)

Journal of Political Economy 128(6), 2020.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy: a translation into R of the authors' Stata script for Table 7, and new code, written from the online appendix, for the aggregate effects in the abstract. The estimates equal the printed ones. The aggregate effect on employment does not match under the rule fixed in advance (-0.22 against -0.2 points; wages -0.43 against -0.42 percent). Everything is in `improved/`. It holds none of the authors' files and no data.

## Where to get the original materials

- **The paper**: https://doi.org/10.1086/705716, with its online appendix.
- **The authors' replication package** (Stata code and processed data, free, without a sign-in): on the first author's data page, https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive. Five files of its folder `clean_data` are needed. Their names and checksums are in `improved/inputs/SOURCES.txt`.
- **Robot counts** (raw data, not needed here): sold by the International Federation of Robotics.

## Running

R 4.4 with haven and fixest. From `improved/`, with the five files in `inputs/`:

    Rscript code/01_table7.R inputs out                                    # Table 7
    Rscript code/02_aggregate.R out test                                   # the aggregate effects, the wrong versions, Table A34
    Rscript code/03_after_the_fact.R out test > out/after_the_fact.txt     # readings that do not count
    Rscript test/closed_forms.R                                            # the equations against the printed closed forms
