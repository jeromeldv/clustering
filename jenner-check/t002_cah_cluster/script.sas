/* Adapted from cours-20241002T144907Z-001/cours/pgm_P3_profilweb.txt, "Etape 5.1:
   Classification type CAH" (hierarchical clustering, Ward's method).
   The original step consumes wrk.cm_profilweb_recupacm_ech, which is built
   earlier in the same file by merging the PROC CORRESP (ACM) dimension
   coordinates back onto the sampled customer records on num_cli. Here that
   merged shape is supplied directly via DATALINES (num_cli plus six ACM
   dimension coordinates, dim1-dim6) so the CAH step itself — PROC CLUSTER
   with METHOD=WARD, sorted by number of clusters — runs unmodified against
   a small, self-contained sample. The author's later _SPRSQ_/_CCC_ elbow-
   point extraction is summarized here as a straight PROC PRINT of the
   cluster history instead, since those two diagnostic columns come from
   the sample's real 50,000-row scale and aren't meaningful on 20 rows. */

data cm_profilweb_recupacm_ech;
  length num_cli $8;
  input num_cli $ dim1 dim2 dim3 dim4 dim5 dim6;
datalines;
1 0.42 -0.11 0.08 0.15 -0.02 0.03
2 -0.35 0.22 -0.05 0.10 0.04 -0.01
3 0.51 -0.08 0.12 -0.09 0.06 0.02
4 -0.28 0.19 -0.14 0.07 -0.03 0.05
5 0.03 0.44 0.20 -0.11 0.02 -0.04
6 -0.47 -0.15 0.09 0.13 -0.05 0.01
7 0.39 -0.29 -0.10 0.06 0.03 -0.02
8 -0.12 0.33 0.17 -0.08 0.01 0.04
9 0.28 0.05 -0.22 0.14 -0.06 0.03
10 -0.41 -0.18 0.11 -0.05 0.04 -0.03
11 0.15 0.27 -0.09 0.19 -0.02 0.01
12 -0.33 0.02 0.24 -0.12 0.05 -0.02
13 0.46 -0.21 -0.07 0.08 -0.01 0.03
14 -0.09 0.38 0.13 -0.06 0.02 -0.05
15 0.21 -0.34 0.18 0.10 -0.04 0.02
16 -0.44 0.16 -0.11 0.05 0.03 -0.01
17 0.33 0.09 -0.19 0.12 -0.03 0.04
18 -0.19 -0.26 0.15 -0.09 0.06 -0.02
19 0.08 0.41 -0.16 0.07 -0.05 0.03
20 -0.31 -0.13 0.21 0.14 -0.02 0.01
;
run;

* CAH sur echantillon ;

proc cluster data=cm_profilweb_recupacm_ech method=ward outtree=cm_tree noprint ;
var dim1-dim6;
id num_cli;
run;

proc sort data = cm_tree ;by _ncl_ ;run;

*  cluster history, keyed by number of clusters remaining (_ncl_) -
   the same table the author reads _sprsq_/_ccc_ back out of to find
   the elbow point in the semipartial-R-squared curve;
proc print data=cm_tree;
where _ncl_<10 and _ncl_ ne 1;
var _ncl_ _name_ _parent_ _height_ _freq_;
run;
