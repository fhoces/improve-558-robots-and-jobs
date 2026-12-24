# Robots and Jobs: the aggregate effects in open code

R code for the two estimates of Table 7 and for the model step that turns them into the effects in the abstract of "Robots and Jobs: Evidence from US Labor Markets" (Acemoglu and Restrepo, Journal of Political Economy, 2020). It is not the authors' work. The estimates equal the printed ones. The pair of aggregate effects does not match under the rule fixed in advance: wages -0.43 against -0.42 percent, employment -0.22 against -0.2 points. The full account is in [IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

R 4.4 with haven and fixest. Put five files of the authors' package in `inputs/` (names and checksums in `inputs/SOURCES.txt`, address in section 7 of the report), then:

```
mkdir -p out
Rscript code/01_table7.R inputs out
Rscript code/02_aggregate.R out test
Rscript code/03_after_the_fact.R out test > out/after_the_fact.txt
Rscript test/closed_forms.R
```
