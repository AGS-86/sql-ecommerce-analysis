# Analisi SQL – Data Quality

Questa sezione del progetto è dedicata alla valutazione della **qualità dei dati** prima dello sviluppo delle analisi KPI.

L’obiettivo non è modificare il database originale, ma **comprendere struttura, completezza e coerenza dei dati**, così da poter definire regole di analisi chiare, riproducibili e motivate.

---

## Scopo

La fase di data quality precede qualsiasi analisi di business e serve a:

- valutare la numerosità e la copertura dei dati
- individuare anomalie strutturali o logiche
- verificare la correttezza delle relazioni tra le tabelle
- supportare le assunzioni utilizzate nelle KPI analysis
- prevenire risultati distorti dovuti a errori nei dati di origine

Tutte le verifiche vengono eseguite **in sola lettura**, senza alterare le tabelle originali.

---

## Tabelle analizzate

Le verifiche di qualità si concentrano sulle principali tabelle dei fatti:

- `orders`
- `order_items`
- `reviews`

---

## Controlli di data quality effettuati

Il file `data_quality.sql` include le seguenti categorie di controlli.

### 1. Conteggio record e copertura
- Conteggio delle righe per ciascuna tabella
- Numero di ordini distinti coperti da `order_items` e `reviews`
- Verifica della copertura delle relazioni tra le tabelle

### 2. Distribuzione degli stati degli ordini
- Distribuzione degli ordini per `order_status`
- Frequenze assolute e percentuali sul totale

### 3. Copertura temporale e analisi dei NULL
- Periodo temporale coperto dal dataset
- Analisi dei valori NULL sulle principali colonne temporali:
  - data di acquisto
  - data di approvazione
  - date di consegna (carrier e customer)
  - data stimata di consegna
- Quantificazione dell’incidenza dei NULL per ciascun campo

### 4. Validazione dei campi numerici
- Analisi dei campi quantitativi nella tabella `order_items`:
  - `price`
  - `freight_value`
- Verifica di:
  - valori NULL
  - valori negativi
  - valori pari a zero
- Analisi preliminare delle distribuzioni tramite percentili

### 5. Chiavi e unicità
- Verifica dell’assenza di valori NULL nella chiave `order_id`
- Controllo di eventuali duplicazioni della chiave primaria nella tabella `orders`

### 6. Cardinalità delle relazioni
- Numero di item per ordine
- Distribuzione del numero di recensioni per ordine (0 / 1 / più di 1)

### 7. Coerenza temporale
- Verifica della coerenza logica tra le date:
  - approvazione vs acquisto
  - consegna vs approvazione
  - data stimata vs acquisto
- Individuazione di ordini con stato `delivered` ma data di consegna mancante

### 8. Analisi preliminare delle metriche derivate
- Esplorazione delle metriche temporali derivate:
  - delivery time
  - handling time
  - delivery delay
- Valutazione delle distribuzioni per individuare possibili outlier

---

## Note sulle assunzioni analitiche

I risultati di questi controlli vengono utilizzati per:

- motivare i filtri applicati nelle analisi KPI
- definire regole di validità sui dati temporali
- identificare la necessità di trattare outlier o valori incoerenti

In questa fase **non vengono applicate esclusioni definitive**: le regole di qualità saranno successivamente quantificate e documentate nelle analisi tramite controlli espliciti.

---

## Evidenze emerse dalla fase di data quality

L’analisi preliminare ha evidenziato alcuni aspetti rilevanti:

- Tra i diversi stati dell’ordine, gli ordini con stato `delivered` rappresentano oltre il 97% delle osservazioni, giustificando la scelta di focalizzare l’analisi su tale sottoinsieme.
- Una quota trascurabile di ordini con stato `delivered` presenta `order_delivered_customer_date` NULL.
- Sono presenti diversi casi in cui la data di consegna risulta precedente alla data di approvazione.
- Le distribuzioni di `delivery_time` mostrano code lunghe, con valori estremamente elevati rispetto alla mediana.
- È presente una quota limitata di ordini con order_estimated_delivery_date NULL, variabile necessaria per il calcolo del ritardo di consegna.

Queste evidenze hanno motivato la costruzione di un **funnel sequenziale**, volto a quantificare l’impatto di ciascuna regola di esclusione.

---

# SQL Analysis – KPI & Semantic Layer

Questa sezione contiene le analisi SQL sviluppate sul dataset OLIST e la definizione del layer semantico utilizzato per il calcolo dei KPI.

L’obiettivo è separare in modo chiaro:

- dati originali (raw tables)
- controlli di qualità
- layer semantico (view curate)
- view ottimizzate per i KPI



## Struttura logica

L’architettura del progetto segue il seguente schema:

RAW TABLES → DATA QUALITY → CURATED VIEWS → KPI VIEWS

### 1. Data Quality

Il file `data_quality.sql` contiene:

- verifiche strutturali sulle tabelle dei fatti
- analisi di completezza (NULL rate)
- controlli di coerenza temporale
- analisi preliminare delle distribuzioni
- loss report strutturato come funnel sequenziale per la KPI logistica

Il funnel misura in modo trasparente l’impatto delle regole di esclusione sugli ordini utilizzati nelle analisi di delivery.

---

## Semantic Layer – Schema `analytics`

È stato creato uno schema dedicato `analytics` per:

- separare il layer analitico dalle tabelle raw
- migliorare leggibilità e manutenibilità
- facilitare eventuali assegnazioni di permessi

All’interno dello schema sono state definite:

### 1. View curate (row-level)

Le view curate non eliminano dati, ma:

- arricchiscono le tabelle con metriche derivate
- introducono flag di qualità e validità
- rendono esplicite le assunzioni utilizzate nelle analisi

#### `analytics.v_orders_curated`
Include:
- metriche logistiche (delivery_time, delivery_delay, handling_time)
- flag di completezza e coerenza temporale
- flag aggregato `is_valid_for_delivery_kpi`

#### `analytics.v_order_items_curated`
Include:
- calcolo di `item_revenue`
- flag di qualità numerica
- flag aggregato `is_valid_revenue_item`

#### `analytics.v_reviews_curated`
Include:
- flag di validità del punteggio
- identificazione di ordini con recensioni multiple


### 2. View ottimizzate per KPI

Le view KPI-ready applicano regole di selezione specifiche per ciascuna analisi.

#### `analytics.v_orders_delivery_kpi`
- filtra gli ordini validi per KPI logistica
- applica rimozione outlier (p10–p90 su delivery_time)
- restituisce dataset pronto per analisi di ritardo e recensioni

#### `analytics.v_reviews_kpi`
- restituisce una sola riga per ordine
- seleziona la recensione più recente (latest review)
- evita duplicazioni nei join con le tabelle ordini


## Principi adottati

- Le tabelle originali non vengono modificate.
- I flag classificano i dati senza eliminarli.
- Le esclusioni definitive avvengono solo nelle view KPI-specific.
- Le soglie outlier sono applicate in modo coerente con il funnel documentato nella fase di data quality.

---

# KPI Analysis & Reporting Structure

Le analisi KPI sono organizzate in modo modulare all’interno della cartella `kpi/`, che contiene le query SQL orientate alle specifiche domande di business.

Ogni nuova analisi segue il seguente flusso:

1) Definizione della business question

2) Identificazione delle metriche rilevanti

3) Applicazione delle regole di validità definite nel layer semantico

4) Calcolo delle metriche tramite query SQL documentate

5) Interpretazione dei risultati tramite dashboard Power BI

La documentazione dettagliata delle singole analisi è contenuta nel file:

**→ sql/analysis/report_olist.md**

