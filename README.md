# sql-ecommerce-analysis

Analisi di business su database pubblico OLIST (E-commerce marketplace) con l’obiettivo di esplorare trend di vendita e relazione tra performance logistica ed esperienza cliente.

Il database è disponibile su Kaggle
<https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce?resource=download&select=olist_order_reviews_dataset.csv>

* Il progetto viene sviluppato con approccio SQL-first utilizzando PostgreSQL come database.

* Le query KPIs verranno convertite in VIEWS e sono progettate per poter essere utilizzate direttamente nei vari tool di BI.


## Project structure

```text
sql-ecommerce-analysis/
├── sql/
│   ├── schema.sql			                    # database schema
│	├── ERD.md				                    # entity relationship diagram
│	└── analysis/
│       ├── img/                                # screenshot usati nei report
│       │   ├── trend_overview_month.png
│       │   ├── trend_overview_quarter.png
│       │   └── ...
│       ├── kpi/
│       │   └── trend_analysis.sql
│       ├── report_trend_overview.md
│       ├── README.md                           # descrizione delle analisi e delle assunzioni
│       ├── data_quality.sql                    # data quality exploration + funnel loss report
│       └── views.sql                           #view curate con flag di controllo + view kpi ready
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

### Data Quality step

Prima di effettuare analisi sui KPI viene analizzato il database sotto il profilo qualitativo.

* Verifica della numerosità dei record nelle tabelle di fatto

* Analisi della distribuzione degli ordini per stato

* Controllo della coerenza logica delle date utilizzate nelle analisi di spedizione

* Validazione dei valori numerici utilizzati nelle analisi quantitative

* Verifica di unicità delle chiavi e cardinalità delle relazioni

* Analisi preliminare delle metriche derivate per individuare eventuali outlier

Inoltre, per l’analisi logistica, è stato introdotto un loss report strutturato come funnel sequenziale, volto a quantificare l’impatto di ciascuna regola di qualità applicata al dataset.

Questo approccio consente di sviluppare KPI coerenti, riproducibili e basati su assunzioni esplicitamente verificate.

### Creazione dello schema analytics e delle view

E' stato creato uno schema dedicato `analytics` nel database per facilitare l'assegnazione di permessi e definire in maniera più pulita l'utilizzo del database

Sono state create le view curate arrichite dei flag di controllo come evidenziati nel funnel di data_quality.

Sono state create due view ottimizzate per i kpi realativamente alle tabelle di `orders` e `reviews`

### KPI Layer & Trend Analysis

E' stata creata la `cartella sql/analysis/kpi/` contenente le query SQL utilizzate per il calcolo delle principali metriche di business (Revenue, Orders, AOV, Growth).

Questa separazione consente di distinguere tra:

* layer strutturale (schema e view curate)

* controlli di qualità (data_quality)

* query analitiche finali orientate al business

È stato inoltre creato un report dedicato (sql/analysis/report_olist.md) che documenta progressivamente le analisi sviluppate, includendo:

* business question

* metriche utilizzate

* assunzioni applicate

* interpretazione dei risultati

Le visualizzazioni Power BI non sono incluse nel repository per ragioni di dimensione e portabilità del file; nel report vengono invece forniti screenshot esplicativi delle dashboard, così da garantire chiarezza espositiva e riproducibilità dell’analisi.

