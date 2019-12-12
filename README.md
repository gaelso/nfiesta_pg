# about

This PostgreSQL extension containins database objects and functionality to compute forest inventory estimates. 

# installation

## prerequisites

Instructions are valid for Debian Stretch although it should be fine with any Linux.
See [Dockerfile example](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L19).

We will need to instal several dependencies by commands:
```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt update && sudo apt install -y --no-install-recommends wget gnupg ca-certificates

# add pgdg repository
sudo sh -c 'echo "deb http://apt.postgresql.org/pub/repos/apt/ stretch-pgdg main" > /etc/apt/sources.list.d/pgdg.list'
wget --quiet --no-check-certificate https://www.postgresql.org/media/keys/ACCC4CF8.asc
sudo apt-key add ACCC4CF8.asc

sudo apt update && sudo apt install -y --no-install-recommends \
    openssh-server sudo make gcc git

# install postgres & postgis
sudo apt install -y --no-install-recommends postgresql-11 postgresql-contrib-11 \
    postgresql-11-postgis-2.5 postgresql-11-postgis-2.5-scripts \
    postgresql-server-dev-11 \
    postgresql-plpython3-11 python3-numpy \
    python3-psycopg2 \
    && sudo apt-get clean

sudo service postgresql status
sudo service postgresql start
```
.


Then we need to follow [instructions](https://gitlab.com/nfiesta/nfiesta_htc/blob/master/README.md) to install extension [htc](https://gitlab.com/nfiesta/nfiesta_htc).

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
sudo make install
```
. The command will copy control-file, change-scripts and possibly tests into PostgreSQL directories

## test

It is necessary to create DB user (preferably with same name as Linux user to bypass password provision)

```bash
sudo su - postgres
psql -c 'create user ... with superuser;'
```

finally you can run regression tests by

```bash
make installcheck
```
This step is optional, it will create DB contrib\_regression, 
run tests from sql directory and compare results with expected directory.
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
This will create schema 'analytical' (you can choose any other schema name to meet your needs) where all nFIESTA objects will be created.

## update

```bash
git pull
sudo make install
psql -c 'alter extension nfiesta update to ...;'
```

# further documentation

* https://gitlab.com/nfiesta/nfiesta_pg/wikis
