/*===========================================================*
 *   PROJET : ANALYSE DES JEUNES NEET AU SENEGAL            *
 *   Source : Enquête ERI-ESI 2017 (ANSD/AFRISTAT)          *
 *   Définition BIT : Jeunes 15-24 ans ni en emploi,        *
 *                    ni en études, ni en formation          *
 *===========================================================*/


/*===========================================================*
 *   PARTIE 0 : PREPARATION DE L'ENVIRONNEMENT              *
 *===========================================================*/

*--- Installation des packages (nécessite connexion internet) ---*
*ssc install asdoc
*ssc install tabout

*--- Nettoyage mémoire ---*
capture clear
set more off
set dp comma

*--- Définition des répertoires ---*
*--- A ADAPTER : chemin du dossier de travail sur votre ordinateur ---*
global dirtrav "C:\chemin\vers\neet-senegal"
capture mkdir "$dirtrav"

capture mkdir "$dirtrav\dirdata"
capture mkdir "$dirtrav\dirdo"
capture mkdir "$dirtrav\diroutput"

global rdata   "$dirtrav\dirdata"
global rdo     "$dirtrav\dirdo"
global routput "$dirtrav\diroutput"

*--- Création du log file ---*
capture log close
log using "$routput\projet_NEET_2026.smcl", replace


/*===========================================================*
 *   PARTIE 1 : OUVERTURE ET FUSION DES BASES               *
 *===========================================================*/

*--- Ouverture de la base emploi ---*
use "$rdata\emploi_Tp.dta", clear

*--- Fusion avec la base individus ---*
rename m1 M1
sort hh1 hh2 M1
merge 1:1 hh1 hh2 M1 using "$rdata\individus_TP.dta"

*--- Garder uniquement les observations appariées ---*
drop if _merge != 3
drop _merge


/*===========================================================*
 *   PARTIE 2 : DETERMINATION DE L'EMPLOI                   *
 *===========================================================*/

*--- Population cible : jeunes de 15 à 24 ans ---*
gen popc = cond(m4>=15 & m4<=24, 1, 0)

*--- Etiquettes des variables clés ---*
label define lbl_sexe   1 "Homme" 2 "Femme"
label define lbl_milieu 1 "Urbain" 2 "Rural"
label define lbl_age    1 "15-19 ans" 2 "20-24 ans"
label values M3     lbl_sexe
label values MILIEU lbl_milieu

*--- Critère 1 : A travaillé au moins 1h dans les 7 derniers jours ---*
gen emp = cond(popc==1 & SE2==1, 1, 0)
replace emp = . if popc==0

*--- Comptage des activités SE3 (emplois informels déclarés) ---*
gen SE3 = 0
forvalues i = 1/9 {
    gen SE3_`i'_b = cond(SE3_`i'==1, 1, 0)
    replace SE3 = SE3 + SE3_`i'_b
}

*--- Critère 2 : Reversement des personnes avec activité informelle ---*
replace emp = cond(emp==0 & SE3>0, 1, emp)

*--- Critère 3 : Emploi non exercé pour raison valable (SE5<=4) ---*
replace emp = cond(emp==0 & SE4==1 & SE5<=4, 1, emp)

*--- Critère 4 : Reversement des femmes en congé maternité ---*
gen fmat = cond(m3E==2 & emp==0 & SE4==1 & SE5==6 & SE6B==1, 1, 0)
replace emp = cond(emp==0 & fmat==1, 1, emp)

*--- Critère 5 : Emploi non exercé avec délai de reprise <= 4 semaines ---*
replace emp = cond(emp==0 & SE4==1 & ///
              (SE5==5 | SE5==7 | SE5==9) & SE6A==1, 1, emp)


/*===========================================================*
 *   PARTIE 3 : DETERMINATION DU STATUT NEET                *
 *   Corrections appliquées :                               *
 *   - etude_unique : suppression condition FP6==2|3        *
 *     (dans ERI-ESI, M15==1 implique FP6==1)               *
 *   - emp_unique   : exclusion du double comptage emp_form  *
 *   - Toutes les variables : replace=. si popc==0           *
 *===========================================================*/

*--- Formation uniquement (en formation, pas à l'école, pas en emploi) ---*
gen form_unique = cond(popc==1 & emp==0 & FP6==1 & M15!=1, 1, 0)
replace form_unique = . if popc==0

*--- Études uniquement (à l'école, pas en emploi) ---*
*    NB : Dans ERI-ESI, M15==1 implique toujours FP6==1
*         On n'ajoute donc pas de condition sur FP6
gen etude_unique = cond(popc==1 & emp==0 & M15==1, 1, 0)
replace etude_unique = . if popc==0

*--- Emploi + formation (en emploi ET en formation, sans école) ---*
gen emp_form = cond(popc==1 & emp==1 & FP6==1 & M15!=1, 1, 0)
replace emp_form = . if popc==0

*--- Emploi uniquement (en emploi, sans école, sans formation) ---*
*    NB : On exclut emp_form pour éviter le double comptage
gen emp_unique = cond(popc==1 & emp==1 & ///
                 M15!=1 & FP6!=1 & emp_form==0, 1, 0)
replace emp_unique = . if popc==0

*--- Emploi + études/formation (en emploi ET à l'école ou en formation) ---*
gen emp_etude = cond(popc==1 & emp==1 & (M15==1 | FP6==1), 1, 0)
replace emp_etude = . if popc==0


*--- Variables non applicables dans cette base ---*
*    (car M15==1 implique FP6==1 : pas de distinction études/formation)
gen etude_form  = 0
gen etu_emp_form = 0
replace etude_form   = . if popc==0
replace etu_emp_form = . if popc==0

*--- NEET = ni emploi, ni études, ni formation ---*
gen neet = cond(popc==1 & emp==0 & M15!=1 & FP6!=1, 1, 0)
replace neet = . if popc==0

*--- Variable NEET en pourcentage ---*
gen neet100 = neet * 100

*--- Vérification : somme des statuts doit = 1 pour tous ---*
gen check_statuts = emp_unique + etude_unique + form_unique + ///
                    emp_etude  + emp_form     + neet
tab check_statuts if popc==1
* Objectif : 100% à check_statuts = 1
drop check_statuts


/*===========================================================*
 *   PARTIE 4 : IDENTIFICATION DES NEET CHOMEURS BIT        *
 *===========================================================*/

*--- Statut chômage initial : toute personne sans emploi ---*
gen chom = cond(emp==0, 1, 0)
replace chom = cond(popc==0, ., chom)

*--- Exclure ceux qui ne cherchent pas d'emploi ---*
replace chom = cond(chom==1 & SE7==2, 0, chom)

*--- Exclure ceux qui cherchent mais ne sont pas disponibles ---*
*    (disponibilité > 15 jours)
replace chom = cond(chom==1 & SE7==1 & (SE9==3 | SE9==4), 0, chom)

*--- Elargissement BIT : raisons involontaires + disponibilité immédiate ---*
replace chom = cond(chom==0 & SE7==2 & SE8<=9 & SE9<=2, 1, chom)

*--- NEET chômeurs BIT ---*
gen neet_chom = cond(popc==1 & chom==1 & neet==1, 1, 0)
replace neet_chom = . if popc==0


/*===========================================================*
 *   PARTIE 5 : VARIABLES DE DESAGREGATION                  *
 *===========================================================*/

*--- Groupe d'âge ---*
gen groupe_age = .
replace groupe_age = 1 if popc==1 & m4>=15 & m4<=19
replace groupe_age = 2 if popc==1 & m4>=20 & m4<=24
label values groupe_age lbl_age

*--- Variables NEET par sexe ---*
gen neethomme = cond(popc==1 & neet==1 & M3==1, 1, 0)
replace neethomme = . if popc==0

gen neetfemme = cond(popc==1 & neet==1 & M3==2, 1, 0)
replace neetfemme = . if popc==0

*--- Variables NEET par milieu ---*
gen neet_urbaine = cond(popc==1 & neet==1 & MILIEU==1, 1, 0)
replace neet_urbaine = . if popc==0

gen neet_rurale = cond(popc==1 & neet==1 & MILIEU==2, 1, 0)
replace neet_rurale = . if popc==0

*--- Variables NEET par sexe et milieu ---*
gen neet_urb_h = cond(popc==1 & neet==1 & MILIEU==1 & M3==1, 1, 0)
replace neet_urb_h = . if popc==0

gen neet_urb_f = cond(popc==1 & neet==1 & MILIEU==1 & M3==2, 1, 0)
replace neet_urb_f = . if popc==0

gen neet_rur_h = cond(popc==1 & neet==1 & MILIEU==2 & M3==1, 1, 0)
replace neet_rur_h = . if popc==0

gen neet_rur_f = cond(popc==1 & neet==1 & MILIEU==2 & M3==2, 1, 0)
replace neet_rur_f = . if popc==0


/*===========================================================*
 *   PARTIE 6 : DECLARATION DU PLAN DE SONDAGE              *
 *   - Grappe    : hh1                                       *
 *   - Poids     : weightemploy (poids individuel emploi)    *
 *   - Strate    : strate                                    *
 *   NB : On utilise weightemploy car le NEET est une        *
 *        caractéristique individuelle mesurée par le        *
 *        questionnaire individuel emploi                    *
 *===========================================================*/

svyset hh1 [pweight=weightemploy], strata(strate)

*--- Vérification du plan de sondage ---*
svydescribe

*--- Contrôle des poids manquants ---*
count if weightemploy==. & popc==1
* Doit retourner 0


/*===========================================================*
 *   PARTIE 7 : ANALYSES ET TABLEAUX PONDERES               *
 *===========================================================*/

/*-----------------------------------------------------------*
 *   7.1 TAUX GLOBAL DE NEET                                 *
 *   Obligatoire                                            *
 *-----------------------------------------------------------*/

svy: tab neet if popc==1

asdoc svy: tab neet if popc==1,                      ///
    title(Taux global de NEET - 15-24 ans)           ///
    save($routput\tableaux_NEET.doc) replace

*--- Effectifs extrapolés au niveau national ---*
svy: total neet if popc==1

/*-----------------------------------------------------------*
 *   7.2 NEET PAR SEXE                                       *
 *   Obligatoire                                             *
 *-----------------------------------------------------------*/

svy: tab M3 neet if popc==1, row

asdoc svy: tab M3 neet if popc==1,                   ///
    row                                              ///
    title(Taux de NEET par sexe)                     ///
    save($routput\tableaux_NEET.doc) append

*--- Effectifs extrapolés par sexe ---*
svy: total neet if popc==1, over(M3)

/*-----------------------------------------------------------*
 *   7.3 NEET PAR MILIEU DE RESIDENCE                        *
 *   Obligatoire                                             *
 *-----------------------------------------------------------*/

svy: tab MILIEU neet if popc==1, row

asdoc svy: tab MILIEU neet if popc==1,               ///
    row                                              ///
    title(Taux de NEET par milieu de residence)      ///
    save($routput\tableaux_NEET.doc) append

*--- Effectifs extrapolés par milieu ---*
svy: total neet if popc==1, over(MILIEU)

/*-----------------------------------------------------------*
 *   7.4 NEET PAR SEXE ET MILIEU                             *
 *   Recommandé                                             *
 *-----------------------------------------------------------*/

svy: tab M3 MILIEU if popc==1 & neet==1, row

asdoc svy: tab M3 MILIEU if popc==1 & neet==1,       ///
    row                                              ///
    title(Repartition des NEET par sexe et milieu)   ///
    save($routput\tableaux_NEET.doc) append

*--- Taux de NEET par sexe et milieu ---*
svy: mean neet if popc==1, over(M3 MILIEU)

/*-----------------------------------------------------------*
 *   7.5 NEET PAR GROUPE D'AGE                               *
 *   Validé : effectifs suffisants (>30 par cellule)         *
 *   15-19 ans : 566 412 | 20-24 ans : 560 716               *
 *-----------------------------------------------------------*/

*--- Taux par groupe d'âge ---*
svy: tab groupe_age neet if popc==1, row

asdoc svy: tab groupe_age neet if popc==1,           ///
    row                                              ///
    title(Taux de NEET par groupe d age)             ///
    save($routput\tableaux_NEET.doc) append

*--- NEET par groupe d'âge et sexe ---*
svy: tab M3 groupe_age if popc==1 & neet==1, row

asdoc svy: tab M3 groupe_age if popc==1 & neet==1,   ///
    row                                              ///
    title(NEET par groupe d age et sexe)             ///
    save($routput\tableaux_NEET.doc) append

*--- NEET par groupe d'âge et milieu ---*
svy: tab MILIEU groupe_age if popc==1 & neet==1, row

asdoc svy: tab MILIEU groupe_age if popc==1 & neet==1, ///
    row                                                ///
    title(NEET par groupe d age et milieu)             ///
    save($routput\tableaux_NEET.doc) append

/*-----------------------------------------------------------*
 *   7.6 NEET CHOMEURS SELON LE BIT                          *
 *   Recommandé (exigence BIT)                               *
 *-----------------------------------------------------------*/

*--- Taux global NEET chômeurs ---*
*--- Population active des jeunes 15-24 ans ---*
gen pop_active = cond(popc==1 & (emp==1 | chom==1), 1, 0)
replace pop_active = . if popc==0

*--- Taux global NEET chômeurs BIT (dénominateur correct : population active) ---*
svy: tab chom if pop_active==1

asdoc svy: tab chom if pop_active==1,                ///
    title(Taux global NEET chomeurs BIT)             ///
    save($routput\tableaux_NEET.doc) append

*--- NEET chômeurs par sexe ---*
svy: tab M3 neet_chom if popc==1, row

asdoc svy: tab M3 neet_chom if popc==1,              ///
    row                                              ///
    title(NEET chomeurs BIT par sexe)                ///
    save($routput\tableaux_NEET.doc) append

*--- NEET chômeurs par milieu ---*
svy: tab MILIEU neet_chom if popc==1, row

asdoc svy: tab MILIEU neet_chom if popc==1,          ///
    row                                              ///
    title(NEET chomeurs BIT par milieu)              ///
    save($routput\tableaux_NEET.doc) append

*--- NEET chômeurs par sexe et milieu ---*
svy: tab M3 MILIEU if popc==1 & neet_chom==1, row

asdoc svy: tab M3 MILIEU if popc==1 & neet_chom==1,  ///
    row                                              ///
    title(NEET chomeurs BIT par sexe et milieu)      ///
    save($routput\tableaux_NEET.doc) append

*--- NEET chômeurs par groupe d'âge ---*
svy: tab groupe_age neet_chom if popc==1, row

asdoc svy: tab groupe_age neet_chom if popc==1,      ///
    row                                              ///
    title(NEET chomeurs BIT par groupe d age)        ///
    save($routput\tableaux_NEET.doc) append


/*===========================================================*
 *   FERMETURE DU LOG FILE                                   *
 *===========================================================*/

log close
