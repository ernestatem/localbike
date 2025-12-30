# Local Bike – Analytics Engineering Case

## Contexte

Local Bike est une entreprise spécialisée dans la vente de vélos, implantée dans trois villes aux États-Unis : Santa Cruz, Baldwin et Rowlett.  
L’objectif de ce projet est de mettre en place le premier socle data de l’entreprise afin de mieux piloter la performance commerciale et d’accompagner les équipes opérations dans leurs décisions.

Ce projet est réalisé dans le cadre du **cas final Analytics Engineer (DataBird)**.

---

## Objectifs

- Définir des axes d’analyse pertinents pour le pilotage de l’activité
- Modéliser les données dans BigQuery à l’aide de dbt
- Mettre en place des tests de qualité et une documentation claire
- Produire des tables prêtes à être consommées par un outil de BI
- Construire un premier dashboard orienté performance commerciale

---

## Axes d’analyse

1. **Performance commerciale**
   - Chiffre d’affaires net
   - Nombre de commandes
   - Panier moyen
2. **Produits**
   - Analyse de la performance par produit
3. **Magasins**
   - Comparaison des performances entre points de vente
4. **Remises**
   - Montant total des remises
   - Analyse de leur impact sur le chiffre d’affaires
5. **Stocks**
   - Préparation à l’analyse des risques de rupture via la couche intermediate

---

## Architecture & modélisation

Le projet suit une logique de **modélisation en médaillon**, adaptée à dbt :

- **Bronze (Sources)** : données brutes chargées dans BigQuery  
- **Silver (Staging & Intermediate)** :
  - Staging (`stg_*`) : typage, nettoyage léger, standardisation
  - Intermediate (`int_*`) : jointures, règles métier, indicateurs calculés
- **Gold (Marts)** : tables prêtes pour la BI et les KPI métiers

---

## Structure du projet
models/
├── staging/
├── intermediate/
│ ├── int_order_items_enriched.sql
│ ├── int_orders_enriched.sql
│ └── int_stock_enriched.sql
├── marts/
│ ├── fct_sales.sql
│ └── mart_ops__daily_store_kpis.sql


---

## Modèles clés

### int_order_items_enriched
- Grain : ligne de commande (order_id, item_id)
- Calculs principaux :
  - prix unitaire
  - revenu brut et net
  - montant des remises

### fct_sales
- Table de faits centrale des ventes
- Source de vérité pour toutes les analyses de revenu

### mart_ops__daily_store_kpis
- KPIs journaliers par magasin :
  - chiffre d’affaires net
  - nombre de commandes
  - panier moyen
  - montant total des remises

---

## Qualité des données & tests

- Tests `not_null` et `unique` sur les clés
- Tests de valeurs autorisées sur les statuts métier
- Tests pensés pour respecter les réalités métier (retours, commandes non expédiées)

---

## Documentation

La documentation dbt permet de visualiser :
- le lineage des modèles
- les descriptions des tables et colonnes
- les règles de qualité appliquées

Commandes bash :
dbt docs generate
dbt docs serve

## Exécution du projet
Installation des dépendances :
dbt deps

Construction complète du projet :
dbt build

Construction des marts uniquement :
dbt build --select marts

## Améliorations possibles
- Ajout d’un mart dédié à l’analyse des risques de stock
- Enrichissement produit (catégories, marques)
- Ajout de filtres dynamiques (dates, magasins) dans le dashboard BI

## Conclusion
Ce projet met en place un socle Analytics Engineering robuste, évolutif et orienté métier.
Il fournit à Local Bike des données fiables et exploitables pour piloter la performance commerciale et soutenir les décisions opérationnelles.