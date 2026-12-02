## INCLASS 24: Bayesian variable selection model used for discovery and prediction


### Simulating a data set

The following script simulates 1,5000 genomes, each with 1,000 loci. There are 10 causal loci which, jointly, explian 25% of the variance of the phenotyped.

After simulating the data set we split it inot a training (n=1,000) and a testing (n=500) set.
```r
# load functions to simulate genomes under a markov process, 
#  unrelated individuals, no inbreeding, no assortative mating, no pop. structure.
source('https://raw.githubusercontent.com/gdlc/STAT_COMP/refs/heads/master/DATA/simGenos.R')


# Simulating 15000 genomes, each with 3000 loci
 set.seed(195021)
 X=simGeno(nLoci=1000,nInd=1500,shape1=2.5,shape2=8,Dprime=0.95)

# Simulating a phenotype affected by 10 causal loci which, 
#  collectively explain 0.25 of the phenotypic variance. 
 causal=round(seq(from=10, to=ncol(X)-10,length=10))
 isCausal=rep(FALSE,ncol(X))
 isCausal[causal]=TRUE

 signal=rowSums(X[,causal]) # assuming all effects equal to 1
 R2=0.25
 error=rnorm(sd=sqrt(var(signal)*(1-R2)/(R2)),n=nrow(X))
 y=signal+error

# trn/tst
 trn=1:1000
 tst=1001:1500

 X.TRN=X[trn,]
 y.TRN=y[trn]

 X.TST=X[-trn,]
 y.TST=y[-trn]

```

## Variable selection using a Bayesian model

The following script shows how to fit two Bayesian variable selection models with spike-slab priors.

The first model leanrs the proportion of non-zero effects from the data. The second one uses a stronger prior assuming a highly sparse model.


```r

 library(BGLR)
 LP=list( SNPS=list(X=X.TRN,model='BayesC'))
 fm1=BGLR(y=y.TRN,ETA=LP,nIter=12000,burnIn=2000,verbose=FALSE)

 LP$SNPS$probIn=1/100 # prior proportion of non-zero effects
 LP$SNPS$counts=1e5 # large counts makes the prior more informative
 fm2=BGLR(y=y.TRN,ETA=LP,nIter=12000,burnIn=2000,verbose=FALSE)

```

You can extract the posterior probability of inclusion (PIP) for each SNP using

```r
 PIP1=fm1$ETA$SNPS$d
 PIP2=fm2$ETA$SNPS$d
```

Define your discovery sets as the SNPs with PIP>0.8. Using this construct two discovery sets (DS), one for each model.

You can extract estimated effects using this 

```r
 bHat1=fm1$ETA$SNPS$b
 bHat2=fm2$ETA$SNPS$b
```
Using the discovery sets and the estimated effects report:

 - FDP1 and FDP1 (the proportion of the discoveries that are not causal)
 - TPP1 and TPP2 (the number of true discoveries divided by the total number of causal effects)
 - COR_TST1, COR_TST2, the correlation of phenotypes and predictions in testing data for models 1 and 2.



## Submission to Gradescope


For your submission to grade scope provide an R-script named `assignment.R` (match case).

Your script should report:

 - FDP1, FDP2,
 - TPP1, TPP2,
 - COR_TST1, COR_TST2.
