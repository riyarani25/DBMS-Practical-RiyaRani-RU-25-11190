# DBMS Practical Assignment

- **Name:** Riya Rani
- **Roll Number (ERP):** RU-25-11190
- **Database:** PostgreSQL (scripts tested on PostgreSQL 16)

## Practicals attempted
| Unit | Questions |
|---|---|
| 1 | 1.1, 1.2 |
| 2 | 2.1, 2.2 |
| 3 | 3.1, 3.2 |
| 4 | 4.1, 4.2 |
| 5 | 5.1, 5.2 |

Each unit folder has the `.sql` scripts, explanations (`.md`) and `outputs/`.

## How to run
1. Create a database: `CREATE DATABASE dbms_lab;`
2. From a unit folder: `psql -U postgres -d dbms_lab -a -f Unit_1_Q1_1.sql`

On Windows, double-click `run_all.bat` to run everything and regenerate the outputs.
Each script resets its own schema (q1_1, q1_2, ...), so use the practice database only.
Errors marked in the script comments (invalid data, denied permissions) are intentional.
