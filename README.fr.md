# Les jeunes NEET au Sénégal : profil selon le sexe (ERI-ESI 2017)

**Français** | [English](README.md)

Projet de statistique du travail (Stata), ENSAE Pierre Ndiaye de Dakar, mars 2026.
Travail de groupe : Seynabou DIALLO, **Ahamed MAMADOU ABDOUL-KARIM**, Léonce Yannick Mahounan AMOULE. Encadrement : M. Jean Rodrigue MALOU (ANSD).

## Question

Combien de jeunes de 15 à 24 ans ne sont ni en emploi, ni en études, ni en formation (NEET, définition du BIT), et qui sont-ils ?

## Données

Enquête Régionale Intégrée sur l'Emploi et le Secteur Informel (**ERI-ESI 2017**, ANSD / AFRISTAT) : **22 725 jeunes** de 15 à 24 ans, sondage aréolaire stratifié à deux degrés.

## Démarche

1. Fusion des bases emploi et individus.
2. **Reconstruction de l'emploi selon les critères du BIT** : travail d'au moins une heure, activités informelles déclarées, absences temporaires justifiées, congé maternité, délai de reprise.
3. Statuts exclusifs (emploi seul, études, formation, emploi + formation, NEET), avec contrôle que chaque jeune a exactement un statut :

$$\text{NEET}_i = \mathbb{1}\big[  15 \le \text{âge}_i \le 24  \quad \text{ et }  \quad \text{non emploi}_i  \quad \text{ et }  \quad \text{non études}_i  \quad \text{ et }  \quad \text{non formation}_i  \big]$$

4. Chômage au sens du BIT (sans emploi, en recherche active et disponible), puis NEET chômeurs.
5. Déclaration du **plan de sondage** (`svyset` : grappes, strates, poids individuels) et estimations pondérées par sexe, milieu, groupe d'âge et leurs croisements. Pour un groupe $G$ :

$$\widehat{\text{Taux NEET}}_G = \frac{\sum_{i \in G} w_i  \text{NEET}_i}{\sum_{i \in G} w_i}$$

où $w_i$ est le poids de sondage du jeune $i$. Les intervalles de confiance tiennent compte des grappes et des strates.

## Principaux résultats

- **37,4 %** des jeunes de 15-24 ans sont NEET, soit environ 1,1 million de jeunes.
- **45,3 %** chez les femmes contre **29,7 %** chez les hommes ; les femmes représentent près de 60 % des NEET.
- **55,8 %** des jeunes femmes rurales sont NEET, contre 23,8 % des jeunes hommes urbains.
- Seulement **5,7 %** des jeunes sont des NEET chômeurs : la plupart des NEET ne cherchent pas d'emploi (inactivité, travail domestique).

## Contenu du dépôt

```
code/neet_eri_esi.do                  programme Stata complet
rapport/Rapport_NEET_Senegal.pdf      rapport écrit
rapport/Presentation_NEET_Senegal.pdf diaporama de soutenance
```

## Données

Les microdonnées de l'ERI-ESI ne sont pas incluses : elles sont diffusées par l'ANSD sous conditions. Après les avoir obtenues, modifiez la ligne `global dirtrav` au début du programme.
