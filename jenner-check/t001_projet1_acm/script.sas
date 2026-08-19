/* Adapted from projet1.sas (repo root).
   Original read a hardcoded university UNC path via INFILE:
     '\\ad.univ-lille.fr\Etudiants\Homedir3\316050\Documents\M2\clustering\clustering\...\bdd_profilweb.txt'
   Here the same 14-column semicolon-delimited layout is supplied inline via
   DATALINES so the script is self-contained. All logic below — the recode
   step, the two PROC FREQ tables, the random sampling step, and the PROC
   CORRESP (ACM / multiple correspondence analysis) call — is unmodified
   from the author's script. The delimiter is inlined as the literal ';'
   here rather than routed through the author's `sep` variable (the value
   is the same either way; `sep` always holds ";" in the original). */

data profil_web_export;
         length  num_cli $8 connexion_mois $6 source_web $35 typ_client $35 montant_credit $17 activite $7 anciennete $8 utilisation_credit $8 logmt $19
                 sitfam $19 dept $24 tr_age $9 revfyr $12 assurance $17;

         infile datalines dlm=';' missover dsd;

         input num_cli connexion_mois source_web typ_client montant_credit activite anciennete utilisation_credit logmt sitfam dept tr_age revfyr assurance;
datalines;
1;3;Moteurs;Reserve d'argent;5.]6000e- 8000e];actif;>24 mois;+++;Locataire;Marie - Union libre;Lorraine;26-35 ans;2000 a 2999;credit assure
2;4;Liens Sponsorises;Reserve d'argent;2.]1000e- 3000e];actif;>24 mois;+++;Locataire;Celibataire;Aquitaine;26-35 ans;1000 a 1499;credit assure
3;1;Moteurs;Credit voiture;4.]3000e- 6000e];actif;>24 mois;+++;Accession pro;Marie - Union libre;Lorraine;26-35 ans;2000 a 2999;credit non assure
4;4;Moteurs;Reserve d'argent;4.]3000e- 6000e];actif;6m-12m;+++;Locataire;Celibataire;Auvergne;18-25 ans;1500 a 1999;credit assure
5;2;Webmails;Pas client ou ancien client;?;inactif;?;?;proprietaire;Marie - Union libre;Centre;46-55 ans;3000 a 3999;?
6;7-10;Affiliation et partenaires;Carte de credit enseigne partenaire;1.<=1000e;actif;- de 6m;-;Loge chez parents;Celibataire;Nord-Pas-de-Calais;18-25 ans;< 1000;credit assure
7;>20;Email marketing;Reserve d'argent;7.>12000e;actif;12-24m;++;Loge chez employeur;Divorce - separe;Poitou-Charentes;56-65 ans;5000 et plus;credit non assure
8;3;Moteurs;Credit voiture;3.]2000e- 3000e];actif;>24 mois;++;proprietaire;Marie - Union libre;Basse-Normandie;46-55 ans;3000 a 3999;credit assure
9;1;Sites affluents;Reserve d'argent;2.]1000e- 3000e];inactif;- de 6m;-;Locataire;Veuf;DOMTOM;>=76 ans;< 1000;?
10;4;Moteurs;Pas client ou ancien client;?;actif;6m-12m;+;Loge chez parents;Celibataire;Hors France;18-25 ans;1000 a 1499;credit assure
11;2;Webmails;Reserve d'argent;5.]6000e- 8000e];actif;>24 mois;+++;proprietaire;Marie - Union libre;Lorraine;56-65 ans;5000 et plus;credit assure
12;7-10;Moteurs;Carte de credit enseigne partenaire;1.<=1000e;actif;12-24m;+;Locataire;Celibataire;Centre;26-35 ans;1500 a 1999;credit non assure
13;1;Affiliation et partenaires;Credit voiture;4.]3000e- 6000e];actif;>24 mois;++;Accession pro;Divorce - separe;Aquitaine;46-55 ans;2000 a 2999;credit assure
14;>20;Moteurs;Reserve d'argent;6.]8000e- 12000e];actif;>24 mois;+++;proprietaire;Marie - Union libre;Nord-Pas-de-Calais;66-75 ans;5000 et plus;credit assure
15;3;Email marketing;Pas client ou ancien client;?;inactif;?;?;Loge chez employeur;NR;Poitou-Charentes;26-35 ans;?;?
16;4;Sites affluents;Reserve d'argent;2.]1000e- 3000e];actif;- de 6m;-;Locataire;Celibataire;Basse-Normandie;18-25 ans;1000 a 1499;credit assure
17;2;Moteurs;Credit voiture;3.]2000e- 3000e];actif;6m-12m;+;Loge chez parents;Marie - Union libre;DOMTOM;26-35 ans;1500 a 1999;credit assure
18;1;Webmails;Reserve d'argent;7.>12000e;actif;>24 mois;+++;proprietaire;Divorce - separe;Hors France;56-65 ans;5000 et plus;credit non assure
19;7-10;Moteurs;Pas client ou ancien client;?;inactif;?;?;Locataire;Celibataire;Lorraine;46-55 ans;?;?
20;3;Affiliation et partenaires;Carte de credit enseigne partenaire;1.<=1000e;actif;12-24m;-;Loge chez employeur;Veuf;Centre;66-75 ans;< 1000;credit assure
;
run;

data profil_web_export;
set profil_web_export;
if montant_credit='?' then montant_credit='? mt credit';
if anciennete='?' then anciennete='?mois';
if assurance='?' then assurance='?assu';
if revfyr='manquant' then revfyr='? revenu';
if activite='?' then activite='?acti';
run;


*Etape 2: Statistiques descriptives de la BDD (statistiques simples- croisees);

proc freq data=profil_web_export;table connexion_mois source_web typ_client montant_credit anciennete activite logmt sitfam tr_age revfyr assurance/missing;run;


proc freq data=profil_web_export;table typ_client*activite typ_client*montant_credit typ_client*anciennete typ_client*logmt typ_client*sitfam typ_client*tr_age typ_client*revfyr typ_client*assurance/missing chisq ;run;




*Etape 3: Creation echantillon prealable a l ACM ;

data profil_web_export;
set profil_web_export;
alea=uniform(0);
run;

proc sort data=profil_web_export;
by alea;
run;

data cm_profilweb_ech;
set profil_web_export (obs=10000);
run;


*Etape 4: ACM;

proc corresp data= cm_profilweb_ech  dimens=5 outc=cm_profilweb_recupacm /*noprint*/;
tables num_cli,/*connexion_mois source_web*/ typ_client montant_credit anciennete activite logmt sitfam tr_age revfyr assurance;
run;
