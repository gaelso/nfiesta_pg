# About

This PostgreSQL extension containins database objects and functionality to compute forest inventory estimates. 

# Installation

Following general instructions for manual installation ([bare-metal](https://en.wikipedia.org/wiki/Bare-metal_server)) should be similar for any Linux.
Please, see specific commands used for automatic installation on Debian Buster using Docker. You can find corresponding comments in [Dockerfile](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/Dockerfile):

```bash
# fully upgrade system
# set locales to be able to use UTF-8
# create your linux user (we will use user vagrant) and set password
# set up sudo, add your user to sudoers group and allow to act as root and postgres user without asking password
# install: make, gcc, git, wget, gnupg, ca-certificates
# add [pgdg](https://www.postgresql.org/download/linux/debian/) repository
# install latest postgres & postgis, corresponding postgresql-server-dev, plpython3 and python3-numpy
```

folowed by [.gitlab-ci.yml](https://gitlab.com/nfiesta/nfiesta_pg/blob/master/.gitlab-ci.yml):

```bash
# turn off JIT
# start postgres
# create DB user (preferably with same name as Linux user to bypass password provision)
# build install and test extension [htc](https://gitlab.com/nfiesta/nfiesta_htc)
# run regression tests
# install and test extension [nfiesta](https://gitlab.com/nfiesta/nfiesta_pg)
# run regression tests
```

REMARKS:
* build extension – means compile shared objects
* install extensin – means copy extension files (.control file and updatescripts) to PostgreSQL system directory.
* create extension – SQL command "CREATE EXTENSION ... ;" will run updatescripts from previous step and register objects belonging to the extensionj in DB
* run regression tests – optional step, it will create DB contrib\_regression,
run tests from sql directory and compare results with expected directory.
Command needs to be run with PostgreSQL superuser (to be able to drop and recreate contrib\_regression database).

For production, it is recomended to use Linux [bare-metal](https://en.wikipedia.org/wiki/Bare-metal_server) installation.
For development / testing, it is also possible to use Windows 10 with virtualization – preferable Docker or WSL (Windows Subsystem for Linux):

* Windows 10 build 18917 or higher (not tested): WSL2 (see https://devblogs.microsoft.com/commandline/announcing-wsl-2/)
* Windows 10 other: WSL1 or Docker for windows – see https://docs.docker.com/docker-for-windows/install/ (Linux containers)
* Linux: see https://docs.docker.com/install/linux/docker-ce/ubuntu/

Instructions for using Docker can be found in [README.md](https://gitlab.com/nfiesta/nfiesta_devenv/blob/master/README.md) in repository [nfiesta_devenv](https://gitlab.com/nfiesta/nfiesta_devenv).

## Create functionality on production DB

Last step is to create DB objects inside you running (production) DB. You can do it by commands:
```sql
CREATE EXTENSION postgis;
CREATE EXTENSION plpython3u;
CREATE EXTENSION htc;
CREATE SCHEMA analytical;
CREATE EXTENSION nfiesta SCHEMA analytical;
```
This will create schema 'analytical' (you can choose any other schema name to meet your needs) where all nFIESTA objects will be created.

# update extension nfiesta to newer version

```bash
# get fresh source code (new update-scripts)
git pull
sudo make install
```

```sql
ALTER EXTENSION nfiesta UPDATE TO ...;
```

# further documentation

* https://gitlab.com/nfiesta/nfiesta_pg/wikis
