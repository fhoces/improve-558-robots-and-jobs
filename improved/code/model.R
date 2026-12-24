# The model link of "Robots and Jobs": from the two local estimates to the aggregate effects of one more robot per
# thousand workers. Written from the online appendix: Propositions A6 and A7 and section A3. Equation numbers are the
# appendix's. The authors published no code for this step. All effects are in percent.

PRINTED <- list(sigma = 1, lambda = 5, sL = 0.9916, alpha = 0.67, phi = 0.25, pi0 = 0.3, gamma = 3, psi = 0.02, rho = NA)

shares <- function(p, eta) {
  p$iota <- p$alpha * (1 - p$sL) / (1 + eta)                              # robot investment as a share of output
  p$wL   <- 1 - p$phi + p$phi * p$alpha * p$sL / (1 - p$iota)             # overall labor share, below (A35)
  if (is.na(p$rho)) p$rho <- p$alpha * p$phi / (1 - p$phi + p$alpha * p$phi)  # employment share of tradables
  p$x <- 100 * 0.001 * p$gamma                                            # sum l dtheta/(1-theta), one robot per 1,000 workers
  p
}

# Local effects: (A15), (A36), (A37), (A38), (A39) with the national terms d ln Y, d ln Pi and G equal to zero.
local_effects <- function(p, eta, eps) {
  p <- shares(p, eta)
  with(p, {
    v <- c("L", "W", "R", "M")
    A <- rbind(
      A15 = c(0, 0, 1, -eta),
      A36 = c(-psi * wL - eps, phi + (1 - phi) * psi - psi * wL, 0, 0),
      A37 = c(1 - (1 - rho) * wL,
              1 - (1 - rho) * wL - rho * (1 - sL) - rho * (1 - lambda) * alpha * sL,
              rho * (1 - sL) - rho * (1 - lambda) * alpha * (1 - sL), 0),
      A38 = c(0, sL - (1 - lambda) * alpha * sL, 1 - sL - (1 - lambda) * alpha * (1 - sL), 1))
    b <- c(0, 0, -(1 - sL * pi0 + (1 - sigma) * alpha * sL * pi0) * x,
           ((1 - sL * pi0) * sL / (1 - sL) + (sigma - 1) * alpha * sL * pi0) * x / rho)
    setNames(solve(A, b), v)
  })
}

# Aggregate effects: (A41) to (A46).
aggregate_effects <- function(p, eta, eps) {
  p <- shares(p, eta)
  with(p, {
    v <- c("L", "W", "R", "M", "Y", "K")                                  # K: price of capital
    k <- 1 / (1 - iota)
    A <- rbind(
      A41 = c(-eps, phi + (1 - phi) * psi, 0, psi * k * alpha * (1 - sL), -psi * k, 0),
      A42 = c(0, 0, 1, -eta, 0, 0),
      A43 = c(1, 1 - rho * (1 - sL), rho * (1 - sL), (1 - rho) * k * alpha * (1 - sL), -rho - (1 - rho) * k, 0),
      A44 = c(0, sL, 1 - sL, 1, -1, 0),
      A45 = c(0, alpha * sL, alpha * (1 - sL), 0, 0, 1 - alpha),
      A46 = c(0, 0, 0, 0, -1, 1))
    b <- c(0, 0, -(1 - sL * pi0) * x, (1 - sL * pi0) * sL / (1 - sL) * x / rho, alpha * sL * pi0 * x / rho, 0)
    s <- setNames(solve(A, b), v)
    # non-labor income, from (A40)
    Pi <- (k * (s[["Y"]] - iota * (1 + eta) * s[["M"]]) - wL * (s[["W"]] + s[["L"]])) / (1 - wL)
    c(s, productivity = alpha * sL * pi0 * x / rho, Pi = Pi)
  })
}

# Epsilon from (A48) given psi, or psi and epsilon together from (A47) and (A48).
labor_supply <- function(p, eta, bL, bW, joint) {
  q <- shares(p, eta)
  if (joint) { eps <- q$phi * bW / (0.1 * (bW + bL) - 0.1 * (1 - q$phi) / q$wL * bW + bL); psi <- 0.1 * eps / q$wL }
  else { psi <- p$psi; eps <- ((q$phi + (1 - q$phi) * psi) * bW - psi * q$wL * (bW + bL)) / bL }
  list(eps = eps, psi = psi)
}

# Eta and epsilon that return the two local effects. Every root on the grid is looked for; more than one is an error.
calibrate <- function(p, bL, bW, joint = FALSE, grid = exp(seq(log(1e-3), log(200), length.out = 400))) {
  g <- function(eta) { s <- labor_supply(p, eta, bL, bW, joint); p$psi <- s$psi; unname(local_effects(p, eta, s$eps)["L"]) - bL }
  v <- vapply(grid, g, 0); i <- which(is.finite(v[-1]) & is.finite(v[-400]) & v[-1] * v[-400] < 0)
  if (length(i) != 1) return(c(eta = NA, eps = NA, psi = NA))
  eta <- uniroot(g, grid[c(i, i + 1)], tol = 1e-12)$root
  s <- labor_supply(p, eta, bL, bW, joint); p$psi <- s$psi
  chk <- local_effects(p, eta, s$eps); stopifnot(abs(chk["L"] - bL) < 1e-6, abs(chk["W"] - bW) < 1e-6)
  c(eta = eta, eps = s$eps, psi = s$psi)
}

# The whole link. b_emp: effect on the employment to population ratio in percentage points; b_wage: in percent;
# base: the ratio in percent; robots_per_1000_people: what one robot per thousand workers is per thousand people.
robots_model <- function(b_emp, b_wage, base, p = PRINTED, joint = FALSE, base_out = base, robots_per_1000_people = 0.6) {
  k <- calibrate(p, 100 * b_emp / base, b_wage, joint)
  if (anyNA(k)) return(c(k, dlnL = NA, dlnW = NA, epop = NA, workers = NA, jobs = NA, productivity = NA, capital = NA, nonlabor = NA, robots = NA))
  p$psi <- k[["psi"]]
  a <- aggregate_effects(p, k[["eta"]], k[["eps"]])
  epop <- a[["L"]] * base_out / 100
  w <- -epop / 100 / (robots_per_1000_people / 1000)
  c(k, dlnL = a[["L"]], dlnW = a[["W"]], epop = epop, workers = w, jobs = w * 120000,
    productivity = a[["productivity"]], capital = a[["K"]], nonlabor = a[["Pi"]], robots = a[["M"]])
}
