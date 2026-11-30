nextAllele <- function(Z1, D, p2, p1 = mean(Z1)) {
# Use: Simulates the allele at a second locus on each gamete, given the
# allele at the first locus, the LD coefficient D and the target
# frequency of the second allele.
# Arguments:
# Z1: numeric vector of 0/1 alleles at the first locus (one per haplotype).
# D: LD coefficient, D = P(Z1=1,Z2=1) - p1p2. Must be feasible given p1 and p2.
# p2: target frequency of allele 1 at the second locus.
# p1: frequency of allele 1 at the first locus (default: sample mean of Z1).
# Pass the true frequency when known, to avoid sampling noise.
# Returns: integer vector of 0/1 alleles at the second locus, same length as Z1.
  n <- length(Z1)
  if (p1 <= 0 || p1 >= 1) stop("p1 must be strictly between 0 and 1")
  Dmax <- if (D >= 0) min(p1 * (1 - p2), p2 * (1 - p1))
  else min(p1 * p2, (1 - p1) * (1 - p2))
  if (abs(D) > Dmax + 1e-12) stop("|D| > Dmax (", signif(Dmax, 3), ")")
  p11 <- D + p1 * p2 # joint P(Z1=1, Z2=1)
  p01 <- p2 - p11 # joint P(Z1=0, Z2=1)
  prob <- ifelse(Z1 == 1, p11 / p1, p01 / (1 - p1))
  ans=rbinom(n, size = 1, prob = prob)
  return(ans)
}
simHaplo <- function(nLoci, nHaplo, Dprime, shape1, shape2, minFreq) {
# Use: Simulates haplotypes as a first-order Markov chain along the loci.
# Adjacent loci have LD of Dprime; LD between non-adjacent loci decays
# with distance.
# Arguments:
# nLoci: number of loci per haplotype.
# nHaplo: number of haplotypes to simulate.
# Dprime: D' between adjacent loci (D = Dprime * Dmax); negative values allowed.
# shape1, shape2: parameters of the Beta distribution used to draw allele frequencies.
# minFreq: allele frequencies are kept within (minFreq, 1 - minFreq).
# Returns: nHaplo x nLoci matrix of 0/1 alleles. The attribute "freq" holds the
# true allele frequencies used for each locus.
  theta <- numeric(0)
  while (length(theta) < nLoci) {
  x <- rbeta(nLoci, shape1, shape2)
  theta <- c(theta, x[x > minFreq & x < 1 - minFreq])
  }
  theta <- theta[seq_len(nLoci)]
  Z <- matrix(NA_integer_, nrow = nHaplo, ncol = nLoci)
  Z[, 1] <- rbinom(nHaplo, size = 1, prob = theta[1])
  for (i in 2:nLoci) {
  p1 <- theta[i - 1]
  p2 <- theta[i]
  Dmax <- if (Dprime >= 0) min(p1 * (1 - p2), p2 * (1 - p1))
  else min(p1 * p2, (1 - p1) * (1 - p2))
  D <- Dprime * Dmax
  Z[, i] <- nextAllele(Z[, i - 1], D, p2, p1 = p1)
  }
  attr(Z, "freq") <- theta
  return(Z)
}
simGeno <- function(nLoci, nInd, Dprime = 0.9, shape1 = 1.2, shape2 = 3,
minFreq = 0.02) {
  # Use: Simulates diploid genotypes under random mating by pairing two
  # independent haplotypes per individual.
  # Arguments:
  # nLoci: number of loci.
  # nInd: number of individuals.
  # Dprime: D' between adjacent loci (see simHaplo).
  # shape1, shape2: parameters of the Beta distribution used to draw allele frequencies.
  # minFreq: allele frequencies are kept within (minFreq, 1 - minFreq).
  # Returns: nInd x nLoci matrix of genotypes coded 0/1/2 (copies of the allele
  # with frequency theta). The attribute "freq" holds the haplotypic
  # allele frequencies.
  H <- simHaplo(nLoci = nLoci, nHaplo = 2 * nInd, Dprime = Dprime,
  shape1 = shape1, shape2 = shape2, minFreq = minFreq)
  theta <- attr(H, "freq")
  G <- H[1:nInd, , drop = FALSE] + H[(nInd + 1):(2 * nInd), , drop = FALSE]
  attr(G, "freq") <- theta
  return(G)
}
