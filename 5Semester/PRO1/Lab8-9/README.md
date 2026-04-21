# Lab 8-9 — Association Rule Mining

## Topic
Association rule mining on a grocery transactions dataset. Implements Apriori and FPGrowth algorithms, analyzes frequent itemsets, and benchmarks both algorithms at different support thresholds.

## Files

| File | Description |
|---|---|
| `Lab8_9_AssociationMining_S.ipynb` | Main notebook — all tasks solved |
| `Transactions.csv` | Grocery transactions dataset (9,835 transactions, 175 products) |
| `Cw8_Association_Apriori_2024.pdf` | Lab task sheet — Apriori algorithm |
| `Cw9_Clustering_2024.pdf` | Lab task sheet — Clustering |

## Tasks Summary

| Task | Description | Result |
|---|---|---|
| 1 | Install mlxtend library | — |
| 2 | Transform transaction data to binary format (TransactionEncoder) | — |
| 3 | Generate frequent itemsets (min_support=0.2) | 20 itemsets found |
| 4 | Generate association rules (lift, confidence, conviction) | — |
| 5 | Load real transaction data, analyze top products | Whole milk: 2,512 transactions (25.5%) |
| 6 | Preprocess: strip whitespace, binary encoding | — |
| 7 | Identify frequent and rare products | — |
| 8 | 2-element and 3-element frequent itemsets | — |
| 9 | Association rules with confidence threshold | — |
| 10 | Apriori vs. FPGrowth performance comparison | FPGrowth faster at low support values |

## Libraries
`pandas`, `matplotlib`, `mlxtend`
