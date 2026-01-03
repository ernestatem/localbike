# Local Bike – Analytics Engineering Case

## Contexte

Local Bike est une entreprise spécialisée dans la vente de vélos, implantée dans trois villes aux États-Unis : Santa Cruz, Baldwin et Rowlett.  
L’objectif de ce projet est de mettre en place le premier socle data de l’entreprise afin de mieux piloter la performance commerciale et d’accompagner les équipes opérations dans leurs décisions.

Ce projet est réalisé dans le cadre du **cas final Analytics Engineer (DataBird)**.

---

## 🎯 Objectif du projet

Ce projet a pour objectif de mettre en place un **socle Analytics Engineering complet**, de la donnée brute jusqu’à la **Business Intelligence**, afin de permettre le pilotage de l’activité de l’entreprise *LocalBike*.

Le travail couvre :
- la modélisation analytique avec **dbt Core**
- la mise en place de **tests et documentation**
- l’exposition des données via des **marts BI**
- la création de **dashboards Metabase**
- une **pipeline CI/CD** pour garantir la qualité en continu

Le projet est conçu pour être **lisible, testable et reviewable** (peer review).

---

## 🧱 Stack technique

- **Data Warehouse** : BigQuery  
- **Transformation** : dbt Core  
- **Orchestration / CI-CD** : GitHub Actions  
- **BI / Dataviz** : Metabase  
- **Versioning** : Git & GitHub  

---

## 🗂️ Architecture & modélisation

Le projet suit une **modélisation en médaillon** :

### 🔹 Staging (`stg_*`)
- Typage des colonnes
- Renommage explicite
- Nettoyage léger

### 🔹 Intermediate (`int_*`)
- Jointures
- Logique métier
- Calculs intermédiaires (revenu, statuts, délais, stock enrichi)

### 🔹 Marts (`mart_*`, `fct_*`)
- Tables prêtes pour la BI
- KPI stables et réutilisables
- Aucune logique complexe côté BI

---

## 📁 Structure du projet

models/
├── staging/
├── intermediate/
├── marts/
│ ├── fct_sales.sql
│ ├── mart_ops__daily_store_kpis.sql
│ ├── mart_product__performance.sql
│ └── mart_inventory__stock_risk.sql

---

## 📊 Marts principaux

### `fct_sales`
- Table de faits centrale des ventes
- Grain : `order_id × item_id`
- Source de vérité pour le revenu, les quantités et les remises

### `mart_ops__daily_store_kpis`
- KPI journaliers par magasin
- CA net, commandes, panier moyen, remises

### `mart_product__performance`
- Performance produit **all-time** et sur une **fenêtre de 30 jours ancrée**
- KPI : ventes, retours, remises, revenu

### `mart_inventory__stock_risk`
- Analyse du risque de rupture de stock
- Couverture estimée (`days_of_cover`)
- Classification du risque : `critical / high / medium / low`

---

## 🧪 Qualité & tests

- Tests `not_null`, `unique`
- Tests de plages (`accepted_range`)
- Tests de valeurs métier (`accepted_values`)
- Tous les tests sont exécutés via :
      bash
      dbt build

![alt text](image-3.png)

## 📚 Documentation & lineage

La documentation dbt permet :
- d’explorer les modèles et colonnes
- de visualiser le lineage complet (sources → marts)

![alt text](image-2.png)

Commandes :
   dbt docs generate
   dbt docs serve

## 📈 Business Intelligence — Metabase

Les dashboards Metabase sont construits exclusivement à partir des marts dbt.

Dashboard : LocalBike — Ops & Performance
🔹 Vue performance
- Chiffre d’affaires net
- Nombre de commandes
- Panier moyen
- Montant des remises
- Évolution du CA dans le temps
- CA par magasin

🔹 Vue produits
- Top 10 produits par CA (fenêtre 30 jours ancrée)

🔹 Vue stock & risque
- Produits à risque par magasin
- Table actionnable de réassort

📸 Captures du dashboard : 
![alt text](image.png)
![alt text](image-1.png)

## 🔁 CI/CD & production

CI (Pull Request)
- Déclenchée sur chaque PR
   Exécute :
      dbt deps
      dbt build
- Bloque la PR en cas d’échec

## 🧪 Reproduire le projet
   dbt deps
   dbt build
   dbt docs generate
   dbt docs serve

## ✅ Conclusion
Ce projet met en place un pipeline Analytics Engineering complet, allant de la donnée brute à la prise de décision métier, avec un fort accent sur :
- la qualité
- la lisibilité
- la robustesse
- et la collaboration (peer review)

Il constitue une base solide et évolutive pour des analyses futures.