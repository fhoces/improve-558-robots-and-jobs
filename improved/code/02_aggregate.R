# Aggregate effects from our own estimates, the wrong versions, the side checks and Table A34.
# Usage: Rscript code/02_aggregate.R <output folder of 01_table7.R> <folder with the printed tables>
a <- commandArgs(TRUE); out <- a[1]; prt <- a[2]
source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))), "model.R"))
t7 <- read.csv(file.path(out, "table7.csv")); br <- read.csv(file.path(out, "base_ratio.csv")); base <- br$weighted
est <- function(p, k, m = "IV", w = TRUE) t7$coef[t7$panel == p & t7$column == k & t7$method == m & t7$weights == w]
E3 <- est("A", 3); W6 <- est("A", 6); P <- PRINTED
rows <- list()
add <- function(id, what, r) rows[[length(rows) + 1]] <<- data.frame(id = id, what = what, t(r))
f <- robots_model
add("MAIN", "own estimates, fixed choices", f(E3, W6, base))
add("DIAG", "printed estimates -0.39 and -0.77", f(-0.39, -0.77, base))
add("V1", "base 39 (0.39 points is a 1 percent decline)", f(E3, W6, 39))
add("V2", "psi solved with epsilon, (A47) and (A48)", f(E3, W6, base, joint = TRUE))
add("V3", "tradable share 0.18", f(E3, W6, base, modifyList(P, list(rho = 0.18))))
add("V4", "tradable share with the labor share in tasks", f(E3, W6, base, modifyList(P, list(rho = with(P, alpha * sL * phi / (1 - phi + alpha * sL * phi))))))
add("V5", "0.619 robots per thousand people", f(E3, W6, base, robots_per_1000_people = 0.0039 * 120000 / 756000 * 1000))
add("C", "panel C, own estimates", f(est("C", 3), est("C", 6), base))
add("C39", "panel C, base 39", f(est("C", 3), est("C", 6), 39))
add("W1", "labor share in tasks of 1", f(E3, W6, base, modifyList(P, list(sL = 1 - 1e-9))))
loc <- f(E3, W6, base); w2 <- loc; w2[] <- NA; w2["dlnL"] <- 100 * E3 / base; w2["dlnW"] <- W6; w2["epop"] <- E3
w2["workers"] <- -E3 / 0.06; w2["jobs"] <- 120000 * w2["workers"]
add("W2", "local effects as aggregate ones", w2)
add("W3", "columns 1 and 4", f(est("A", 1), est("A", 4), base))
add("W4", "columns 2 and 5", f(est("A", 2), est("A", 5), base))
add("W5", "panel C, columns 3 and 6", f(est("C", 3), est("C", 6), base))
add("W6", "panel D, columns 3 and 6", f(est("D", 3), est("D", 6), base))
add("W7", "ordinary least squares", f(est("A", 3, "OLS"), est("A", 6, "OLS"), base))
add("W8", "no regression weights", f(est("A", 3, w = FALSE), est("A", 6, w = FALSE), base))
add("W9", "points fed as percent", f(E3, W6, 100, base_out = base))
add("W10", "unweighted base", f(E3, W6, br$unweighted))
add("W11", "gammaM/gammaL of 1", f(E3, W6, base, modifyList(P, list(gamma = 1))))
add("W12", "lambda of 1", f(E3, W6, base, modifyList(P, list(lambda = 1))))
add("W13", "psi of 0", f(E3, W6, base, modifyList(P, list(psi = 0))))
add("W14", "pi0 of 0.5", f(E3, W6, base, modifyList(P, list(pi0 = 0.5))))
w15 <- w2; w15[] <- 0; add("W15", "no effect", w15)
R <- do.call(rbind, rows)
band <- function(x, t) !is.na(x) & abs(x / t - 1) <= 0.04 & sign(x) == sign(t)
R$band <- band(R$epop, -0.2) & band(R$dlnW, -0.42)
R$rounds <- !is.na(R$epop) & round(R$epop, 1) == -0.2 & round(R$dlnW, 2) == -0.42
R$tight <- !is.na(R$workers) & round(R$workers, 1) == 3.3 & round(R$jobs, -5) == 4e5
write.csv(R, file.path(out, "aggregate.csv"), row.names = FALSE)
options(width = 220); print(cbind(R[, 1:2], signif(R[, 3:14], 5), R[, 15:17]))

# Table A34, 48 cells of four numbers
A <- read.csv(file.path(prt, "printed_table_a34.csv"))
grid <- function(bL, bW, base, joint, recompute) {
  t(sapply(seq_len(nrow(A)), function(i) {
    p <- P; if (A$row[i] != "base") p[[A$row[i]]] <- A$value[i]; p$pi0 <- A$pi0[i]; p$gamma <- A$gamma[i]
    if (recompute) { o <- 1 / (0.004 * p$gamma) / (1 - p$pi0); p$sL <- o / (o + 1) }
    robots_model(bL, bW, base, p, joint && A$row[i] != "psi")[c("eta", "eps", "dlnL", "dlnW")] }))
}
G <- list(`fixed choices` = grid(E3, W6, base, FALSE, FALSE), `labor share recomputed` = grid(E3, W6, base, FALSE, TRUE),
          `base 39` = grid(E3, W6, 39, FALSE, FALSE), `base 39, labor share recomputed` = grid(E3, W6, 39, FALSE, TRUE),
          `base 39, psi solved` = grid(E3, W6, 39, TRUE, FALSE))
S <- do.call(rbind, lapply(names(G), function(n) { g <- G[[n]]; pr <- as.matrix(A[, c("eta", "eps", "dlnL", "dlnW")])
  data.frame(reading = n, t(colSums(abs(g - pr) <= 0.00501, na.rm = TRUE)), missing = sum(is.na(g[, 1])),
             t(setNames(apply(abs(g - pr), 2, max, na.rm = TRUE), paste0("maxgap_", colnames(pr))))) }))
write.csv(S, file.path(out, "table_a34_summary.csv"), row.names = FALSE); print(S, digits = 3)
write.csv(cbind(A, setNames(as.data.frame(G[[1]]), paste0("our_", colnames(G[[1]]))), setNames(as.data.frame(G[[3]]), paste0("base39_", colnames(G[[3]])))),
          file.path(out, "table_a34.csv"), row.names = FALSE)
# Table 7 against print
q <- merge(read.csv(file.path(prt, "printed_table7.csv")), t7[t7$method == "IV" & t7$weights, ], by = c("panel", "column"), suffixes = c("_printed", ""))
q$coef_same <- round(q$coef, 3) == q$coef_printed; q$se_same <- round(q$se, 3) == q$se_printed; q$N_same <- q$N == q$N_printed
q$fs_same <- round(q$first_stage, 2) == q$first_stage_printed; q$F_same <- abs(q$F - q$F_printed) <= 0.0051
write.csv(q, file.path(out, "table7_check.csv"), row.names = FALSE); print(colSums(q[, grep("_same", names(q))]))
