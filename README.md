# sql-ecommerce-analysis

Analisi di business su database pubblico OLIST (E-commerce marketplace) disponibile su Kaggle
<https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce?resource=download&select=olist_order_reviews_dataset.csv>

* Il progetto viene sviluppato con approccio SQL-first utilizzando PostgreSQL come database.

* Le query KPIs verranno convertite in VIEWS e sono progettate per poter essere utilizzate direttamente nei vari tool di BI.


## Project structure

```text
sql-ecommerce-analysis/
├── sql/
│   ├── schema.sql			# database schema
│	├── ERD.md				# entity relationship diagram
│	└── analysis/
│
├── .gitignore
├── LICENSE
└── README.md
```

## Database and schema
Il diagramma del database (ERD.md) mostra graficamente la composizione del database e le sue relazioni. Per la scrittura è stato utilizzato codice mermaid.

Lo schema del database risultante ricalca la stessa struttura del database originale.

Sono stati appositamente mantenuti gli stessi nomi di colonne per permettere un import riproducibile tramite psql.

Per evitare problemi di codifica nei testi, i file csv sono stati importati con l'encoding LATIN1.

## SQL analytics