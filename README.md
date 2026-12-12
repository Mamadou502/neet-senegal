# NEET youth in Senegal: a profile by sex (ERI-ESI 2017)

[Français](README.fr.md) | **English**

Labour statistics project (Stata), ENSAE Pierre Ndiaye, Dakar, March 2026.
Group work: Seynabou DIALLO, **Ahamed MAMADOU ABDOUL-KARIM**, Léonce Yannick Mahounan AMOULE. Supervisor: Mr Jean Rodrigue MALOU (ANSD).

## Question

How many young people aged 15 to 24 are not in employment, education or training (NEET, ILO definition), and who are they?

## Data

Regional Integrated Survey on Employment and the Informal Sector (**ERI-ESI 2017**, ANSD / AFRISTAT): **22,725 young people** aged 15 to 24, two-stage stratified area sample.

## Approach

1. Merge of the employment and individual files.
2. **Employment rebuilt following ILO criteria**: at least one hour of work, declared informal activities, justified temporary absences, maternity leave, time before returning to work.
3. Mutually exclusive statuses (employment only, education, training, employment + training, NEET), with a check that every young person has exactly one status:

$$\text{NEET}_i = \mathbb{1}\big[  15 \le \text{age}_i \le 24  \quad \text{ and }  \quad \text{not employed}_i  \quad \text{ and }  \quad \text{not in education}_i  \quad \text{ and }  \quad \text{not in training}_i  \big]$$

4. ILO unemployment (without work, actively seeking and available), then unemployed NEET.
5. **Survey design** declared (`svyset`: clusters, strata, individual weights) and weighted estimates by sex, area, age group and their combinations. For a group $G$:

$$\widehat{\text{NEET rate}}_G = \frac{\sum_{i \in G} w_i  \text{NEET}_i}{\sum_{i \in G} w_i}$$

where $w_i$ is the survey weight of young person $i$. Confidence intervals account for clusters and strata.

## Main results

- **37.4%** of young people aged 15-24 are NEET, about 1.1 million young people.
- **45.3%** of young women against **29.7%** of young men; women make up almost 60% of NEET youth.
- **55.8%** of young rural women are NEET, against 23.8% of young urban men.
- Only **5.7%** of young people are unemployed NEET: most NEET youth are not looking for work (inactivity, domestic work).

## Repository contents

```
code/neet_eri_esi.do                  full Stata program
rapport/Rapport_NEET_Senegal.pdf      written report (in French)
rapport/Presentation_NEET_Senegal.pdf presentation slides (in French)
```

## Data

The ERI-ESI microdata are not included: they are distributed by ANSD under terms of use. Once obtained, change the `global dirtrav` line at the top of the program.
