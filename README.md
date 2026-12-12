<div align="center">

# 🚗 CarTrack

### Used Car Sales Tracker

*An Oracle database with PL/SQL that records used cars, sellers, buyers and sales in one place.*

!\[Oracle](https://img.shields.io/badge/Database-Oracle-F80000?style=flat-square\&logo=oracle\&logoColor=white)
!\[PL/SQL](https://img.shields.io/badge/Language-PL%2FSQL-1f6feb?style=flat-square)
!\[Power BI](https://img.shields.io/badge/Dashboard-Power%20BI-F2C811?style=flat-square\&logo=powerbi\&logoColor=black)
!\[Phase](https://img.shields.io/badge/Progress-Phase%20IV-2ea44f?style=flat-square)

</div>

\---

## Project Information

|||
|-|-|
|**Student**|TUMWINE Keneth|
|**Student ID**|20252SEN344|
|**Group**|B|
|**University**|Adventist University of Central Africa (AUCA)|
|**Faculty**|Faculty of Information Technology|
|**Course**|INSY 8311, Database Development with PL/SQL|
|**Instructor**|Eric Maniraguha|
|**Project field**|Business and Entrepreneurship|
|**Keywords**|Used cars, Sales tracking, Oracle PL/SQL|

\---

## Contents

1. [Problem Statement](#problem-statement)
2. [Objectives](#objectives)
3. [Data Source](#data-source)
4. [Innovation](#innovation)
5. [Tables](#tables)
6. [Planned PL/SQL Features](#planned-plsql-features)
7. [Phase I – Business Process Modeling](#phase-i--business-process-modeling)
8. [Phase II – Data Sourcing, Normalization and Logical Design](#phase-ii--data-sourcing-normalization-and-logical-design)
9. [Phase III – Database (PDB) Creation](#phase-iii--database-pdb-creation)
10. [Phase IV – Tables, Data Loading and Validation](#phase-iv--tables-data-loading-and-validation)
11. [Repository Structure](#repository-structure)
12. [References](#references)

\---

## Problem Statement

Used car dealers often record their sales on paper or in scattered files. This causes lost records, wrong prices and the same car being sold twice. A dealer who cannot trust the records also cannot see which brands sell well or how prices change over time.

**CarTrack** solves this by keeping cars, sellers, buyers and sales in one Oracle database. PL/SQL procedures and triggers protect the data, and a dashboard helps the manager follow the sales.

## Objectives

**Main objective:** To build an Oracle database with PL/SQL that records and controls the sale of used cars.

**Specific objectives:**

* Store cars, sellers, buyers and sales in normalized (3NF) tables.
* Give every car a price category automatically.
* Prevent the sale of a car that is already sold.
* Give the manager clear reports on sales by brand and by year.

## Data Source

|||
|-|-|
|**Dataset**|Used Car Price Prediction Dataset|
|**Platform**|Kaggle|
|**Link**|[https://www.kaggle.com/datasets/taeefnajib/used-car-price-prediction-dataset](https://www.kaggle.com/datasets/taeefnajib/used-car-price-prediction-dataset)|
|**File**|[`data/raw/used\_cars.csv`](data/raw/used_cars.csv)|
|**Size**|4,009 records, 12 columns|
|**Content**|Used car listings with brand, model, year, mileage, fuel type, engine, transmission, colours, accident history, clean title and price|
|**Personal data**|None|
|**Licence**|Educational use confirmed on the Kaggle page|
|**Dataset card**|[`data/dataset\_card.md`](data/dataset_card.md)|

**Sample data:** the dataset has no sellers, buyers or sales. These are sample data created by a script, with made-up names and phone numbers. No real person is used.

## Innovation

**Option:** Analytics dashboard
**Tool:** Power BI, connected live to the Oracle database

The dashboard will show total sales and revenue, sales by brand, sales by year, cars by price category, and filters for brand, fuel type and year. All business rules stay in PL/SQL. Power BI only shows the data.

## Tables

The 9 tables of the database. The full details are in the [data dictionary](docs/design/data_dictionary.md).

|Table|Purpose|Rows|
|-|-|-|
|`BRAND`|Car brands|57|
|`MODEL`|Car models, each linked to one brand|1,899|
|`FUEL\_TYPE`|Types of fuel|5|
|`TRANSMISSION`|Types of gearbox|47|
|`COLOR`|Colours of the outside and inside of cars|452|
|`SELLER`|People or companies that bring cars (sample data)|150|
|`BUYER`|People or companies that buy cars (sample data)|250|
|`CAR`|Each car with year, mileage, price and status|4,009|
|`SALE`|Each sale of a car to a buyer (sample data)|501|

## Planned PL/SQL Features

|Feature|Where it is used|
|-|-|
|**Function**|Returns the price category (Cheap, Medium or Expensive) of a car|
|**Procedure**|`record\_sale` saves a sale and changes the car status to Sold|
|**Cursor**|Lists the available cars by brand|
|**Trigger**|Blocks the sale of a car that is already sold|
|**Package**|Groups the functions and procedures of CarTrack|
|**Exceptions**|Handle a missing car, a missing buyer or a car that is not available|

\---

## Phase I – Business Process Modeling

### Selected business process

The **Used Car Sale Process** follows a used car from the moment a seller brings it to the dealer until it is sold to a buyer. The sales clerk registers the car, the database gives it a price category, and the clerk searches and records the sale when a buyer asks for a car. The database then marks the car as Sold, and the manager views the sales report.

**Actors:** Seller, Buyer, Sales Clerk, CarTrack DB, Manager.

**Decision point:** "Available?" If the car is available the sale continues. If not, the process ends.

### Modeling tool

**diagrams.net (draw.io)**

### Published diagram link

🔗 https://viewer.diagrams.net/?tags=%7B%7D\&lightbox=1\&highlight=0000ff\&edit=\_blank\&layers=1\&nav=1\&title=Process%20Model.drawio\&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1c7MGW2wxypGu7CjK4bm-8mamcI4T4t5u%26export%3Ddownload#%7B%22pageId%22%3A%22fb6RJ7E-5GRBvwAPFzOb%22%7D

### Supporting documents

|Document|Link|
|-|-|
|Business process explanation|[business\_process\_explanation.pdf](docs/business_process/business_process_explanation.pdf)|
|Business process diagram|[business\_process\_diagram.pdf](docs/business_process/business_process_diagram.pdf)|

\---

## Phase II – Data Sourcing, Normalization and Logical Design

### Raw data

The raw file `used\_cars.csv` is stored in `data/raw/` exactly as downloaded from Kaggle and is never edited. It has 4,009 records and holds no personal data.

### Data quality check

The counts come from the raw file. Nothing was fixed in Phase II. The full list is in the [dataset card](data/dataset_card.md).

|Problem|Count|
|-|-|
|Duplicate rows|0|
|Empty `fuel\_type`, `accident` and `clean\_title`|170, 113 and 596|
|Placeholder "–" in `int\_col`, `engine` and `fuel\_type`|133, 45 and 45|
|Prices stored as text (for example `$10,300`)|4,009|
|Mileage stored as text (for example `51,000 mi.`)|4,009|
|Brand names cut short (Land, Alfa, Aston)|130, 19 and 9|
|Different spellings in `transmission`|62|

### Design documents

|Document|Link|
|-|-|
|Step-by-step normalization (UNF → 1NF → 2NF → 3NF)|[normalization.md](docs/design/normalization.md)|
|Final ERD (crow's-foot notation)|[erd.png](docs/design/erd.png)|
|Data dictionary|[data\_dictionary.md](docs/design/data_dictionary.md)|

\---

## Phase III – Database (PDB) Creation

|Item|Value|
|-|-|
|**Pluggable database**|`B\_20252SEN344\_KENNETH\_CAR\_DB`|
|**Admin user**|`keneth\_admin` (DBA role)|
|**Tablespaces**|`car\_data` (100M), `car\_idx` (50M), `car\_temp` (50M, temporary)|
|**Scripts**|[`database/setup/`](database/setup/)|

\---

## Phase IV – Tables, Data Loading and Validation

The 9 tables were built in the `car\_data` tablespace and the indexes in `car\_idx`. The data was loaded in this order: CSV file → staging table → cleaning → parent tables → child tables.

### Final ERD

!\[CarTrack ERD](docs/design/erd.png)

Source file: [`erd\_source.dot`](docs/design/erd_source.dot)

### What was built

|Item|Result|
|-|-|
|**Tables**|9, created parents first|
|**Constraints**|9 primary keys, 8 unique, 9 foreign keys, 8 check, plus NOT NULL and DEFAULT. All are named, ENABLED and VALIDATED|
|**Delete rules**|CASCADE (`MODEL` → `BRAND`), SET NULL (fuel, gearbox and colours of a car), NO ACTION (cars, sellers, buyers and sales)|
|**Indexes**|10 created (7 foreign keys, 1 composite, 1 function-based, 1 date), all in `car\_idx`|
|**Views**|4: `vw\_car\_details`, `vw\_sale\_details`, `vw\_sales\_by\_brand` and the read-only `vw\_available\_cars`|
|**Staging**|`stg\_used\_cars` holds the 4,009 raw rows as text|
|**Cleaning**|Placeholders to NULL, 158 brand names fixed, colour and gearbox spellings merged, text converted to numbers. Each step's row count is recorded|
|**Validation**|Row counts match, no orphan rows, all constraints ENABLED and VALIDATED|

### Scripts

|Folder|Script|Purpose|
|-|-|-|
|`database/ddl/`|[`01\_create\_tables.sql`](database/ddl/01_create_tables.sql)|Create the 9 tables|
||[`02\_constraints.sql`](database/ddl/02_constraints.sql)|Primary, unique, foreign key and check constraints|
||[`03\_indexes.sql`](database/ddl/03_indexes.sql)|Indexes|
||[`04\_views.sql`](database/ddl/04_views.sql)|Views|
|`database/dml/`|[`05\_staging\_load.sql`](database/dml/05_staging_load.sql)|Staging table and CSV import checks|
||[`06\_clean.sql`](database/dml/06_clean.sql)|Cleaning, with row counts|
||[`07\_load\_tables.sql`](database/dml/07_load_tables.sql)|Load the tables, parents first|
|`database/tests/`|[`08\_constraint\_tests.sql`](database/tests/08_constraint_tests.sql)|One rejected insert for each constraint type|
||[`09\_cascade\_tests.sql`](database/tests/09_cascade_tests.sql)|CASCADE, SET NULL and NO ACTION demonstrations|
||[`10\_validation.sql`](database/tests/10_validation.sql)|Row counts, orphan check and constraint status|
|`queries/`|[`test\_queries.sql`](queries/test_queries.sql)|Joins, GROUP BY, subqueries and views|
||[`index\_plan\_comparison.sql`](queries/index_plan_comparison.sql)|Execution plan before and after an index|

### Row counts after loading

|Table|Rows|Source|
|-|-|-|
|`BRAND`|57|Real data|
|`FUEL\_TYPE`|5|Real data|
|`TRANSMISSION`|47|Real data|
|`COLOR`|452|Real data|
|`SELLER`|150|Sample data|
|`BUYER`|250|Sample data|
|`MODEL`|1,899|Real data|
|`CAR`|4,009|Real data (3,508 Available, 501 Sold)|
|`SALE`|501|Sample data|

### Screenshots

The results of every script and test, showing the PDB name, are in the [`screenshots/`](screenshots/) folder.

\---

## Repository Structure

```
kenneth\_20252SEN344\_carTrack/
│
├── README.md
│
├── data/
│   ├── raw/
│   │   └── used\_cars.csv
│   └── dataset\_card.md
│
├── database/
│   ├── setup/        (Phase III scripts)
│   ├── ddl/          (01\_create\_tables, 02\_constraints, 03\_indexes, 04\_views)
│   ├── dml/          (05\_staging\_load, 06\_clean, 07\_load\_tables)
│   └── tests/        (08\_constraint\_tests, 09\_cascade\_tests, 10\_validation)
│
├── docs/
│   ├── research/
│   ├── proposal/
│   ├── presentation/
│   ├── business\_process/
│   │   ├── business\_process\_diagram.pdf
│   │   └── business\_process\_explanation.pdf
│   └── design/
│       ├── normalization.md
│       ├── erd.png
│       ├── erd\_source.dot
│       └── data\_dictionary.md
│
├── queries/
│   ├── test\_queries.sql
│   └── index\_plan\_comparison.sql
│
└── screenshots/
```

## References

taeefnajib. (n.d.). *Used car price prediction dataset* \[Data set]. Kaggle. https://www.kaggle.com/datasets/taeefnajib/used-car-price-prediction-dataset

*More references are listed in `docs/research/research\_log.md`.*

