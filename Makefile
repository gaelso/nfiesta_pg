EXTENSION = nfiesta # the extensions name
DATA = nfiesta--1.0.0.sql 

REGRESS = install_test \
	fn_inverse

# postgres build stuff
PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
