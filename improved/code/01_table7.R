# Table 7 of "Robots and Jobs" (Journal of Political Economy, 2020): effects of robots on employment and wages.
# Translation into R of the authors' Stata script for Table 7 (all five panels, six columns).
# Usage: Rscript code/01_table7.R <folder with the authors' .dta files> <output folder>
suppressPackageStartupMessages({library(haven); library(fixest)})
a <- commandArgs(TRUE); inp <- a[1]; out <- a[2]
setFixest_nthreads(2)

rd <- function(f, ...) as.data.frame(zap_formats(zap_labels(read_dta(file.path(inp, paste0(f, ".dta")), ...))))

# Merge as Stata does: the first file keeps a variable present in both; here such variables must also be equal.
join <- function(x, y, many = FALSE) {
  stopifnot(!anyDuplicated(y$czone), many || !anyDuplicated(x$czone), setequal(unique(x$czone), y$czone))
  both <- setdiff(intersect(names(x), names(y)), "czone")
  i <- match(x$czone, y$czone)
  bad <- both[!vapply(both, function(v) isTRUE(all.equal(x[[v]], y[[v]][i], tolerance = 1e-6, check.attributes = FALSE)), NA)]
  if (length(bad)) message("different values in both files, first file kept: ", paste(bad, collapse = ", "))
  cbind(x, y[i, setdiff(names(y), c(both, "czone")), drop = FALSE])
}

demo <- paste0("ipums_", c("female", "hispanic", "white", "black", "asian", "highschool", "college", "masters", "above65", "logpop"))
ind  <- paste0("ind_share_", c("manufacturing", "manufacturing_f", "light_manuf"))
controls <- function(y) list(base = paste0(c(ind, demo), "_", y),
  other = if (y == 1990) c("chinashock_iv_90_07", "expo_share_occ_routine_1990") else c("chinashock_iv_2000", "expo_share_occ_routine_2000"))

panels <- data.frame(panel = c("A", "B", "C", "D", "E"),
  dep  = c("1990_2008", "1990_2008", "1990_2014", "2000_2008", "2000_2014"),
  iv   = c("93_07", "93_07", "93_14", "00_07", "00_14"),
  us   = c("04_07", "04_07", "04_14", "04_07", "04_14"),
  mult = c(14/3, 4.5, 21/10, 7/3, 14/10),            # to the length of the period, as in the script
  year = c(1990, 1990, 1990, 2000, 2000))

emp <- rd("outcomes_longdif_czone"); expo <- rd("czones_exposure_longdif"); wag <- rd("outcomes_longdif_group")
cov <- list(`1990` = rd("covariates_1990"), `2000` = rd("covariates_2000"))
stopifnot(nrow(emp) == 722, nrow(expo) == 722, nrow(wag) == 180500, length(unique(wag$czone)) == 722)
wag <- wag[, c("czone", grep("^(d_hrwage_ln_|wage_earners_)", names(wag), value = TRUE), "group")]

demean <- function(v, g, w) { v <- as.matrix(v); v - (rowsum(v * w, g) / as.vector(rowsum(w, g)))[as.character(g), , drop = FALSE] }

# Two-stage least squares by hand (point estimate as in the script) with standard errors clustered by state.
iv2 <- function(y, x, z, C, w, cl, small, k_extra = 0, ols = FALSE) {
  s <- sqrt(w); N <- length(y); if (ols) z <- x
  q <- qr(C * s); r <- function(v) qr.resid(q, v * s)
  y <- r(y); x <- r(x); z <- r(z)
  M <- length(unique(cl)); K <- q$rank + 1 + k_extra
  f1 <- sum(z * x) / sum(z^2); e1 <- x - f1 * z
  xh <- f1 * z; b <- sum(xh * y) / sum(xh * x); e <- y - b * x
  adj <- if (small) (N - 1) / (N - K) * M / (M - 1) else 1
  se  <- sqrt(adj * sum(rowsum(xh * e, cl)^2)) / sum(xh^2)
  F1  <- f1^2 / (sum(rowsum(z * e1, cl)^2) / sum(z^2)^2 * (N - 1) / (N - K) * M / (M - 1))
  c(coef = b, se = se, N = N, first_stage = f1, F = F1)
}

run <- function(p, col, ols = FALSE, noweights = FALSE) {
  P <- panels[panels$panel == p, ]; cc <- controls(P$year); wages <- col > 3
  d <- if (wages) join(join(wag, expo[, unique(c("czone", unlist(lapply(c(1990, 2000), function(y) controls(y)$other)),
        paste0("expof_us_adj", P$us), paste0("expof_euro5_qo", P$iv)))], TRUE), cov[[as.character(P$year)]], TRUE)
       else join(join(emp, expo), cov[[as.character(P$year)]])
  d$y <- d[[paste0(if (wages) "d_hrwage_ln_" else "d_emppriv_", P$dep)]]
  d$x <- d[[paste0("expof_us_adj", P$us)]] * P$mult
  d$z <- d[[paste0("expof_euro5_qo", P$iv)]]
  d$w <- if (noweights) 1 else d[[paste0(if (wages) "wage_earners_" else "ipums_pop_", P$year)]]
  xs <- c(if ((col - 1) %% 3 >= 1) cc$base, if ((col - 1) %% 3 == 2) cc$other)
  d <- d[, c("y", "x", "z", "w", "state", "division", xs, if (wages) "group")]
  d <- d[!is.na(d$y) & !is.na(d$w) & d$w > 0, ]; stopifnot(!anyNA(d))
  div <- model.matrix(~ factor(division), d)
  C <- cbind(div, as.matrix(d[, xs]))
  if (wages) {                                       # absorb the cell; drop cells with one observation
    n <- ave(d$y, d$group, FUN = length); k <- n > 1; d <- d[k, ]; C <- C[k, ]; w <- d$w
    C <- cbind(1, demean(C[, -1, drop = FALSE], d$group, w))
    yxz <- demean(d[, c("y", "x", "z")], d$group, w)
    r <- iv2(yxz[, 1], yxz[, 2], yxz[, 3], C, w, d$state, TRUE, length(unique(d$group)) - 1, ols)
  } else r <- iv2(d$y, d$x, d$z, C, d$w, d$state, FALSE, 0, ols)
  # the same coefficient from the fixest package
  rhs <- paste(c("1", xs, "factor(division)"), collapse = " + "); fe <- if (wages) "| group " else ""
  m <- feols(as.formula(if (ols) paste("y ~ x +", rhs, fe) else paste("y ~", rhs, fe, "| x ~ z")), d, weights = ~w, notes = FALSE)
  b2 <- unname(coef(m)[if (ols) "x" else "fit_x"])
  if (abs(b2 / r["coef"] - 1) > 1e-6) stop("fixest gives ", b2, " against ", r["coef"])
  data.frame(panel = p, column = col, method = if (ols) "OLS" else "IV", weights = !noweights, t(r))
}

res <- do.call(rbind, lapply(panels$panel, function(p) do.call(rbind, lapply(1:6, function(k) run(p, k)))))
alt <- rbind(run("A", 3, ols = TRUE), run("A", 6, ols = TRUE), run("A", 3, noweights = TRUE), run("A", 6, noweights = TRUE))
write.csv(rbind(res, alt), file.path(out, "table7.csv"), row.names = FALSE)

# The private employment to population ratio of 1990 in the authors' file, percent
b <- join(emp[, c("czone", "base_emppriv")], cov[["1990"]][, c("czone", "ipums_pop_1990")])
write.csv(data.frame(weighted = weighted.mean(b$base_emppriv, b$ipums_pop_1990), unweighted = mean(b$base_emppriv)),
          file.path(out, "base_ratio.csv"), row.names = FALSE)
print(rbind(res, alt), digits = 5)
