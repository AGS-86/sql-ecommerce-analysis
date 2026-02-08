# Entity Relationship Diagram (ERD)

Questo documento descrive il modello di relazioni usato per archiviare i dati del database OLIST 


## Entità fondamentali

### customers
Questo database contiene informazioni sui clienti e la loro posizione. 
Verrà utilizzato per identificare i clienti univoci per analizzare la tipologia e le caratteristiche degli ordini effettuati/ricevuti.

### products
Contiene informazioni su tutti i prodotti. 

### orders
Il database degli ordini, è il database principale da dove partono tutte le analisi.

### order_items
Contiene i dettagli di riga per ogni ordine.

### sellers
Dettagli sui venditori.

### payments
Dettagli sui pagamenti.

### reviews
Dettagli sulle recensioni per ogni ordine.

### category_translation
Database con la traduzione in inglese delle categorie in lingua originale (Portoghese)


## Relationships

- customers 1 → N orders
- orders 1 → N order_items
- orders 1 → N payments
- orders 1 → N reviews
- products 1 → N order_items
- sellers 1 → N order_items
- products 1 → 1 category_translation

Il modello segue lo schema normalizzato presente nel database originale OLIST

```mermaid
erDiagram

    customers {
        TEXT customer_id PK
        TEXT customer_unique_id
        TEXT customer_zip_code_prefix
        TEXT customer_city
        TEXT customer_state
    }

    products {
        TEXT product_id PK
        TEXT product_category_name
        INT product_name_lenght
        INT product_description_lenght
        INT product_photos_qty
        NUMERIC product_weight_g
        NUMERIC product_length_cm
        NUMERIC product_height_cm
        NUMERIC product_width_cm
    }

    sellers {
        TEXT seller_id PK
        TEXT seller_zip_code_prefix
        TEXT seller_city
        TEXT seller_state
    }

    orders {
        TEXT order_id PK
        TEXT customer_id FK
        TEXT order_status
        TIMESTAMP order_purchase_timestamp
        TIMESTAMP order_approved_at
        TIMESTAMP order_delivered_carrier_date
        TIMESTAMP order_delivered_customer_date
        TIMESTAMP order_estimated_delivery_date
    }

    order_items {
        TEXT order_id PK
        INT order_item_id PK
        TEXT product_id FK
        TEXT seller_id FK
        TIMESTAMP shipping_limit_date
        NUMERIC price
        NUMERIC freight_value
    }

    payments {
        TEXT order_id FK
        INT payment_sequential PK
        VARCHAR payment_type
        INT payment_installments
        NUMERIC payment_value
    }

    reviews {
        TEXT review_id PK
        TEXT order_id FK
        INT review_score
        TEXT review_comment_title
        TEXT review_comment_message
        DATE review_creation_date
        TIMESTAMP review_answer_timestamp
    }

    category_translation {
        TEXT product_category_name PK
        TEXT product_category_name_english
    }


    %% RELAZIONI
    customers ||--o{ orders : "places"
    orders ||--o{ order_items : "contains"
    orders ||--o{ payments : "paid_by"
    orders ||--o{ reviews : "reviewed_in"

    products ||--o{ order_items : "included_in"
    sellers ||--o{ order_items : "sold_by"

    products ||--|| category_translation : "has_translation"

```
