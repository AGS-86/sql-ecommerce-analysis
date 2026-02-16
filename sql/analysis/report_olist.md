# OLIST – Business Analysis Report

Questo documento raccoglie le analisi sviluppate sul dataset OLIST,
organizzate per dominio analitico.

Ogni sezione segue lo stesso schema:
- Business Question
- Metriche utilizzate
- Assunzioni applicate
- Analisi dei risultati
- Evidenze principali
- Limiti e sviluppi futuri

---

# 1. Revenue Trend Analysis

## 1.1 Business Question
Come sta evolvendo il fatturato nel tempo?

## 1.2 Metriche utilizzate
- Total Revenue
- Number of Orders
- Average Order Value (AOV)
- MoM Growth
- QoQ Growth

## 1.3 Assunzioni applicate
- Utilizzo delle view curate nello schema `analytics`
- Inclusione dei soli record validi per KPI di vendita
- Esclusione di periodi parziali (01/01/2017 – 01/09/2018)

## 1.4 Dashboard Overview
### 1.4.1
#### **Trend overview raggruppato per trimestri**

![Trend Overview](img/trend_overview_quarter.png)

### 1.4.2
#### **Trend overview raggruppato per mesi**

![Trend Overview](img/trend_overview_month.png)

## 1.5 Evidenze principali
Dalle dashboard di cui sopra l’analisi evidenzia una crescita progressiva del fatturato nel periodo considerato. Tale crescita è più marcata nel 2017 per poi stabilizzarsi nel 2018. Non sono evidenti stagionalità, la descrescita mostrata nell'ultimo trimestre del 2018 è dovuta alla mancanza di dati relativa all'ultimo mese del trimestre.  

La crescita del fatturato è guidata dalla crescita del numero di ordini che mostra una tendenza crescente di pari passo con il fatturato. 

La media del valore degli ordini AOV mostra una variabilità di circa il 10% all'interno del periodo, confermando una crescita del fatturato guidata dalla crescita degli ordini. Tale variabilità richiede un’analisi approfondita del mix prodotti e delle dinamiche di pricing.

## 1.6 Limiti dell’analisi
L'analisi mostra dei limiti dovuti principalmente al periodo analizzato, troppo corto per determinare se la crescita e successiva stabilizzazione sia strutturale o guidata da politiche di marketing sui prezzi/prodotti.

---
