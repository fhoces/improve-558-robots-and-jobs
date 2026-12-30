# Improvement report: Robots and Jobs

| | |
|---|---|
| Study | Robots and Jobs: Evidence from US Labor Markets |
| Authors | Daron Acemoglu and Pascual Restrepo, 2020 |
| Version used | Journal of Political Economy 128(6), 2020 (https://doi.org/10.1086/705716), with the online appendix as printed in the authors' version of 29 May 2019 (pages below are of that version) |
| Census score before | 3 of 6: licensed software: needs Stata |
| Census score after | 4 of 6: the whole calculation runs from the authors' processed data and does not give the printed employment effect under the rule fixed in advance; marks "code translated to R", "our code for the last step", "eight parameters as printed", "from processed data" |
| Date | 23 December 2026 |
| Done by | Claude Opus 5.6, with a second check by another agent of the same model, under the census project's improvement protocol |
| Cost | 4.32 dollars at API list prices: 2.23 for the searches, the code and its checks and 2.09 for the second check and this repository |

## 1. Summary
The authors' code needs licensed software and stops one step before the numbers of the abstract: one more robot per thousand workers lowers the national employment-to-population ratio by 0.2 percentage points and wages by 0.42 percent. This improvement adds a translation into R of the estimates behind those numbers, which gives all of the printed table, and new code for the last step, written from the online appendix. Under the rule fixed before the run the pair is a miss: wages -0.43 percent, employment -0.22 points. The estimates equal the printed ones. What stays open is one conversion that the paper does not state, between percentage points and percent.

## 2. What the authors published
A package on the first author's data page: Stata code for all tables and figures but two appendix tables (A1 and A34), no code for the aggregate effects, and processed data. The raw data are not in it, nor the code that builds the processed data. The formulas of the last step are in the online appendix (Propositions A6 and A7, section A3, Table A34). The places searched on 18 November 2026 (GitHub, OSF, Harvard Dataverse, Zenodo) held nothing more from the authors. The journal's page refused the script. No new search was made for this improvement.

## 3. What was improved
1. **The estimates** (`code/01_table7.R`). A translation of the authors' script for Table 7: all five panels and six columns. The two that matter are the effects on local employment (-0.388 points) and on local wages (-0.768 percent).
2. **The last step** (`code/model.R`, `code/02_aggregate.R`). New code. It finds the two model parameters that return the local effects (eta, the inverse elasticity of robot supply, and epsilon, the inverse elasticity of labor supply), and then solves the national equations. It runs the general equations, with a labor share in tasks of 0.9916, the value in the article (page 27, footnote 28).
3. **Table A34**, the authors' 48 variations of the parameters, from the same code.

## 4. How it was checked
Every choice and the match rule were fixed before any estimate was run (`out/choices.tsv`, `out/match_rule.txt`, `out/frozen_at.txt`).

**Main output: a miss.** The rule: each effect within 4 percent of print, and 3.3 workers per robot and 400,000 jobs as well. At the single digit of the abstract, -0.222 is also -0.2. The rule asks for more, because one digit covers anything from 0.15 to 0.25, and the paper prints the finer figures of 3.3 workers and 400,000 jobs.

| | Printed | This code | |
|---|---|---|---|
| Wages, percent | -0.42 | -0.427 | within 4 percent |
| Employment-to-population ratio, points | -0.2 | -0.222 | 11 percent off: miss |
| Workers per robot | 3.3 | 3.7 | miss |
| Jobs | 400,000 | 444,700 | miss |

None of the 15 wrong versions named in advance passes the 4 percent band for both effects. Our own result does not pass it either, so this does not speak for our result. Four of them differ little from it and are close readings more than errors: a labor share in tasks of 1 (-0.222 points), columns 2 and 5 of Table 7 (-0.215), no income effect (-0.218) and the unweighted ratio of 1990 (-0.227).

**The estimates: passed.** All 30 coefficients of Table 7 equal the printed ones to three decimals, and so do the 30 standard errors, observation counts, first-stage coefficients and F statistics, to the digits printed.

**The model equations: passed.** In the special case with a labor share of 1, both systems of equations equal the closed forms of Propositions A6 and A7, for 12 random parameter sets (`test/closed_forms.R`, with its three points of reading at the top). The second check solved the model again with separate code, written before this code was opened: -0.427 percent and -0.222 points.

**The conversion that stays open.** The estimate is in percentage points and the model works in percent, so the code needs the level of the employment-to-population ratio, once to enter the model and once to turn its answer back into points. The paper does not say which level it uses in either direction. The value fixed in advance is the 1990 private ratio in the authors' own data, weighted by population, 35.26 percent. With it a fall of 0.39 points is 1.10 percent, eta is 0.82 and epsilon 0.15, against the printed 0.79 and 0.17.

What the paper prints about that level:
- Table A9 (page A-30) gives the ratio of 1990 as 0.35, which agrees with 35.26 percent. It is a table of averages and does not mention the conversion.
- The text (page 26) calls 0.39 points "roughly" 1 percent. That fits 35 percent and 39 percent alike.
- Footnote 26 takes one robot per thousand workers as 0.6 robots per thousand people. That implies 0.6 workers per person, far above the private ratio of 0.35, and serves the count of workers per robot.
- The results themselves: a ratio near 39 on the way in returns the printed eta and epsilon. This reading was named in advance. It gives wages of -0.42 and 177 of the 192 numbers of Table A34 to the printed digit (the others are off by less than 0.007). But with 39 in both directions the employment effect is -0.219 points and 3.7 workers: also a miss.
- One ratio in both directions does not reach 3.3 workers per robot anywhere from 30 to 60 percent: the result goes from 3.8 to 3.4 (`out/after_the_fact.txt`, part D).

*After the fact, and not counted.* It was tried once the result was known, and it is arithmetic on our side, not a finding about what the authors did. With 39 percent on the way in and 35.26 on the way out, the code gives -0.198 points, 3.30 workers per robot and 396,000 jobs. The same pair of ratios does not return the printed numbers for 1990 to 2014: epsilon is 0.42 against 0.39 and employment -0.137 points against -0.15.

**Side numbers.**

| | Printed | This code |
|---|---|---|
| Productivity of the tradable sector, percent | 0.33 | 0.33 |
| Robot use, percent | 136 | 136 |
| Capital gain, percent (here: income other than wages) | 1.87 | 1.85 |
| 1990 to 2014: employment, points | -0.15 | -0.15 |
| 1990 to 2014: wages, percent | -0.67 | -0.67 |
| 1990 to 2014: eta, epsilon | 1 and 0.39 | 1.04 and 0.37 |
| 1990 to 2014: jobs, with 180,000 robots | 420,000 | 457,400 |

The share of the local fall in labor demand that comes from nontradables (about two thirds in the article, page 28) was not computed: we found no formula for it.

## 5. What it does not do
- It does not start from raw data. The robot counts are sold by the International Federation of Robotics, and the code that builds the processed data is not published.
- It does not show an error in the paper. It leaves open which conversion stands behind the printed employment effect.
- It does not judge the model or the eight parameter values.
- It leaves out the alternative standard errors (Table A30) and every other table.

## 6. Choices the paper does not state
The full list, with the other readings, is in `out/choices.tsv`.
- The level of the employment-to-population ratio: 35.26 percent, in both directions. No other choice has as much weight in the comparison with print. The list of choices says that the paper names no base; that holds for the conversion, but Table A9 prints the level, 0.35, which the first build had not noted. The choice was not made blind: arithmetic by hand on the printed numbers had suggested that it fits the printed 0.2 (`out/frozen_at.txt`).
- The income parameter psi: 0.02 as printed. Solved together with epsilon, as the appendix describes, it is 0.017 and employment is -0.222 again.
- The employment share of the tradable sector: 0.1826, from the printed formula. With the rounded 0.18 employment is -0.221.
- Workers per robot: with 0.6 robots per thousand people, as the paper's footnote does. The number of jobs in the same footnote implies 0.619, which gives 3.6.

## 7. How to get the data
The replication files are on the first author's data page (https://economics.mit.edu/people/faculty/daron-acemoglu/data-archive), free and without a sign-in. Five files of its `clean_data` folder are needed: `outcomes_longdif_czone.dta`, `outcomes_longdif_group.dta`, `czones_exposure_longdif.dta`, `covariates_1990.dta`, `covariates_2000.dta`. Their checksums are in `inputs/SOURCES.txt`. This repository holds no data.

## 8. How to run it
R 4.4 with the packages haven (2.5.4) and fixest (0.14.0). From the folder `improved/`, with the five files in `inputs/`. About 15 seconds in all.

```
Rscript code/01_table7.R inputs out
Rscript code/02_aggregate.R out test
Rscript code/03_after_the_fact.R out test > out/after_the_fact.txt
Rscript test/closed_forms.R
```

## 9. Files
Nothing of the authors is included. In `improved/`: `code/`, the programs; `test/`, the check of the equations and the printed values of Tables 7 and A34; `out/`, the rule, the choices and the results; `inputs/SOURCES.txt`, the names and checksums of the data files.
- `out/aggregate.csv`: the main result (row MAIN), the other readings, the wrong versions.
- `out/table7_check.csv` and `out/table_a34_summary.csv`: the comparisons with print.
- `out/after_the_fact.txt`: the readings tried once the result was known. They do not count.
- `out/after_results.txt`: what was changed or added after the first result, and at the second check.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 4 of 6, does not change.
