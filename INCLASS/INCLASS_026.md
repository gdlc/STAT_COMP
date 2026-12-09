## IN-CLASS 26: Transfer Learning Using Gradient Descent with Early Stopping

In this assignment we will evaluate the use of GD with Early Stopping for Transfer Learning.

The core of the idea is as follows:

 - We will have a source and a target data set
 - We will use an estimate from the source data as starting value for a GD algorithm run on target training data.
 - Early stopping of the GD algorithm run on the target training data shrinks estimates towards the initial values (the estimates from the source data set).

### Data

The following scripts loads a wheat data set comprising phenotypes and DNA markers for 599 wheat inbreed lines.

```r
 set.seed(195021)
 library(BGLR)
 data(wheat)
 X=wheat.X
 y=wheat.Y[,3]

 # Clustering the data set based on the top 5 PC
  SVD=svd(X,nu=5)
  groups=kmeans(SVD$u,nstart=100,centers=2)$cluster
  plot(SVD$u[,1:2],col=groups*2)

 # Source and Target Data
  source=which(groups==2)
  target=which(groups==1)

  X_source=X[source,]
  y_source=y[source]

  X_target=X[target,]
  y_target=y[target]

  target_tst=sample(1:nrow(X_target),size=100)
```
### Algorithms

Throughout this assignment we will use the following functions that perform Gradient Descent (GD) and calibrate an early-stopping rule using training-testing partitions.



```r
lmax=function(XX,nIter=10){
    # Estimate eigenvalue of a symmetric PSD matrix by power iteration
    v=rnorm(ncol(XX))
    v=v/sqrt(sum(v^2))
    for(i in seq_len(nIter)){
        w=XX%*%v
        v=w/sqrt(sum(w^2))
    }
    as.numeric(crossprod(v,XX%*%v))
}


GD=function(X,y,b=rep(0,ncol(X)),LR=1,nCycles){
    
    # A function to perform Gradient Descent for a linear model y=Xb+e 
    #  - Data are centered before GD cycles
    #  - LR is scaled based on the maximum eigenvalue estimated by poser iteration
    #

    # Centering the columns of X and y
     X=scale(X,center=TRUE,scale=FALSE)
     y=y-mean(y)

    # A matrix to store coefficients over GD cycles (columns)
     p=ncol(X)
     B=matrix(nrow=p,ncol=nCycles)

    # Sufficient statistics 
     XX=crossprod(X)
     Xy=crossprod(X,y)

    # Scaling the learning rate by the largest eigenvalue of XX
    # LR in (0,2) is stable; LR=1 is the classical 1/L step
     LR=LR/(2*lmax(XX))

    for(i in seq_len(nCycles)){
        GR=2*(XX%*%b-Xy)
        b=b-LR*GR
        B[,i]=b
    }
    return(B)
}

GD.CV=function(X,y,tstPct=0.2,nRep=10,nCycles=100, LR=1/30,b=rep(0,ncol(X)),seed=12345){
    set.seed(seed)
    # Evaluates PMSE over `nRep` training-testing paritions by GD Cycle
    N=nrow(X)
    nTst=round(N*tstPct,0)
    PMSE=matrix(nrow=nCycles,ncol=nRep,NA)
   
    for(i in 1:nRep){
        tst=sample(1:N,size=nTst)
        B=GD(X[-tst,,drop=FALSE],y=y[-tst],LR=LR,b=b,nCycles=nCycles)
        YHat=X[tst,]%*%B
        E=y[tst]-YHat # works because YHat is sorted by column
        PMSE[,i]=colMeans(E^2)
    }
    PMSE=data.frame(mean=rowMeans(PMSE),sd=apply(FUN=sd,X=PMSE,MARGIN=1))
    return(list(PMSE=PMSE,ES=which.min(PMSE$mean),LR=LR))
}
```

### Task 1: Cross-domain prediction

For a linear model $y=Xb+e$ estimate `b` using Gradient Descent with Early Stopping (GDES) run on the **source data set**. Use the effects estimated in the source data to predict phenotypes in the target testing data set.

For all tasks use

```r
 LR=1/30
 nCycles=100
 tstPct=0.2
 nRep=20
```

### Task 2: Within-domain prediction

For a linear model $y=Xb+e$ estimate `b` using Gradient Descent with Early Stopping (GDES) run on  **target training data**. Use the effects estimated in the target training dataa to predict phenotypes in the target testing data set.

Use: `LR=1/30`, `nCycles=100`, `tstPct=0.2`, and `nRep=20`.


### Task 3: Combined domain training

For a linear model $y=Xb+e$ estimate `b` using Gradient Descent with Early Stopping (GDES) run on a combined data set that includes the **source and target training data**. Use the effects estimated in the target training dataa to predict phenotypes in the target testing data set.

Use: `LR=1/30`, `nCycles=100`, `tstPct=0.2`, and `nRep=20`.

### Task 4: Transfer Learning

For a linear model $y=Xb+e$ estimate `b` using the following TL algorithm:

  - Use the estimates from Task 1 as initial value for a
  - Gradient Descent with Early Stopping (GDES) algorithm run on the **target training data**.
    
Use: `LR=1/30`, `nCycles=100`, `tstPct=0.2`, and `nRep=20`.

Report your results in the following data frame


```r
 RES=data.frame(Method=c('Cross','Within','Combined','TL'),COR=NA)
```


## Submission to Gradescope

For your submission to grade scope provide an R-script named `assignment.R` (match case).
