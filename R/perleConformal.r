#' @title Predictive Distribution of Latent Ranks 
#' 
#' @description Predictive distribution of the ranks of the latent values in a TLM. 
#' 
#' @param X A numeric matrix of feature vectors for calibration, with the number of rows equal to the length of \code{y}. 
#' @param Xstar A numeric matrix of feature vectors for outcomes to be predicted, with the number of columns equal to that of \code{X}.   
#' @param Bsample a matrix with each row being a possible value of the regression coefficient.
#' @param nsim Monte Carlo sample size to apply to each row of Bsample.
#'
#' @return A three-way array where for each value \code{i} of the last index, each row of the corresponding square matrix gives a predictive distribution over the rank of the outcome corresponding to the row of the matrix obtained by row-binding the \code{i}th row of \code{Xstar} to the bottom of \code{X}. 
#' 
#' @author Peter Hoff
#' 
#' @export
predictZranks<-function(X,Xstar,Bsample,nsim=100){  

  n<-nrow(X) ; nstar<-nrow(Xstar) ; p<-ncol(X) ; nsamp<-nrow(Bsample)   

  XB<-X%*%t(Bsample) 
  XstarB<-Xstar%*%t(Bsample) 

  PZranks<-array(0,dim=c(n+1,n+1,nstar)) 
#  for(i in 1:nsim){ 
#    Z<-XB + matrix(rnorm(n*nsamp),n,nsamp)    ## difference from vers .1 - normal being sim slightly differently? 
#    Zstar<-XstarB + matrix(rnorm(nstar*nsamp),nstar,nsamp)  
#    for(istar in 1:nstar){  
#      Zi<-rbind(Z,Zstar[istar,]) 
#      Ri<-apply(Zi,2,rank)  
#      for(s in 1:nsamp){ PZranks[cbind(1:(n+1),Ri[,s],istar)]<-PZranks[cbind(1:(n+1),Ri[,s],istar)]+1 }  
#    } 
  
  for(istar in 1:nstar){ 
     Pranks<-matrix(0,n+1,n+1)    
      for(i in 1:nsim){ 
        Z<-rbind(XB,XstarB[istar,]) + matrix(rnorm((n+1)*nsamp),(n+1),nsamp)  
        R<-apply(Z,2,rank)  
        for(s in 1:nsamp){ Pranks[cbind(1:(n+1),R[,s])]<-Pranks[cbind(1:(n+1),R[,s])]+1 } 
      }  
  PZranks[,,istar]<-Pranks   
  }  

 sweep(PZranks,c(1,3),apply(PZranks,c(1,3),sum),"/")  
}


#' @title Conformal Prediction with the ERL
#' 
#' @description Compute a conformal prediction region using the extended rank likelihood (ERL).
#'
#' @param yfit A numeric vector of ordinal scalar outcomes for model fitting.
#' @param Xfit A numeric matrix of feature vectors for model fitting, with the number of rows equal to the length of \code{yfit}. 
#' @param Xstar A numeric matrix of feature vectors for outcomes to be predicted, with the number of columns equal to that of \code{X}.   
#' @param y A numeric vector of ordinal scalar outcomes for calibration. 
#' @param X A numeric matrix of feature vectors for calibration, with the number of rows equal to the length of \code{y}. 
#' @param alpha one minus the desired prediction interval coverage probability.
#' @param ymin smallest possible outcome value.
#' @param ymax largest possible outcome value.
#' @param ridge A numeric scalar giving the inverse variance for the isotropic normal prior distribution for the regression coefficients.   
#' @param nsim number of Markov chain iterations after burn-in. 
#' @param nburn number of Markov chain iterations for burn-in. 
#' @param nthin number of Markov chain iterations between saved posterior simulations. 
#'
#' @return a named list with the following components:
#' \describe{
#'   \item{Crstar}{ A list giving a prediction set of extended ranks of a new outcome among \code{y} for each row of \code{Xstar}  } 
#'   \item{Cystar}{ A matrix given  prediction intervals for new outcomes for each row of \code{Xstar}, based on the convex hull of the accepted intervals. If no intervals are accepted, a zero-width interval is returned. }
#'   \item{B}{A matrix whose rows approximate a Monte Carlo sample from the posterior distribution of the regression coefficients;} 
#' } 
#'
#' @author Peter Hoff
#' 
#' @export
perleConformal<-function(yfit,Xfit,Xstar,y=yfit,X=Xfit,alpha=.05,ymin=min(y)-sd(y),ymax=max(y)+sd(y),
                        ridge=1/length(unique(yfit)),nsim=5000,nburn=500,nthin=10){ 
{  

  ## make Xstar a matrix
  if(length(Xstar)==ncol(X)){ Xstar<-matrix(Xstar,1,ncol(X)) }  

  ## fit model
  fit<-perle(yfit,Xfit,ridge=ridge,nsim=nsim,nburn=nburn,nthin=nthin) 

  ## distribution of ranks of latent z-values
  PZranks<-predictZranks(X,Xstar,fit$B) } 

  ## -- observed extended ranks of y
  n<-length(y) 
  ry<-xrank(y) 

  ## -- unique y values and empirical distribution
  nk<-table(y) 
  sk<-cumsum(nk) 
  K<-length(nk)  

  ## -- possible extended ranks of a new observation
  Rstar<-1 + matrix( c(rep(0,3),rep(sk[1:(K-1)],times=rep(4,K-1)), 
                                rep(sk[K],3)), 2*K+1,2,byrow=TRUE) 

  ## -- support of y
   ysup<-c(ymin,sort(y),ymax)  

  ## -- storage 
  Crstar<-list() 
  Cystar<-NULL 

  for(istar in 1:nrow(Xstar)){ 
    
    ## rank scores for this prediction 
    Pzranks<-PZranks[,,istar]  

    ## -- test each possible xrank of ystar
    accept<-NULL  
    sstarmax<-c(-Inf,0)  
   
    for(l in 1:nrow(Rstar)){ 

      ## -- score for test point 
      sstar<-max( Pzranks[n+1,Rstar[l,1]:Rstar[l,2]] )   

      ## -- keep track of rank with max score 
      if(sstar>sstarmax[1]){ sstarmax[1]<-sstar ; sstarmax[2]<-l } 

      ## -- form ryystar from ry and Rstar[l,]  
      ryystar<-xrankCombine(ry,Rstar[l,]) 

      ## compute scores 
      sobs<-numeric(n) 
      for(i in 1:n){ sobs[i]<-max( Pzranks[i,ryystar[i,1]:ryystar[i,2]] ) }
		 
      ## test 
      if( sum(sstar >= c(sstar,sobs)) > alpha*(n+1) ) { accept<-c(accept,l) } 
    } 

    ## -- accepted extended ranks    
    Crstar[[istar]]<-Rstar[accept,,drop=FALSE]  

    ## -- convert extended ranks to bounds on ystar 
    yk<-sort(unique(y)) 
    ylb<-c(ymin,rep(yk,times=rep(2,K))) 
    yub<-c(rep(yk,times=rep(2,K)),ymax) 
    cystar<-c(ylb[accept[1]],yub[accept[length(accept)]] ) 

    ## -- if alpha is close to one then there might be no accepted xranks 
    if(length(accept)==0){  
      accept<-sstarmax[2] 
      cystar<-( ylb[sstarmax[2]] + yub[sstarmax[2]] )/c(2,2) 
    }

    ## save result for this case
    Cystar<-rbind(Cystar,cystar)  
  }

  ## -- output 
  RES<-list(Crstar=Crstar,Cystar=Cystar,B=fit$B)  
  class(RES)<-"perle" 
  RES

} 



