### INCLASS 23: Building models using Lasso

The following script simulate genomes for 1,500 individuals at 1,000 loci.

Once the genomes are stimulated, 10 loci are randomize chosen to be *causal* and a phenotype is simulated. In the simulated phenotype the 10 causal loci explain 25% of the variance of the phenotype. 


```r
# load functions to simulate genomes under a markov process, 
#  unrelated individuals, no inbreeding, no assortative mating, no pop. structure.
library(glmnet)

source('https://raw.githubusercontent.com/gdlc/STAT_COMP/refs/heads/master/DATA/simGenos.R')

# Simulating 15000 genomes, each with 1000 loci
set.seed(195021)
X=simGeno(nLoci=1000,nInd=1500,shape1=2.5,shape2=8,Dprime=0.98)

# Simulating a phenotype affected by 10 causal loci which, 
#  collectively explain 0.25 of the phenotypic variance. 
 causal=sort(sample(10:990,size=10))
 signal=rowSums(X[,causal]) # assuming all effects equal to 1
 R2=0.25
 error=rnorm(sd=sqrt(var(signal)*(1-R2)/(R2)),n=nrow(X))
 y=signal+error

# trn/tst
 trn=1:1000
 tst=1001:1500


```


Task: Use the training data set to fit a lasso regression (using the glmnet R-package) over 100 values of the shrinkage parameter ($\lambda$). 

For each value of $\lambda$ estimate the prediction correlation in the testing set.

Report the the optimum $\lambda$ (i.e., the one that maximizes testing correlations), the number of active predictors at that $\lambda$ and the maximum prediction correlation achieved.

Your answers should be named as follows


```r
 lambda_optim
 df_optim
 cor_max
```

Hints: 

   - Use `alpha=1` to tell glmnet to fit lasso, instead of ridge regression or elastic net.
   - If you don't provide lambda, by default, glmnet will fit the model of a grid of 100 lambda values.
   - Note that for the first lambda there may not be active predictors, so, correlation won't be defined. Make sure your code skips that to avoid getting errors.

## Submission to Gradescope

For your submission to grade scope provide an R-script named `assignment.R` (match case).
