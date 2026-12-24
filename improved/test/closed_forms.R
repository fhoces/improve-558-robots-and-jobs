# The two linear systems of code/model.R at a labor share in tasks of 1, against the closed forms of Propositions A6 and A7.
# Three points of reading, needed for the comparison:
# - Lambda of Proposition A7 holds the factor gammaL/gammaM and Lambda of A6 is printed without it. Here both hold it.
# - The income term of the two wage forms is read as (...)(1 - pi0)(...) with the outer bracket closed at the end.
# - The income term enters the wage form with a plus, as in Proposition A6 and in section A3, item 6.
# Usage: Rscript test/closed_forms.R
source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))), "..", "code", "model.R"))
set.seed(1); r <- NULL
for (i in 1:12) {
  p <- modifyList(PRINTED, list(sL = 1 - 1e-10, alpha = runif(1, .4, .9), phi = runif(1, .1, .9), pi0 = runif(1, 0, .6), psi = if (i <= 3) 0 else runif(1, .02, .3),
       lambda = runif(1, 1, 8), sigma = if (i %% 2) runif(1, .5, 2) else 1)); eta <- runif(1, .1, 2); eps <- runif(1, .05, 1); s <- 0.1  # percent, one robot per 1,000
  a <- aggregate_effects(p, eta, eps); l <- local_effects(p, eta, eps)
  c7 <- with(p, { w <- 1 - phi + phi * alpha; L <- phi * ((1 - alpha) * phi + psi * w + eps) / gamma
    d <- (1 + eta - alpha) / L; pr <- (1 + eta + (1 - phi) * (1 - alpha)) / L; iL <- w * pi0 / L; iW <- w * (pi0 - (1 - pi0) * (1 - alpha + eta)) / L
    c(L = -d * phi + pr * phi * pi0 - iL * phi * psi, W = -d * eps + pr * eps * pi0 + iW * psi) * s })
  c6 <- with(p, { w <- 1 - phi + phi * alpha; k <- 1 + eta + (lambda - 1) * alpha * eta
    L <- phi * (phi + eps * (1 + (lambda - 1) * alpha^2 / w) + psi * (1 - phi + (lambda - 1) * alpha^2)) / gamma
    d <- k / L; pr <- (k - alpha + sigma * alpha) / L; inc <- (pi0 * (sigma - 1) * alpha - (1 - pi0) * k) / L
    c(L = -d * phi + pr * phi * pi0 - alpha * inc * phi * psi, W = -d * eps + pr * eps * pi0 + w * inc * psi) * s })
  r <- rbind(r, data.frame(i, psi = p$psi, sigma = p$sigma, aggL = a[["L"]], aggL_A7 = c7[["L"]], aggW = a[["W"]], aggW_A7 = c7[["W"]],
     locL = l[["L"]], locL_A6 = c6[["L"]], locW = l[["W"]], locW_A6 = c6[["W"]]))
}
print(r, digits = 4)
near <- function(a, b) all(abs(a - b) < 1e-5)
stopifnot(near(r$aggL, r$aggL_A7), near(r$aggW, r$aggW_A7), near(r$locL, r$locL_A6), near(r$locW, r$locW_A6))
cat("PASS: 12 random parameter sets, 9 of them with an income effect: the two systems equal the four closed forms.\n")
