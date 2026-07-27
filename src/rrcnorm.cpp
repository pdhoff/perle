#include <Rcpp.h>
using namespace Rcpp;

// [[Rcpp::export]]
NumericVector rrcnorm(NumericVector z, NumericVector mu, List levelSets) {
  
  int K = levelSets.size();
  NumericVector z_new = clone(z);
  
  GetRNGstate();
  
  for (int k = 0; k < K; k++) {
    
    IntegerVector idx = levelSets[k];  // 1-based indices from R
    int nk = idx.size();
    
    // lower bound: max of z_new in group k-1 (already updated)
    double lb = R_NegInf;
    if (k > 0) {
      IntegerVector prev = levelSets[k-1];
      for (int j = 0; j < prev.size(); j++) {
        double val = z_new[prev[j] - 1];
        if (val > lb) lb = val;
      }
    }
    
    // upper bound: min of z_new in group k+1 (not yet updated)
    double ub = R_PosInf;
    if (k < K - 1) {
      IntegerVector next_grp = levelSets[k+1];
      for (int j = 0; j < next_grp.size(); j++) {
        double val = z_new[next_grp[j] - 1];
        if (val < ub) ub = val;
      }
    }
    
    // draw truncated normals for group k
    for (int j = 0; j < nk; j++) {
      int i = idx[j] - 1;  // convert to 0-based
      double a = R::pnorm(lb, mu[i], 1.0, 1, 0);
      double b = R::pnorm(ub, mu[i], 1.0, 1, 0);
      double u = R::unif_rand();
      z_new[i] = R::qnorm(a + u * (b - a), mu[i], 1.0, 1, 0);
    }
  }
  
  PutRNGstate();
  
  return z_new;
}
