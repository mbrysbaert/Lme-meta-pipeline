# False positives when only a FRACTION f of the units (participants or items) sees both levels of a factor.
# 60 participants x 40 items, each pair seen ONCE (so no participant-item pair ever sees both levels);
# participant and item intercept SD 40 ms, trial noise 100 ms, slope SD of the units 0 / 20 / 40 ms, true effect 0.
# Units that see one level are split evenly over the levels; units that see both have half their trials in each.
# Models: none = intercepts only; slope = + uncorrelated slope of the unit;
#         onelevel = crossed units keep the trials of one level (factor purely between units), intercepts only.
# Satterthwaite p (lmerTest), only computed when |t| > 1.9 (otherwise p > .05 for certain).
suppressMessages({library(lme4); library(lmerTest); library(parallel)})
a <- commandArgs(TRUE); R <- as.integer(a[1]); out <- a[2]
P <- 60; I <- 40; g <- expand.grid(p=1:P, i=1:I)
ctl <- lmerControl(calc.derivs=FALSE, check.conv.singular="ignore")
q <- function(e) suppressWarnings(suppressMessages(e))
sig <- function(m, fml, d) { b <- fixef(m)[["x"]]; se <- sqrt(vcov(m)[2,2])
  p <- if (abs(b/se) > 1.9) q(coef(summary(lmerTest::lmer(fml, d, control=ctl)))["x",5]) else 1
  c(b, se, p < .05) }
fN <- y~x+(1|p)+(1|i); fS <- y~x+(1|p)+(1|i)+(0+x|U)
cond <- expand.grid(f=c(0,.05,.10,.25,.5,1), sdS=c(0,20,40), side=c("participants","items"), stringsAsFactors=FALSE)
RNGkind("L'Ecuyer-CMRG"); set.seed(20261228)
run <- function(j) { cc <- cond[j,]; pp <- cc$side=="participants"
  n <- if (pp) P else I; u <- if (pp) g$p else g$i; o <- if (pp) g$i else g$p; k <- round(cc$f*n)
  both <- seq_len(n) <= k; lev <- numeric(n); lev[!both] <- rep(c(-.5,.5), length.out=n-k)
  x <- ifelse(both[u], ifelse((u+o)%%2==0,-.5,.5), lev[u])
  d <- data.frame(p=factor(g$p), i=factor(g$i), x=x, U=factor(u), y=0)
  keep <- !(both[u] & x != ifelse(u%%2==0,-.5,.5))
  gen <- function() 600+rnorm(P,0,40)[g$p]+rnorm(I,0,40)[g$i]+rnorm(n,0,cc$sdS)[u]*x+rnorm(nrow(g),0,100)
  d$y <- gen(); t0 <- q(lme4::lmer(fN,d,control=ctl)); tS <- if (k>0) q(lme4::lmer(fS,d,control=ctl)); tO <- if (k>0) q(lme4::lmer(fN,d[keep,],control=ctl))
  z <- do.call(rbind, mclapply(seq_len(R), function(r) { d$y <- gen()
    r0 <- sig(q(refit(t0,d$y)), fN, d); if (k==0) return(c(r0,NA,NA,NA,NA,r0))
    m <- q(refit(tS,d$y)); v <- as.data.frame(VarCorr(m)); sx <- v$sdcor[v$var1 %in% "x"]
    c(r0, sig(m,fS,d), sx, sig(q(refit(tO,d$y[keep])), fN, d[keep,])) }, mc.cores=2))
  cat(sprintf("%s f=%.2f sd=%d  none %.3f  slope %.3f  onelevel %.3f\n", cc$side, cc$f, cc$sdS, mean(z[,3]), mean(z[,6]), mean(z[,10])))
  data.frame(cc, rep=seq_len(R), z, row.names=NULL) }
D <- do.call(rbind, lapply(seq_len(nrow(cond)), run))
names(D)[-(1:4)] <- c("est_none","se_none","sig_none","est_slope","se_slope","sig_slope","sdhat_slope","est_onelevel","se_onelevel","sig_onelevel")
write.csv(D, out, row.names=FALSE)
