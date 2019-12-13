# about

This PostgreSQL extension containins database objects and functionality to compute forest inventory estimates. 

# installation

Following general instructions for manual installation ([bare-metal](https://en.wikipedia.org/wiki/Bare-metal_server)) should be similar for any Linux.

Please consult specific commands used for automatic installation on Debian Buster using Docker. See [Dockerfile](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile) and [.gitlab-ci.yml](https://gitlab.com/nfiesta/nfiesta_pg/blob/master/.gitlab-ci.yml).

## 1) prerequisites

* create your linux user (we will use user vagrant) and set password [Dockerfile#L12-13](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L12)
* set up sudo [Dockerfile#L16](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L16)
* add your user to sudoers group and allow to act as root and postgres user without asking password [Dockerfile#L17-18](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L17)
* fully upgrade system [Dockerfile#L4](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L4)
* install: make, gcc, git, locales, wget, gnupg, ca-certificates [Dockerfile#L5](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L5) & [Dockerfile#L20](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L20)
* set locales to be able to use UTF-8 [Dockerfile#L8](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L8)
* add [pgdg](https://www.postgresql.org/download/linux/debian/) repository [Dockerfile#L22-24](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L22)
* install latest postgres (12.1) & postgis (3), postgresql-server-dev-12, plpython3 and python3-numpy [Dockerfile#L27](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile#L27)
* turn off JIT [.gitlab-ci.yml#L9](https://gitlab.com/nfiesta/nfiesta_pg/blob/master/.gitlab-ci.yml#L9)
* start postgres [.gitlab-ci.yml#L10](https://gitlab.com/nfiesta/nfiesta_pg/blob/master/.gitlab-ci.yml#L10)
* create DB user (preferably with same name as Linux user to bypass password provision) [.gitlab-ci.yml#L11](https://gitlab.com/nfiesta/nfiesta_pg/blob/master/.gitlab-ci.yml#L11)

## 2) install [extension htc](https://gitlab.com/nfiesta/nfiesta_htc)

```bash
sudo apt install -y git ca-certificates
git clone https://gitlab.com/nfiesta/nfiesta_htc.git
cd nfiesta_htc
make
sudo make install
# optionally run tests by make installcheck
```

## 3) install extension nFIESTA_pg

```bash
git clone https://gitlab.com/nfiesta/nfiesta_pg.git
cd nfiesta_pg
sudo make install
```

## 4) run regression tests (optional)



finally you can run regression tests by

```bash
make installcheck
```
This step is optional, it will create DB contrib\_regression, 
run tests from sql directory and compare results with expected directory.
Command needs to be run with PostgreSQL superuser (to be able to drop and recreate contrib\_regression database).

## 5) create functionality on production DB

Last step is to create DB objects inside you running (production) DB. You can do it by commands: 
```sql
CREATE EXTENSION postgis;
CREATE EXTENSION plpython3u;
CREATE EXTENSION htc;
CREATE SCHEMA analytical;
CREATE EXTENSION nfiesta SCHEMA analytical;
```
This will create schema 'analytical' (you can choose any other schema name to meet your needs) where all nFIESTA objects will be created.

# update

```bash
git pull
sudo make install
psql -c 'alter extension nfiesta update to ...;'
```

# further documentation

* https://gitlab.com/nfiesta/nfiesta_pg/wikis
