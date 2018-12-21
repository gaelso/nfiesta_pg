# about

PostgreSQL extension containing database objects and functionality to compute forest inventory estimates.

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux. 
It is also possible to use on MS Windows.

```bash
apt update && apt install -y --no-install-recommends \
    sudo make gcc
apt install -y --no-install-recommends postgresql-11 postgresql-contrib-11 \
    postgresql-11-postgis-2.5 postgresql-11-postgis-2.5-scripts \
    postgresql-server-dev-11 \
    postgresql-plpython3-11 python3-numpy \
    python-psycopg2 \
```

## install

this means to copy control-file, change-scripts and possibly tests into PostgreSQL directories

```bash
make install
```

## test

this step is optional, it will create DB contrib\_regression, run test from sql direstory and compare results with expected directory

```bash
make installcheck
```

## use function from PostgreSQL

```bash
    psql -c 'create extension nfiesta'
```

# further documentation

* https://gitlab.com/nfiesta/nfiesta_pg/wikis
