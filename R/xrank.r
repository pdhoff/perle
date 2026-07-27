#' @title Extended Ranks
#' 
#' @description Returns the extended ranks of the values in a vector, or the extended ranks of the values of a vector among those of another vector. 
#' 
#' @param y1 a numeric vector.
#' @param y0 a numeric vector.
#' 
#' @return A two-column matrix with number of rows equal to the length of \code{y1}, giving the minimum and maximum rank of each element of \code{y1} among the other entries of \code{y1} (if \code{y0} is not provided) or among the entries of \code{y0} (if \code{y0} is provided). 
#' 
#' @author Peter Hoff
#' 
#' @export
xrank<-function(y1,y0=NULL){ 

  among<-!is.null(y0) 
  if(is.null(y0)){ y0<-y1 } 

  cbind( rank_min = 1     + apply(outer(c(y0),c(y1),"<"),2,sum),
         rank_max = among + apply(outer(c(y0),c(y1),"<="),2,sum) )  

}



#' @title Combine Extended Ranks
#' 
#' @description Returns the combined extended ranks of a vector y with the extended rank
#' of a new value ystar 
#' 
#' @param r a matrix of extended ranks of a vector
#' @param rstar the extended rank of a new value among the original vector
#' 
#' @return A two-column matrix of combined extended ranks. 
#' 
#' @author Peter Hoff
#' 
#' @export
xrankCombine<-function(r,rstar){ 
  if(rstar[1]==rstar[2]){ r[r>=rstar[1]]<-r[r>=rstar[1]]+1 }  
  if(rstar[1]!=rstar[2]){ 
    r[r[,1]>rstar[1],1]<-r[r[,1]>rstar[1],1]+1 
    r[r[,1]>=rstar[1],2]<-r[r[,1]>=rstar[1],2]+1
  } 
  rbind(r,rstar)  
}


























