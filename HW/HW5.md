# HW5: Forward Regression and LASSO Prediction Modelling

**Due:** Thursday Dec 10 5:00 pm EST

This homework uses the **wheat dataset** from the BGLR package. 

You are asked to develop prediction model using Forward, Lasso, Ridge, a Bayesian model, and Gradient descent with early stopping.



---

### Data Setup

In this Homework, we will develop models to predict a phenotype (wheat grain yield) using DNA markers.
We will use a data set (included in the BGLR R-package) that has data for 599 inbred lines of wheat. For
each inbred line the data set has four phenotypes (we will use just one of them) and 1279 DNA markers.

Packages and data sets

To complete this HW you will need to install the BGData and BGLR R-packages.

```r
install.packages(pkg=c('glmnet','BGLR','BGData'),repos='https://cran.r-project.org/',type='binary')
```

Use the following code to load the data set into the environment. The `X` matrix has the DNA markers and the `y` vector will have the phenotypes.

```r
suppressMessages(library(BGLR))
data(wheat)
X=wheat.X
y=wheat.Y[,2]
dim(X)
## [1] 599 1279
str(y)
## Named num [1:599] -1.7275 0.4095 -0.6486 0.0939 -0.2825 ...
## - attr(*, "names")= chr [1:599] "775" "2166" "2167" "2465" ...
```

In the HW, we will build prediction models using forward (FWD) regression and Lasso. We will compare these two methods based on their prediction accuracy in testing data.

For Questions 1 and 2 use this training-testing partition.

```r
N<-nrow(X) ; p<-ncol(X)
set.seed(12345)
tst<-sample(1:N,size=150,replace=FALSE)
XTRN<-scale(X[-tst,],center=TRUE,scale=FALSE)
yTRN<-scale(y[-tst],center=TRUE,scale=FALSE)
XTST<-scale(X[tst,],center=TRUE,scale=FALSE)
yTST<-scale(y[tst],center=TRUE,scale=FALSE)
```

**Q1)** Provide plots of the prediction correlation in training and in testing sets (provide separate plots for each set) for Lasso and Forward regression, with the number of active predictors in the horizontal axis and prediction correlation in the vertical axis. Add in all plots as a horizontal line the prediction correlation of the Bayesian model.

**Q2)** Provide plots like the ones in Q1 of the prediction correlation of Gradient Descent with Early Stopping (GDES) with gradient descent cycle in the horizontal axis and prediction correlation in the vertical axis. Add the prediction correlation of the Bayesian model as a horizontal line.

**Q3)** Report a table with the maximum prediction correlation achieved in testing data for each of the methods. For the FWD and Lasso, report the number of active predictors at which the maximum happens. For GDES, report in the 2nd column the number of GD cycles at which maximum prediction correlation was achieved. 

| Method | # of active predictors or # of GD cycles  |  Pred. Correlation  |
|--|---|---|
| Forward  |   |    |
| Lasso  |   |    |
| GDES |  |  |
| Bayesian  |  --- |    |


Summarize your conclusions from Q1 and Q2 in no more that four sentences.

**Q4)** Implement a 5-CV internal to the training set to select the optimum lambda for Lasso, the optimum early stopping for GDES and fill the following table with those results (for this question you don't need to consider the forward regression).

| Method | CV lambd or GD cycles |  Pred. Correlation  |
|--|---|---|
| GDES  |   |    |
| Lasso  |   |    |
| Bayesian  |  --- |    |


**Q5)** Build an ensemble of your choice, describe how you developed it and report your resutls.
