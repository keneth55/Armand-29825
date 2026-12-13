# CarTrack: PL/SQL Design (Phase V)

TUMWINE Keneth | Student ID: 20252SEN344 | Group B | INSY 8311, Phase V (PL/SQL Development)

This file answers the design questions **before** the code is written. The code in this folder follows these answers.

---

## 1. Objects and run order

Run the scripts in this order. The package specification comes first because the functions and procedures use its constants and exceptions. The package body comes last because it calls them.

| # | Script | Type | Purpose |
|---|---|---|---|
| 01 | `packages/01_pkg_car_sales_spec.sql` | Package specification | Constants, named exceptions and the public subprograms |
| 02 | `functions/02_fn_price_category.sql` | Function (calculate) | Cheap, Medium or Expensive for a price |
| 03 | `functions/03_fn_is_car_available.sql` | Function (validate) | `Y` if the car can be sold, otherwise `N` |
| 04 | `functions/04_fn_is_valid_phone.sql` | Function (validate) | `Y` if the phone has the right format |
| 05 | `functions/05_fn_car_description.sql` | Function (look up) | Text such as "Ford Mustang GT 2020" |
| 06 | `functions/06_fn_brand_revenue.sql` | Function (look up) | Total sales of a brand |
| 07 | `procedures/07_proc_register_car.sql` | Procedure | Adds a car |
| 08 | `procedures/08_proc_register_buyer.sql` | Procedure | Adds a buyer |
| 09 | `procedures/09_proc_record_sale.sql` | Procedure | Records a sale and sets the car to Sold |
| 10 | `procedures/10_proc_update_car_price.sql` | Procedure | Changes the price of a car (IN OUT parameter) |
| 11 | `procedures/11_proc_discount_old_cars.sql` | Procedure | Discount for many old cars (explicit cursor, BULK COLLECT, FORALL) |
| 12 | `packages/12_pkg_car_sales_body.sql` | Package body | Implements the public subprograms and one private helper |

Window-function queries are in `analytics/`. Tests are in `tests/`.

---

## 2. Design questions

### Question 1. Which business problem does each procedure and function solve, and why should it live in the database?

| Subprogram | Business problem it solves |
|---|---|
| `fn_price_category` | A clerk and a manager must use the same rule for "cheap", "medium" and "expensive". The category is not stored in `CAR` (it would break 3NF), so a function calculates it. |
| `fn_is_car_available` | Before a sale, the system must know if the car can still be sold. This stops a double sale. |
| `fn_is_valid_phone` | Sellers and buyers must have a usable phone number. Bad numbers make contact impossible. |
| `fn_car_description` | Reports and screens need one readable name for a car instead of five joined columns. |
| `fn_brand_revenue` | The manager asks how much a brand has earned. |
| `proc_register_car` | A new car must be saved with a correct model, seller, price and the status Available. |
| `proc_register_buyer` | A new buyer must be saved only with a valid, unique phone number. |
| `proc_record_sale` | This is the main process of Phase I. A sale needs two changes together: a new `SALE` row and `CAR.status` set to Sold. |
| `proc_update_car_price` | A price can change, but not by an unreasonable amount (a typing mistake such as one zero too many). |
| `proc_discount_old_cars` | Old cars stay unsold. The dealer needs to lower the price of many cars at once. |

**Why in the database and not in the application:** the rules are written once and every tool uses them: SQL Developer, Power BI, a future web app. A second program cannot skip a rule. The work happens next to the data, so there are fewer round trips, and the changes of one process succeed or fail together. The Phase IV constraints already protect single columns, and PL/SQL protects the business rules that involve several tables.

### Question 2. How will the code keep working if a column's data type or size changes later?

- Parameters and variables are declared with **anchored types**: `car.price%TYPE`, `car.status%TYPE`, `buyer.phone%TYPE` and so on. When a column changes, the variable changes with it.
- Rows are read into `car%ROWTYPE` or into a cursor `%ROWTYPE`, so adding a column does not break the code.
- `INSERT` statements always list the column names, and I never use `SELECT *` inside the code.
- No size such as `VARCHAR2(50)` is written in any subprogram.
- After a change, `ALTER ... COMPILE` recompiles the objects, and `USER_ERRORS` shows if anything broke.

### Question 3. Which values might change in the future, and how are they kept out of the code?

All of them are **constants in the package specification** `pkg_car_sales`, so there is only one place to edit:

| Constant | Value | Used for |
|---|---|---|
| `gc_cheap_limit` | 20000 | A price below this is Cheap |
| `gc_expensive_limit` | 50000 | A price from this value up is Expensive |
| `gc_max_price_change_pct` | 50 | Largest allowed price change, in percent |
| `gc_old_car_years` | 10 | A car this many years old or more counts as old |
| `gc_old_car_discount_pct` | 10 | Default discount for old cars |
| `gc_bulk_limit` | 500 | Number of rows per batch in the bulk process |
| `gc_status_available` | 'Available' | Car status |
| `gc_status_sold` | 'Sold' | Car status |
| `gc_category_cheap`, `gc_category_medium`, `gc_category_expensive` | 'Cheap', 'Medium', 'Expensive' | Names of the price categories |
| `gc_phone_pattern` | `^07[0-9]{8}$` | Valid phone format |

### Question 4. Which Oracle errors can each subprogram raise, and how are they turned into clear messages?

The named exceptions are declared in the package specification and linked to error numbers with `PRAGMA EXCEPTION_INIT`. Each message tells the user what to do.

| Exception | Number | Kind | Message the user sees |
|---|---|---|---|
| `e_car_not_found` | -20001 | User-defined | The car number does not exist. |
| `e_car_not_available` | -20002 | User-defined | The car is already sold. |
| `e_invalid_price` | -20003 | User-defined | The price must be above zero. |
| `e_invalid_phone` | -20004 | User-defined | The phone number is not valid. Use 10 digits starting with 07. |
| `e_buyer_not_found` | -20005 | User-defined | The buyer number does not exist. |
| `e_brand_not_found` | -20006 | User-defined | The brand name does not exist. |
| `e_unexpected_error` | -20099 | User-defined | The name of the subprogram and the Oracle error text, for any error that was not expected. |
| `NO_DATA_FOUND` | ORA-01403 | Predefined | Caught when a lookup finds nothing, and turned into `e_car_not_found` or `e_buyer_not_found`. |
| `TOO_MANY_ROWS` | ORA-01422 | Predefined | Caught in lookups that must return one row. |
| `DUP_VAL_ON_INDEX` | ORA-00001 | Predefined | A duplicate phone, or a second sale of the same car. |
| `VALUE_ERROR` | ORA-06502 | Predefined | A value that is too long or not a number. |
| ORA-02291 | -2291 | Oracle error | The model, seller or buyer does not exist (parent not found). |
| ORA-02290 | -2290 | Oracle error | A check rule is broken (for example a year or a status). |

Every subprogram has an `EXCEPTION` section. It rolls back to its savepoint when it changes data, and then raises the error again with `RAISE_APPLICATION_ERROR` so the caller can see it.

### Question 5. Where should each COMMIT happen?

- **The procedures never commit.** `proc_record_sale` and the other procedures only do their work and use a `SAVEPOINT` for a partial rollback. This lets a caller combine several procedures in one transaction.
- **COMMIT happens in the outermost program**, the one the user or the application calls. In this project it is the package entry points `pkg_car_sales.sell_car` and `pkg_car_sales.discount_old` (commit when all is well, rollback when an error occurs), or the test script itself.
- **Why:** a procedure cannot know if its work is the whole transaction or only one step. If it committed early, a later failure could not undo it.

### Question 6. What does each window-function result tell the business, and what decision follows?

| # | Function | Business question | Decision |
|---|---|---|---|
| 1 | `RANK` | Which brands earn the most? | Which brands to stock more of and promote. |
| 2 | `LAG` | Is revenue rising or falling from one month to the next? | Start a promotion after a fall. |
| 3 | `SUM() OVER` (running total) | How much has the dealer earned so far? | Compare progress with a sales target. |
| 4 | `ROW_NUMBER` with `PARTITION BY` | Which are the 3 most expensive available cars of each brand? | Show them on the website, and check that their prices are correct. |
| 5 | `NTILE(4)` | Which price quarter does each car belong to? | Plan prices and offers for each group of cars. |

### Question 7. How will I prove that every object compiled without errors?

- After each script I run `SHOW ERRORS`, which must say there are no errors.
- At the end I run a check on `USER_OBJECTS`, and every function, procedure, package and package body must have the status **VALID**.
- A second query on `USER_ERRORS` must return **no rows**.
- A screenshot of both results, with the PDB name visible, is saved in `screenshots/`. The script is `tests/00_compile_check.sql`.

### Question 8. What naming convention do I use, and why?

| Kind of name | Convention | Example |
|---|---|---|
| Package | `pkg_` and the topic | `pkg_car_sales` |
| Procedure | `proc_` and a verb | `proc_record_sale` |
| Function | `fn_` and what it returns | `fn_price_category` |
| Explicit cursor | `c_` | `c_old_cars` |
| Exception | `e_` | `e_car_not_available` |
| Parameter | `p_` | `p_car_id` |
| Local variable | `v_` | `v_price` |
| Package constant | `gc_` | `gc_cheap_limit` |
| Collection type | `t_` | `t_car_id_list` |

All names use lowercase letters and underscores, as in the Phase IV tables. **A convention matters** because the name tells the reader what an object is without opening it, a parameter is never confused with a column of the same name, and a team can read each other's code quickly.

---

## 3. Transactions

- `proc_record_sale` sets a `SAVEPOINT`, inserts the sale, then updates the car. If any step fails, it rolls back to the savepoint and nothing is half done.
- `proc_discount_old_cars` changes many rows in batches. The package entry point `discount_old` commits at the end, or rolls everything back on an error.
- The test `tests/` script **proves the rollback**: it forces an error after the first step and shows that the counts of `SALE` and of the Sold cars are the same as before.

## 4. Testing

Each subprogram has **normal**, **edge** and **invalid** tests. Every test prints the **expected** result, the **actual** result and PASS or FAIL. The results are recorded in `tests/` and in `screenshots/`.
