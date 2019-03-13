# about

PostgreSQL extension containing database objects and functionality to compute forest inventory estimates.

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux. 
It is also possible to use on MS Windows.

We will need to instal several dependencies by commands:
```bash
apt update && apt install -y --no-install-recommends \
    sudo make gcc
apt install -y --no-install-recommends postgresql-11 postgresql-contrib-11 \
    postgresql-11-postgis-2.5 postgresql-11-postgis-2.5-scripts \
    postgresql-server-dev-11 \
    postgresql-plpython3-11 python3-numpy \
    python3-psycopg2 \
```
. First will enable compilation of extension [htc](https://gitlab.com/nfiesta/nfiesta_htc).
The second command will install PostgreSQL with PostGIS, development packages and Python Numpy (needed for matrix inversion).

Then we will follow [instructions](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/README.md) to install extension [htc](https://gitlab.com/nfiesta/nfiesta_htc).

## obtain source-code

We can obtain source code by command: 
```bash
git clone https://gitlab.com/nfiesta/nfiesta_pg.git
```
.

## install


Installation itself is done by command
```bash
cd nfiesta_pg
make install
```
. The command will copy control-file, change-scripts and possibly tests into PostgreSQL directories

## test

You can run regression tests by

```bash
make installcheck
```
. This step is optional, it will create DB contrib\_regression, 
run test from sql directory and compare results with expected directory.
Command needs to be run with PostgreSQL superuser (to be able to drop and recreate contrib\_regression database).

## create functionality on production DB

Last step is to create DB objects inside you running (production) DB. You can do it by commands: 
```sql
CREATE EXTENSION postgis;
CREATE EXTENSION plpython3u;
CREATE EXTENSION htc;
CREATE SCHEMA analytical;
CREATE EXTENSION nfiesta SCHEMA analytical;
```
. It will create schema "analytical" (you can change it to fit your needs) where are located all related objects.

# further documentation

* https://gitlab.com/nfiesta/nfiesta_pg/wikis
