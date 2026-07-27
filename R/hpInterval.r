#' @title Highest Probability Interval
#'
#' @description Compute the smallest interval among intervals with a minimum specified probability.
#'  
#' @param f a vector of probabilities that sum to one.
#' @param prob the (lower bound on the ) probability of the resulting interval.
#'
#' @return a vector giving the lower and upper indices of the interval.
#'
#' @author Peter Hoff
#'
#'@export
hpInterval<-function(f,prob=1){ 

  f<-f/sum(f) 

  zfz<-c(0,f,0) 
  set<-which.max(zfz)  
  
  while( prob>sum(zfz[set]) + 1e-10){ 
    if(zfz[set[1]-1]>zfz[set[length(set)]+1]){ 
      set<-c(set[1]-1,set) } else {
      set<-c(set,set[length(set)]+1) } 
  } 
  c(set[1],set[length(set)])-1
}


