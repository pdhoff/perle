PERLE
================
Peter Hoff
2026-07-25

## The transformed linear model

The transformed linear model (TLM) for scalar ordinal outcomes
$Y_1,\ldots, Y_n$ is that

``` math
\begin{align}
Z & \sim N_n( X\beta,I_n) \\
Y_i & = G(Z_i) 
\end{align} 
```

where $\beta\in \mathbb R^p$, $G$ is a nondecreasing function and $X$ is
an $n\times p$ observed feature matrix. This model includes ordinal
probit models and generalized Box-Cox models as special cases.

## Posterior extended rank likelihood estimation (PERLE) for the transformed linear model

The extended rank likelihood (ERL) is a type of marginal likelihood for
$\beta$ that does not depend on $G$, and thus is applicable for all
ordinal data types. Bayesian inference using the ERL provides estimation
and inference for the regression parameters $\beta$, as well as Bayesian
and conformal prediction intervals for future observations.

## Installation

The R-package `perle` can be installed from GitHub:

``` r
# Development version 
pak::pak("pdhoff/perle")   

# CRAN-approved version 
# Not yes submitted 
```

## Reference

Hoff and Basu (2026). [Extended rank regression for all ordinal
data](https://arxiv.org/abs/2207.12484).

## Basic usage

### Seattle rain example

The package includes ten years of daily numerical rain and weather data
near Seattle WA:

``` r
library(perle) 

data(SeattleRain) 

dim(SeattleRain)
```

    ## [1] 3652   30

``` r
colnames(SeattleRain) 
```

    ##  [1] "rainfall"  "nrain"     "wrain"     "srain"     "nrhum"     "wrhum"    
    ##  [7] "srhum"     "nwind"     "wwind"     "swind"     "sin"       "cos"      
    ## [13] "nrainXsin" "wrainXsin" "srainXsin" "nrhumXsin" "wrhumXsin" "srhumXsin"
    ## [19] "nwindXsin" "wwindXsin" "swindXsin" "nrainXcos" "wrainXcos" "srainXcos"
    ## [25] "nrhumXcos" "wrhumXcos" "srhumXcos" "nwindXcos" "wwindXcos" "swindXcos"

Posterior distributions for the coefficients in the MTLM can be obtained
with the `perle` function.

``` r
fit<-perle(SeattleRain[,1],SeattleRain[,-1])
```

A `summary` function for the posterior distribution of the coefficients
is available:

``` r
summary(fit) 
```

    ##              Estimate Std. Deviation     z value  Pr(|Z|>|z|)
    ## nrain     -0.11385020     0.04925586 -2.31140404 2.081055e-02
    ## wrain      0.82865387     0.07751178 10.69068331 0.000000e+00
    ## srain      0.16324857     0.06240910  2.61578145 8.902352e-03
    ## nrhum      0.22748591     0.05425236  4.19310614 2.751606e-05
    ## wrhum     -0.01298880     0.07324872 -0.17732467 8.592534e-01
    ## srhum     -0.06999038     0.05313435 -1.31723414 1.877602e-01
    ## nwind      0.01945850     0.03753243  0.51844509 6.041478e-01
    ## wwind      0.01483365     0.05790415  0.25617595 7.978150e-01
    ## swind     -0.08900997     0.04233287 -2.10262053 3.549895e-02
    ## sin        0.14032580     0.02686276  5.22380495 1.752834e-07
    ## cos        0.19730596     0.03713514  5.31318743 1.077241e-07
    ## nrainXsin  0.07622726     0.06550009  1.16377347 2.445158e-01
    ## wrainXsin  0.08631662     0.10741750  0.80356192 4.216500e-01
    ## srainXsin -0.07965593     0.07793555 -1.02207440 3.067457e-01
    ## nrhumXsin -0.11544318     0.07737844 -1.49192956 1.357176e-01
    ## wrhumXsin  0.00996534     0.10502827  0.09488246 9.244082e-01
    ## srhumXsin -0.04003443     0.06635875 -0.60330298 5.463072e-01
    ## nwindXsin -0.07695740     0.04858564 -1.58395376 1.132042e-01
    ## wwindXsin -0.21621338     0.07346666 -2.94301381 3.250339e-03
    ## swindXsin  0.15985143     0.05746265  2.78183211 5.405299e-03
    ## nrainXcos  0.11129695     0.06764641  1.64527500 9.991311e-02
    ## wrainXcos  0.16526003     0.10913383  1.51428779 1.299529e-01
    ## srainXcos -0.41328183     0.08321583 -4.96638463 6.821260e-07
    ## nrhumXcos -0.15017799     0.08015736 -1.87353972 6.099389e-02
    ## wrhumXcos -0.01904859     0.10334921 -0.18431283 8.537681e-01
    ## srhumXcos  0.08955443     0.06796403  1.31767390 1.876128e-01
    ## nwindXcos -0.01285008     0.05106515 -0.25164097 8.013186e-01
    ## wwindXcos  0.15663181     0.07848439  1.99570656 4.596587e-02
    ## swindXcos  0.02355740     0.06263884  0.37608301 7.068552e-01

Here is a plot of more or less the same information:

``` r
plot(fit) 
```

![](README_files/figure-gfm/unnamed-chunk-6-1.png)<!-- -->

### Income by degree example

Exactly the same code can be used to analyze ordered categorical data,
such as a sample of individual-level income categories obtained from the
2024 General Social Survey.

``` r
library(perle) 

data(IncomeByDegree)

dim(IncomeByDegree)
```

    ## [1] 1577   23

``` r
colnames(IncomeByDegree) 
```

    ##  [1] "income"      "age"         "sexMale"     "raceWhite"   "HS"         
    ##  [6] "AD"          "BD"          "GD"          "relig"       "humanities" 
    ## [11] "engineering" "socsci"      "homeec"      "mathsci"     "other"      
    ## [16] "hper"        "natsci"      "law"         "pubaff"      "biosci"     
    ## [21] "medicine"    "educ"        "business"

As before, posterior distributions for the coefficients in the MTLM can
be obtained with the `perle` function.

``` r
fit<-perle(IncomeByDegree[,1],IncomeByDegree[,-1])
```

Here is the posterior summary:

``` r
summary(fit) 
```

    ##                Estimate Std. Deviation     z value  Pr(|Z|>|z|)
    ## age          0.76258537     0.18294788  4.16832033 3.068525e-05
    ## sexMale      0.36810482     0.05523301  6.66457969 2.654232e-11
    ## raceWhite    0.27851130     0.05578535  4.99255281 5.958641e-07
    ## HS           0.42164653     0.11541405  3.65333800 2.588531e-04
    ## AD           0.91304172     0.33923189  2.69149730 7.113207e-03
    ## BD           1.31444867     0.34908391  3.76542326 1.662672e-04
    ## GD           1.79359960     0.34384209  5.21634675 1.824864e-07
    ## relig       -0.72730883     0.50062070 -1.45281413 1.462754e-01
    ## humanities  -0.38807933     0.35001469 -1.10875155 2.675374e-01
    ## engineering  0.07142875     0.33885157  0.21079658 8.330460e-01
    ## socsci      -0.26386859     0.33331618 -0.79164650 4.285668e-01
    ## homeec      -0.45360204     0.62534327 -0.72536487 4.682282e-01
    ## mathsci      0.44209602     0.34239753  1.29117761 1.966421e-01
    ## other        0.15274084     0.36690595  0.41629426 6.771947e-01
    ## hper         0.21724724     0.37977093  0.57204811 5.672894e-01
    ## natsci      -0.58649697     0.40589853 -1.44493493 1.484762e-01
    ## law          0.06431173     0.35829118  0.17949572 8.575485e-01
    ## pubaff      -0.33409734     0.38641594 -0.86460546 3.872554e-01
    ## biosci      -0.39729233     0.37211495 -1.06766023 2.856738e-01
    ## medicine    -0.22995865     0.32709812 -0.70302652 4.820392e-01
    ## educ        -0.77382645     0.34021538 -2.27451932 2.293478e-02
    ## business     0.02200187     0.32004947  0.06874521 9.451924e-01

Here is a plot with 95% posterior confidence intervals for the
regression coefficients:

``` r
plot(fit) 
```

![](README_files/figure-gfm/unnamed-chunk-10-1.png)<!-- -->

### Prediction

We consider prediction of rainfall in March 2024 from preceding data.

``` r
pidx<-grep("2024-03",rownames(SeattleRain))
fidx<-1:(pidx[1]-1)  

ystar<-SeattleRain[pidx,1] 
Xstar<-SeattleRain[pidx,-1] 

y<-SeattleRain[fidx,1] 
X<-SeattleRain[fidx,-1] 
```

Now we construct prediction intervals for the feature vectors in
`Xstar`. We construct Bayesian intervals with 75% nominal coverage,
corresponding to an error rate of $\alpha=0.25$. command:

``` r
fit<-perle(y,X,Xstar,alpha=.25,ymin=0,ymax=60)
```

Lets compare these prediction intervals to the actual values:

``` r
## intervals
fit$Cystar
```

    ##       [,1]  [,2]
    ##  [1,] 3.57 60.00
    ##  [2,] 2.06 53.11
    ##  [3,] 1.70 41.91
    ##  [4,] 1.86 43.46
    ##  [5,] 0.83 20.76
    ##  [6,] 0.04  6.43
    ##  [7,] 0.03  5.91
    ##  [8,] 0.02  4.95
    ##  [9,] 0.28 12.88
    ## [10,] 3.22 60.00
    ## [11,] 2.83 60.00
    ## [12,] 2.55 60.00
    ## [13,] 1.58 41.91
    ## [14,] 0.05  7.21
    ## [15,] 0.00  0.16
    ## [16,] 0.00  0.20
    ## [17,] 0.00  0.02
    ## [18,] 0.00  0.29
    ## [19,] 0.00  0.25
    ## [20,] 0.00  2.32
    ## [21,] 0.46 15.38
    ## [22,] 0.57 18.12
    ## [23,] 1.59 41.91
    ## [24,] 1.39 39.35
    ## [25,] 0.07  7.58
    ## [26,] 0.74 19.77
    ## [27,] 0.29 12.72
    ## [28,] 2.94 60.00
    ## [29,] 2.34 60.00
    ## [30,] 0.15 10.60
    ## [31,] 0.00  0.48

``` r
## coverage
cover<-apply(ystar-fit$Cystar,1,prod )<0 

cover
```

    ##  [1]  TRUE  TRUE  TRUE  TRUE FALSE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE
    ## [13] FALSE FALSE  TRUE FALSE FALSE FALSE  TRUE  TRUE  TRUE  TRUE  TRUE FALSE
    ## [25]  TRUE  TRUE FALSE  TRUE FALSE FALSE  TRUE

``` r
mean(cover) 
```

    ## [1] 0.6774194

Now lets try conformal prediction. This requires splitting the data into
a model fitting part and a calibration part:

``` r
m<-round(length(y)/2) 
yfit<-y[1:m] ; Xfit<-X[1:m,] 
ycal<-y[-(1:m)] ; Xcal<-X[-(1:m),]

fit<-perleConformal(yfit,Xfit,Xstar,ycal,Xcal,ymin=0,ymax=60,alpha=.25)
```

Here is the coverage for the conformal intervals:

``` r
## intervals
fit$Cystar
```

    ##        [,1]  [,2]
    ## cystar 2.30 60.00
    ## cystar 1.36 52.41
    ## cystar 1.08 37.92
    ## cystar 0.73 41.91
    ## cystar 0.69 30.57
    ## cystar 0.02  6.02
    ## cystar 0.03  6.43
    ## cystar 0.02  4.55
    ## cystar 0.11 14.11
    ## cystar 1.58 60.00
    ## cystar 1.78 60.00
    ## cystar 1.40 52.56
    ## cystar 0.96 37.92
    ## cystar 0.06 11.60
    ## cystar 0.00  0.18
    ## cystar 0.00  0.33
    ## cystar 0.00  0.05
    ## cystar 0.00  0.32
    ## cystar 0.00  0.30
    ## cystar 0.00  2.98
    ## cystar 0.20 16.79
    ## cystar 0.20 19.36
    ## cystar 1.08 36.26
    ## cystar 1.20 46.91
    ## cystar 0.10 12.62
    ## cystar 0.39 19.91
    ## cystar 0.17 11.75
    ## cystar 2.55 60.00
    ## cystar 1.53 52.41
    ## cystar 0.06 11.79
    ## cystar 0.00  0.55

``` r
## coverage
cover<-apply(ystar-fit$Cystar,1,prod )<0 

cover
```

    ## cystar cystar cystar cystar cystar cystar cystar cystar cystar cystar cystar 
    ##   TRUE   TRUE   TRUE   TRUE  FALSE   TRUE   TRUE   TRUE   TRUE   TRUE   TRUE 
    ## cystar cystar cystar cystar cystar cystar cystar cystar cystar cystar cystar 
    ##   TRUE  FALSE  FALSE   TRUE  FALSE  FALSE  FALSE   TRUE   TRUE   TRUE   TRUE 
    ## cystar cystar cystar cystar cystar cystar cystar cystar cystar 
    ##   TRUE  FALSE   TRUE   TRUE  FALSE   TRUE  FALSE  FALSE   TRUE

``` r
mean(cover) 
```

    ## [1] 0.6774194
