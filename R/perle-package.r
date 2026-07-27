#' Posterior Extended Rank Likelihood Estimation for Transformed Linear Models
#'  
#' Functions for rank-based parameter estimation, inference and prediction with transformed linear models
#' 
#' @name perle-package
#' 
#' @author Peter Hoff <peter.hoff@@duke.edu> 
#' 
#' @importFrom stats aggregate lm pnorm qnorm quantile rgamma rnorm runif sd supsmu
#' @importFrom graphics abline axis par points segments 
"_PACKAGE" 

#' @useDynLib perle, .registration = TRUE
#' @importFrom Rcpp sourceCpp
NULL

#' @title Seattle Rain Data
#'
#' @description Daily rainfall in Seattle and associated meteorological predictors
#'   from three neighboring grid points (north, west, and south) obtained from
#'   NASA POWER, spanning 10 years from January 2, 2016 to December 31, 2025.
#'   The predictors are one-day lagged values (i.e., measured the previous day),
#'   which is why the series begins on January 2 rather than January 1. All
#'   predictor variables have been transformed to standard normal scores; the
#'   response variable \code{rainfall} is in its original units (mm). Also 
#'   included are sine and cosine terms encoding day-of-year seasonality, and their
#'   interactions with the meteorological variables.
#'
#' @docType data
#' @keywords datasets
#' @format A matrix with 3652 rows (days) and 30 columns. The response variable
#'   \code{rainfall} is in mm; all other columns are standard normal scores of
#'   one-day lagged values from the previous day:
#' \describe{
#'   \item{rainfall}{Daily rainfall at the Seattle grid point (mm)}
#'   \item{nrain}{Previous-day rainfall at the north neighboring grid point (standard normal score)}
#'   \item{wrain}{Previous-day rainfall at the west neighboring grid point (standard normal score)}
#'   \item{srain}{Previous-day rainfall at the south neighboring grid point (standard normal score)}
#'   \item{nrhum}{Previous-day relative humidity at the north neighboring grid point (standard normal score)}
#'   \item{wrhum}{Previous-day relative humidity at the west neighboring grid point (standard normal score)}
#'   \item{srhum}{Previous-day relative humidity at the south neighboring grid point (standard normal score)}
#'   \item{nwind}{Previous-day wind speed at the north neighboring grid point (standard normal score)}
#'   \item{wwind}{Previous-day wind speed at the west neighboring grid point (standard normal score)}
#'   \item{swind}{Previous-day wind speed at the south neighboring grid point (standard normal score)}
#'   \item{sin}{Seasonal sine term: \eqn{\sin(2\pi \cdot \mathrm{day} / 365.25)}}
#'   \item{cos}{Seasonal cosine term: \eqn{\cos(2\pi \cdot \mathrm{day} / 365.25)}}
#'   \item{nrainXsin}{Interaction of \code{nrain} with \code{sin}}
#'   \item{wrainXsin}{Interaction of \code{wrain} with \code{sin}}
#'   \item{srainXsin}{Interaction of \code{srain} with \code{sin}}
#'   \item{nrhumXsin}{Interaction of \code{nrhum} with \code{sin}}
#'   \item{wrhumXsin}{Interaction of \code{wrhum} with \code{sin}}
#'   \item{srhumXsin}{Interaction of \code{srhum} with \code{sin}}
#'   \item{nwindXsin}{Interaction of \code{nwind} with \code{sin}}
#'   \item{wwindXsin}{Interaction of \code{wwind} with \code{sin}}
#'   \item{swindXsin}{Interaction of \code{swind} with \code{sin}}
#'   \item{nrainXcos}{Interaction of \code{nrain} with \code{cos}}
#'   \item{wrainXcos}{Interaction of \code{wrain} with \code{cos}}
#'   \item{srainXcos}{Interaction of \code{srain} with \code{cos}}
#'   \item{nrhumXcos}{Interaction of \code{nrhum} with \code{cos}}
#'   \item{wrhumXcos}{Interaction of \code{wrhum} with \code{cos}}
#'   \item{srhumXcos}{Interaction of \code{srhum} with \code{cos}}
#'   \item{nwindXcos}{Interaction of \code{nwind} with \code{cos}}
#'   \item{wwindXcos}{Interaction of \code{wwind} with \code{cos}}
#'   \item{swindXcos}{Interaction of \code{swind} with \code{cos}}
#' }
#' @source NASA Prediction of Worldwide Energy Resources (POWER) project,
#'   \url{https://power.larc.nasa.gov}
#' @name SeattleRain
#' @usage data(SeattleRain)
NULL


#' @title Income and Degree Data
#'
#' @description Data on personal income, educational attainment, and demographic
#'   characteristics from the 2024 General Social Survey (GSS). The dataset
#'   contains 1577 respondents and 23 variables. Income is recorded as an
#'   ordinal variable with 26 bins, described by the companion vector
#'   \code{incomeLevels}. All other variables except \code{age} are binary
#'   indicators.
#'
#' @docType data
#' @keywords datasets
#' @format
#' \describe{
#'   \item{IncomeByDegree}{A numeric matrix with 1577 rows and 23 columns:
#'     \describe{
#'       \item{income}{Ordinal income level, an integer from 1 to 26 corresponding
#'         to the income bins described in \code{incomeLevels}}
#'       \item{age}{Respondent age, rescaled as (age in years - 17) / 100}
#'       \item{sexMale}{Binary indicator: 1 if respondent is male, 0 otherwise}
#'       \item{raceWhite}{Binary indicator: 1 if respondent is white, 0 otherwise}
#'       \item{HS}{Binary indicator: 1 if highest degree attained is a high school
#'         diploma (reference category: no high school diploma)}
#'       \item{AD}{Binary indicator: 1 if highest degree attained is an associate's
#'         degree (reference category: no high school diploma)}
#'       \item{BD}{Binary indicator: 1 if highest degree attained is a bachelor's
#'         degree (reference category: no high school diploma)}
#'       \item{GD}{Binary indicator: 1 if highest degree attained is a graduate
#'         degree (reference category: no high school diploma)}
#'       \item{relig}{Binary indicator: 1 if primary major is religious studies,
#'         0 otherwise}
#'       \item{humanities}{Binary indicator: 1 if primary major is humanities,
#'         0 otherwise}
#'       \item{engineering}{Binary indicator: 1 if primary major is engineering,
#'         0 otherwise}
#'       \item{socsci}{Binary indicator: 1 if primary major is social science,
#'         0 otherwise}
#'       \item{homeec}{Binary indicator: 1 if primary major is home economics,
#'         0 otherwise}
#'       \item{mathsci}{Binary indicator: 1 if primary major is mathematics or
#'         statistics, 0 otherwise}
#'       \item{other}{Binary indicator: 1 if primary major is other or unclassified,
#'         0 otherwise}
#'       \item{hper}{Binary indicator: 1 if primary major is health, physical
#'         education, or recreation, 0 otherwise}
#'       \item{natsci}{Binary indicator: 1 if primary major is natural science,
#'         0 otherwise}
#'       \item{law}{Binary indicator: 1 if primary major is law, 0 otherwise}
#'       \item{pubaff}{Binary indicator: 1 if primary major is public affairs or
#'         policy, 0 otherwise}
#'       \item{biosci}{Binary indicator: 1 if primary major is biological science,
#'         0 otherwise}
#'       \item{medicine}{Binary indicator: 1 if primary major is medicine or
#'         health sciences, 0 otherwise}
#'       \item{educ}{Binary indicator: 1 if primary major is education,
#'         0 otherwise}
#'       \item{business}{Binary indicator: 1 if primary major is business,
#'         0 otherwise}
#'     }
#'     The major indicators (\code{relig} through \code{business}) are mutually
#'     exclusive and reflect the primary major of the respondent's highest degree.
#'     The reference category is no identified primary major (or no degree beyond
#'     high school). The degree indicators (\code{HS}, \code{AD}, \code{BD},
#'     \code{GD}) are also mutually exclusive.
#'   }
#'   \item{incomeLevels}{A character vector of length 26 giving the income bin
#'     labels corresponding to integer values 1 to 26 of the \code{income} column
#'     in \code{IncomeByDegree} (e.g., \code{incomeLevels[income]} returns the
#'     label for a given respondent).}
#' }
#' @source Smith, T. W., Davern, M., Freese, J., & Morgan, S. L. (2024).
#'   \emph{General Social Survey, 2024}. NORC at the University of Chicago.
#'   \url{https://gss.norc.org}
#' @name IncomeByDegree
#' @aliases IncomeByDegree incomeLevels
#' @usage data(IncomeByDegree)
NULL

#' @title Forced Expiratory Volume Data
#'
#' @description Data on forced expiratory volume (FEV) and person-level
#'   characteristics from a study of children and adolescents in East Boston,
#'   as reported in Rosner's \emph{Fundamentals of Biostatistics}. FEV is a
#'   standard measure of pulmonary function representing the volume of air a
#'   person can exhale forcefully in one second. The dataset is widely used as
#'   a pedagogical example in statistics and includes 654 observations and 6
#'   variables.
#'
#' @docType data
#' @keywords datasets
#' @format A matrix with 654 rows and 6 columns:
#' \describe{
#'   \item{fev}{Forced expiratory volume (liters)}
#'   \item{age}{Age of the respondent (years)}
#'   \item{height}{Height of the respondent (inches)}
#'   \item{male}{Binary indicator: 1 if respondent is male, 0 otherwise}
#'   \item{smoke}{Binary indicator: 1 if respondent is a current smoker,
#'     0 otherwise}
#'   \item{age2}{Age squared (years\eqn{^2}), included as a quadratic term
#'     to capture nonlinearity in the effect of age}
#' }
#' @source Rosner, B. \emph{Fundamentals of Biostatistics}. Cengage Learning.
#'   Data originally collected by Tager, I. B., Weiss, S. T., Rosner, B., &
#'   Speizer, F. E. (1979). Effect of parental cigarette smoking on the
#'   pulmonary function of children. \emph{American Journal of Epidemiology},
#'   110(1), 15--26. \doi{10.1093/oxfordjournals.aje.a112783}
#' @name FEV
#' @usage data(FEV)
NULL



