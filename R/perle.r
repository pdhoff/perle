#' @title Posterior Extended Rank Likelihood Estimation 
#'
#' @description Posterior estimation and prediction for a transformed linear model using the extended rank likelihood (ERL).
#'
#' @param y A numeric vector of ordinal scalar outcomes. 
#' @param X A numeric matrix of feature vectors, with the number of rows equal to the length of \code{y}. 
#' @param Xstar A numeric matrix of feature vectors for outcomes to be predicted, with the number of columns equal to that of \code{X}.   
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
#'   \item{B}{A matrix whose rows approximate a Monte Carlo sample from the posterior distribution of the regression coefficients;} 
#'   \item{Przstar}{A matrix giving the posterior predictive distribution of the ranks of the latent variables corresponding to the matrix \code{Xstar} among those of \code{X} (if \code{Xstar} is provided).}  
#'   \item{Pystar}{A matrix with each row giving the pseudo posterior predictive distribution for the corresponding row of the design matrix \code{Xstar} in the \code{perle} fitted object; }
#'   \item{ysupport}{The support of the pseudo posterior predictive distributions} 
#'   \item{Cystar}{A matrix with each row giving a pseudo posterior predictive interval for the corresponding row of the design matrix \code{Xstar} in the \code{perle} fitted object. }
#' }

#'  
#' @author Peter Hoff
#' 
#' @export
perle<-function(y,X,Xstar=NULL,alpha=.05,ymin=min(y)-sd(y),ymax=max(y)+sd(y),
               ridge=1/length(unique(y)),nsim=5000,nburn=500,nthin=10){

  ## no missing values 
  if(any(is.na(y))){ stop("missing y-values not currently allowed. Predict missing y-values instead.") } 
  if(any(is.na(c(X,Xstar)))){ stop("missing x-values not currently allowed") } 
 
  ## make sure y is informative
  if(length(unique(y))==1){ stop("y not informative.") }  

  ## make sure X is a matrix 
  X<-as.matrix(X) 
  n<-dim(X)[1] ; p<-dim(X)[2]   
  if(any(apply(X,2,sd)==0)){ warning("constant column(s) of X detected.") }  
  if(length(y)!=n){ stop("number of rows of X not equal to length of y.") } 

  ## check compatibility of Xstar and X
  if(!is.null(Xstar)){ 
    if(length(Xstar)==p){ Xstar<-matrix(Xstar,1,p) }  
    if(ncol(Xstar)!=p){ stop("Xstar and X have different numbers of columns.") } 
  }

  ## check ridge parameter 
  if(ridge<0){ stop("ridge parameter must be nonnegative.") } 

  ## make sure there are enough saved simulations
  if(nsim<nthin){ nsim<-nthin }

  ## center and scale columns of X to improve mixing and prior
  mx<-apply(X,2,mean)
  sx<-apply(X,2,sd) ; sx[sx==0]<-1  
  X<-sweep(sweep(X,2,mx,"-"),2,sx,"/")
  if(!is.null(Xstar)){ Xstar<-sweep(sweep(Xstar,2,mx,"-"),2,sx,"/") }

  ## starting values
  z<-zscores(y,ties.method="random") 
  b <- qr.coef(qr(X), z) ; b[is.na(b)]<-0
  sig<-sd(z-X%*%b)
  z<-z/sig ;  b<-b/sig

  ## precomputation for regression
  Vb<-solve(t(X)%*%X + diag(1,nrow=p)*ridge)
  Xt<-t(X)  

  ## precomputation for latent variable updates
  ranks<-match(y,sort(unique(y))) 
  levelSets<-list()
  for(r in 1:max(ranks)){ levelSets[[r]]<-which(ranks==r) } 

  ## storage
  B<-matrix(nrow=floor(nsim/nthin),ncol=p) 
  if(!is.null(Xstar)){ Przstar<-matrix(0,nrow=nrow(Xstar),ncol=n+1) }

  ## Gibbs sampler
  for(s in 1:(nburn+nsim))
  { 

    ## update z 
    z <- rrcnorm(z, X%*%b, levelSets)
 
    ## update b  
    Eb<-Vb%*%(Xt%*%z) 
    b<-c(Eb + t(chol(Vb))%*%rnorm(p))

    ## update scale with generalized Gibbs update (Liu and Sabatti) 
    gam<-sqrt(rgamma(1,(n+p)/2,( sum((z-X%*%b)^2) + sum(b^2)*ridge )/2) )  
    b<-b*gam ; z<-z*gam 

    ## output 
    if(s>nburn & (s-nburn)%%nthin==0){   

      ### coefficients 
      B[(s-nburn)/nthin,]<-b 

      ### predictive dist  prob of rank of zstar among z 
      if(!is.null(Xstar)){  
        mustar<-Xstar%*%b 
        zsort<-c(-Inf,sort(z),Inf)  
	for(i in 1:nrow(Xstar)){ Przstar[i,]<-Przstar[i,]+diff(pnorm(zsort,mustar[i])) }
      }  

    }

  }

  B<-sweep(B,2,sx,"/") ; colnames(B)<-colnames(X)   

  RES<-list()  

  RES$B<-B   

  if(!is.null(Xstar)){ 
    Przstar<-sweep(Przstar,1,apply(Przstar,1,sum),"/") 
    RES$Przstar<-Przstar 

    ## -- unique y values and empirical distribution
    nk<-table(y)  
    sk<-cumsum(nk) 
    K<-length(nk) 
    yk<-c(ymin,sort(unique(y)),ymax) 

    ## -- z-ranks to lower and upper y indices conversion
    RZ2Y<-cbind(rep(0:K,times=c(1,nk)),rep(0:K,times=c(1,nk))) 
    RZ2Y[c(0,sk)+1,2]<-RZ2Y[c(0,sk)+1,2] + 1

    ## -- prediction interval for Zstar
    Crzstar<-t(apply(Przstar,1,hpInterval,prob=1-alpha))  

    ## -- prediction interval for ystar based on Crzstar
    Cystar<-cbind( yk[RZ2Y[Crzstar[,1],1]+1] , 
		   yk[RZ2Y[Crzstar[,2],2]+1]  ) 
   
    ## -- predictive distribution 
    Pystar<-matrix(nrow=nrow(Przstar),ncol=length(yk)) 
    for(i in 1:nrow(Przstar)){ 
      pr<-Przstar[i,] 
      Pystar[i,]<-(c(tapply( pr,RZ2Y[,1],sum),0) + c(0,tapply( pr,RZ2Y[,2],sum) ))/2
    }

    RES$Przstar<-Przstar 
    RES$Pystar<-Pystar 
    RES$ysupport<-yk 
    RES$Cystar<-Cystar 
  }
 
  class(RES)<-"perle" 

  RES 
}


#' @title Summary Method for perle objects
#'
#' @description Computes summary statistics for objects of class `"perle"`.
#'
#' @param object A fitted model of class `"perle"`.
#' @param ... additional arguments (currently unused) 
#'
#' @return A table summarizing the posterior distribution of the regression coefficients. 
#'
#' @method summary perle
#' @export
summary.perle<-function(object,...){  

  bpm<-apply(object$B,2,mean) 
  bps<-apply(object$B,2,sd) 
  bpz<-bpm/bps 
  bpp<-2*(1-pnorm(abs(bpz))) 

  coefficients<-cbind(bpm,bps,bpz,bpp) 
  colnames(coefficients)<-c("Estimate","Std. Deviation","z value","Pr(|Z|>|z|)") 
  coefficients   

}



#' @title Plot Method for perle objects
#'
#' @description Plots summaries of the posterior distribution for objects of class  `"perle"`.
#'
#' @param x A fitted model of class `"perle"`.
#' @param ... additional arguments 
#'
#' @return A plot summarizing the posterior distribution of the regression coefficients. 
#'
#' @method plot perle
#' @export
plot.perle<-function(x,...){   

  betaCI<-t(apply(x$B,2,quantile,prob=c(.025,.975)) )  
  wvnames<-max(nchar(rownames(betaCI))+6)/2 

  p<-nrow(betaCI)  
  par(mar=c(wvnames,3,1,1),mgp=c(1.75,.75,0)) 
  plot(c(1,p),range(betaCI),type="n",xaxt="n",xlab="",ylab=expression(beta)) 
  segments( 1:p, betaCI[,1], 1:p,betaCI[,2] )  
  points(1:p,apply(x$B,2,mean)) 
  abline(h=0) 
  axis(1,at=1:p,labels=rownames(betaCI),las=2) 

}







