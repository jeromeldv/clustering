/* Adapted from cours-20241002T144907Z-001/cours/pgm_P3_profilweb.txt, "Etape 5.2:
   Classification type Nuees Dynamiques" (k-means-style clustering).
   The original runs PROC FASTCLUS on wrk.cm_profilweb_recupacm (the ACM
   dimension coordinates for the full sample). Here that shape is supplied
   directly via DATALINES (num_cli plus six ACM dimension coordinates,
   dim1-dim6) so the PROC FASTCLUS call — MAXCLUSTERS=6, VAR dim1-dim6,
   ID num_cli — runs unmodified against a small sample. The output cluster
   variable is named "clust" here (the original names it "cluster", which
   is also the option's own documented default) to match the naming the
   same author uses for the mixte-method section further down pgm_P3. */

data cm_profilweb_recupacm;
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

* Nuees dynamiques sur echantillon ;

proc fastclus data=cm_profilweb_recupacm maxclusters=6 out=cm_profilweb_nudyn
              cluster=clust noprint;
     var dim1-dim6;
    id num_cli;
run;

proc freq data=cm_profilweb_nudyn;
table clust;
run;
