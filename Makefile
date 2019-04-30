EXTENSION = nfiesta # the extensions name
DATA =	nfiesta--2.0.4.sql \
	nfiesta--2.0.4--2.0.5.sql \
	nfiesta--2.0.5--2.0.6.sql \
	nfiesta--2.0.6--2.0.7.sql \
	nfiesta--2.0.7--2.0.8.sql \
	nfiesta--2.0.8--2.0.9.sql \
	nfiesta--2.0.9--2.0.10.sql

REGRESS = install_test \
	fn_inverse

# postgres build stuff
PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
