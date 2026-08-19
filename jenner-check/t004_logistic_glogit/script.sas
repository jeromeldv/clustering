/* Adapted from cours-20241002T144907Z-001/cours/pgm_P3_profilweb.txt, "Etape 6:
   Modelisation de la classification choisie: regression logistique generalisee".
   The original scores a generalized logit model of cluster membership on
   the customer segmentation variables (wrk.cm_profilweb_comp_nudyn). Here
   a small sample with the same categorical predictors — typ_client,
   montant_credit, anciennete, logmt, sitfam, tr_age, revfyr, assurance —
   plus a fabricated 3-level cluster outcome is supplied via DATALINES, so
   the PROC LOGISTIC CLASS/MODEL .../LINK=GLOGIT call runs unmodified. */

data cm_profilweb_comp_nudyn;
  length typ_client $35 montant_credit $17 anciennete $8 logmt $19 sitfam $19 tr_age $9 revfyr $12 assurance $17;
  input cluster typ_client & $35. montant_credit & $17. anciennete & $8. logmt & $19. sitfam & $19. tr_age & $9. revfyr & $12. assurance & $17.;
datalines;
1 Reserve_d_argent 5.]6000e-8000e] >24mois Locataire Marie Lorraine 2000a2999 assure
1 Reserve_d_argent 2.]1000e-3000e] >24mois Locataire Celibataire Aquitaine 1000a1499 assure
2 Credit_voiture 4.]3000e-6000e] >24mois AccessionPro Marie Lorraine 2000a2999 nonassure
1 Reserve_d_argent 4.]3000e-6000e] 6m-12m Locataire Celibataire Auvergne 1500a1999 assure
3 PasClient ? ? proprietaire Marie Centre 3000a3999 nonassure
2 Carte_partenaire 1.<=1000e -de6m LogeParents Celibataire NordPasDeCalais <1000 assure
1 Reserve_d_argent 7.>12000e 12-24m LogeEmployeur Divorce PoitouCharentes 5000etplus nonassure
2 Credit_voiture 3.]2000e-3000e] >24mois proprietaire Marie BasseNormandie 3000a3999 assure
1 Reserve_d_argent 2.]1000e-3000e] -de6m Locataire Veuf DOMTOM <1000 assure
3 PasClient ? 6m-12m LogeParents Celibataire HorsFrance 1000a1499 assure
1 Reserve_d_argent 5.]6000e-8000e] >24mois proprietaire Marie Lorraine 5000etplus assure
2 Carte_partenaire 1.<=1000e 12-24m Locataire Celibataire Centre 1500a1999 nonassure
2 Credit_voiture 4.]3000e-6000e] >24mois AccessionPro Divorce Aquitaine 2000a2999 assure
1 Reserve_d_argent 6.]8000e-12000e] >24mois proprietaire Marie NordPasDeCalais 5000etplus assure
3 PasClient ? ? LogeEmployeur NR PoitouCharentes ? nonassure
1 Reserve_d_argent 2.]1000e-3000e] -de6m Locataire Celibataire BasseNormandie 1000a1499 assure
2 Credit_voiture 3.]2000e-3000e] 6m-12m LogeParents Marie DOMTOM 1500a1999 assure
1 Reserve_d_argent 7.>12000e >24mois proprietaire Divorce HorsFrance 5000etplus nonassure
3 PasClient ? ? Locataire Celibataire Lorraine ? nonassure
2 Carte_partenaire 1.<=1000e 12-24m LogeEmployeur Veuf Centre <1000 assure
;
run;

* Etape 6: Modelisation de la classification choisie: regression logistique generalisee;

proc logistic data=cm_profilweb_comp_nudyn;
class typ_client montant_credit anciennete logmt sitfam tr_age revfyr assurance;
model cluster= typ_client montant_credit anciennete logmt sitfam tr_age revfyr assurance/link=glogit;
output out=cm_pred predprobs=(individual);
run;

proc print data=cm_pred (obs=10);
var cluster typ_client;
run;
