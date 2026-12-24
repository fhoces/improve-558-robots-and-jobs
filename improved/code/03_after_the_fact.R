# AFTER THE FACT: written once the result of 02_aggregate.R was known. Nothing here counts for the match.
# It asks where the gap between our employment effect and the printed one comes from.
# Usage: Rscript code/03_after_the_fact.R <output folder> <folder with the printed tables>
a <- commandArgs(TRUE); out <- a[1]; prt <- a[2]
source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))), "model.R"))
t7 <- read.csv(file.path(out, "table7.csv")); base <- read.csv(file.path(out, "base_ratio.csv"))$weighted
E3 <- t7$coef[t7$panel == "A" & t7$column == 3][1]; W6 <- t7$coef[t7$panel == "A" & t7$column == 6][1]
A <- read.csv(file.path(prt, "printed_table_a34.csv")); pr <- as.matrix(A[, c("eta", "eps", "dlnL", "dlnW")])
cells <- function(bL, bW, recompute = FALSE) { g <- t(sapply(seq_len(nrow(A)), function(i) { p <- PRINTED
  if (A$row[i] != "base") p[[A$row[i]]] <- A$value[i]; p$pi0 <- A$pi0[i]; p$gamma <- A$gamma[i]
  robots_model(bL, bW, 100, p)[c("eta", "eps", "dlnL", "dlnW")] })); sum(abs(g - pr) <= 0.00501) }
cat("A. Numbers of Table A34 (192) returned, by the local employment effect in percent\n")
s <- expand.grid(local_L = -seq(0.96, 1.12, 0.01), local_W = c(W6, -0.77)); s$base <- 100 * E3 / s$local_L
s$cells <- mapply(cells, s$local_L, s$local_W); print(s, digits = 4); write.csv(s, file.path(out, "after_a34_scan.csv"), row.names = FALSE)
cat("\nB. Two bases: 1 percent on the way in (the text), the 1990 ratio of the authors' file on the way out\n")
r <- rbind(in39_out35.26 = robots_model(E3, W6, 39, base_out = base), in1percent_out35.26 = robots_model(E3, W6, -100 * E3, base_out = base),
  in35.26_out35.26 = robots_model(E3, W6, base), in39_out39 = robots_model(E3, W6, 39))
print(signif(r, 4)); write.csv(data.frame(reading = rownames(r), r), file.path(out, "after_two_bases.csv"), row.names = FALSE)
C3 <- t7$coef[t7$panel == "C" & t7$column == 3]; C6 <- t7$coef[t7$panel == "C" & t7$column == 6]
cat("\nC. The same for panel C (printed: eta 1, epsilon 0.39, -0.15 points, -0.67 percent, 420,000 jobs with 180,000 robots)\n")
r <- rbind(in39_out35.26 = robots_model(C3, C6, 39, base_out = base), in35.26_out35.26 = robots_model(C3, C6, base), in39_out39 = robots_model(C3, C6, 39))
r[, "jobs"] <- r[, "workers"] * 180000; print(signif(r, 4))
cat("\nD. One ratio in both directions, panel A (added at the second check)\n")
r <- t(sapply(c(30, 33, base, 37, 39, 42, 45, 50, 60), function(b) c(ratio = b, robots_model(E3, W6, b)[c("eta", "eps", "dlnL", "dlnW", "epop", "workers", "jobs")])))
print(signif(r, 4))
