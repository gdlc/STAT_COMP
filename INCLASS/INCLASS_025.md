## INCLASS 25: Shrinkage estimation using Gradient Descent with Early Stopping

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

### Assignment

 - Using this template, develop an R function for gradient descent with early stoping for a linear model

```r
 GD=function(X,y,LR,nCycles,b0=rep(0,ncol(X))){
   # Before proceeding, center y and X such that mean(y) is zero and colMeans(X) are also zero.
   # b0 here is the inital value
   # internally, scale LR using LR=LR/mean(diag(X'X))
   # Return a matrix (B) with as many rows and columns in X and as many columns as nCycles. 

 }

```


- Using the function you developed and the simulated data perform GD over 100 cycles with LR=1/30 in the training data set and find the optimal early stopping by maximizing prediction correlation in the testing set.


## Submission to Gradescope


For your submission to grade scope provide an R-script named `assignment.R` (match case).

Your script should report:

 - early_stop
 - cor_max
