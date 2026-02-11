
# PostgreSQL extension: nfiesta
# Makefile with robust PGXS usage, platform-specific expected outputs, and CI-friendly helpers.

EXTENSION = nfiesta
MODULEDIR = nfiesta_pg_dir

# --- SQL payload (install + upgrade only; downgrade scripts NEPATŘÍ do DATA) ---
DATA = \
	nfiesta--2.0.4.sql \
	nfiesta--2.0.4--2.0.5.sql \
	nfiesta--2.0.5--2.0.6.sql \
	nfiesta--2.0.6--2.0.7.sql \
	nfiesta--2.0.7--2.0.8.sql \
	nfiesta--2.0.8--2.0.9.sql \
	nfiesta--2.0.9--2.0.10.sql \
	nfiesta--2.0.10--2.0.11.sql \
	nfiesta--2.0.11--2.0.12.sql \
	nfiesta--2.0.12--2.0.13.sql \
	nfiesta--2.0.13--2.0.14.sql \
	nfiesta--2.0.14--2.0.15.sql \
	nfiesta--2.0.15--2.0.16.sql \
	nfiesta--2.0.16--2.0.17.sql \
	nfiesta--2.0.17--2.0.18.sql \
	nfiesta--2.0.18--2.0.19.sql \
	nfiesta--2.0.19--2.1.0.sql \
	nfiesta--2.1.0--2.1.1.sql \
	nfiesta--2.1.1--2.1.2.sql \
	nfiesta--2.1.2--2.1.3.sql \
	nfiesta--2.1.3--2.1.4.sql \
	nfiesta--2.1.4--2.2.0.sql \
	nfiesta--2.2.0--2.2.1.sql \
	nfiesta--2.2.1--2.2.2.sql \
	nfiesta--2.2.2--2.2.3.sql \
	nfiesta--2.2.3--2.2.4.sql \
	nfiesta--2.2.4--2.2.5.sql \
	nfiesta--2.2.5--2.2.6.sql \
	nfiesta--2.2.6--2.2.7.sql \
	nfiesta--2.2.7--2.2.8.sql \
	nfiesta--2.2.8--2.2.9.sql \
	nfiesta--2.2.9--2.2.10.sql \
	nfiesta--2.2.10--2.2.11.sql \
	nfiesta--2.2.11--2.2.12.sql \
	nfiesta--2.2.12--2.2.13.sql \
	nfiesta--2.2.13--2.3.0.sql \
	nfiesta--2.3.0--2.3.1.sql \
	nfiesta--2.3.1--2.3.2.sql \
	nfiesta--2.3.2--2.4.0.sql \
	nfiesta--2.4.0--2.4.1.sql \
	nfiesta--2.4.1--2.4.2.sql \
	nfiesta--2.4.2--2.4.3.sql \
	nfiesta--2.4.3--2.4.4.sql \
	nfiesta--2.4.4--2.4.5.sql \
	nfiesta--2.4.5--2.4.6.sql \
	nfiesta--2.4.6--2.4.7.sql \
	nfiesta--2.4.7--2.4.8.sql \
	nfiesta--2.4.8--2.4.9.sql \
	nfiesta--2.4.9--2.4.9.1.sql \
	nfiesta--2.4.9.1--2.4.9.sql \
	nfiesta--2.4.9--2.4.10.sql \
	nfiesta--2.4.10--2.4.11.sql \
	nfiesta--2.4.11--2.5.0.sql \
	nfiesta--2.5.0--2.5.1.sql \
	nfiesta--2.5.1--2.5.2.sql \
	nfiesta--2.5.2--2.5.3.sql \
	nfiesta--2.5.3--2.5.4.sql \
	nfiesta--2.5.4--2.5.5.sql \
	nfiesta--2.5.5--2.5.6.sql \
	nfiesta--2.5.6--2.5.7.sql \
	nfiesta--2.5.7--2.5.8.sql \
	nfiesta--2.5.8--2.5.9.sql \
	nfiesta--2.5.9--2.6.0.sql \
	nfiesta--2.6.0--2.6.1.sql \
	nfiesta--2.6.1--2.6.2.sql \
	nfiesta--2.6.2--2.6.3.sql \
	nfiesta--2.6.3--2.6.4.sql \
	nfiesta--2.6.4--2.6.5.sql \
	nfiesta--2.6.5--2.6.6.sql \
	nfiesta--2.6.6--2.6.7.sql \
	nfiesta--2.6.7--2.6.8.sql \
	nfiesta--2.6.8--2.6.9.sql \
	nfiesta--2.6.9--2.6.10.sql \
	nfiesta--2.6.10--2.6.11.sql \
	nfiesta--2.6.11--2.6.12.sql \
	nfiesta--2.6.12--2.6.13.sql \
	nfiesta--2.6.13--2.6.14.sql \
	nfiesta--2.6.14--2.6.15.sql \
	nfiesta--2.6.15--2.6.16.sql \
	nfiesta--2.6.16--2.6.17.sql \
	nfiesta--2.6.17--2.6.18.sql \
	nfiesta--2.6.18--2.6.19.sql \
	nfiesta--2.6.19--2.6.20.sql \
	nfiesta--2.6.20--2.7.0.sql \
	nfiesta--2.7.0--2.8.0.sql \
	nfiesta--2.8.0--2.8.1.sql \
	nfiesta--2.8.1--2.8.2.sql \
	nfiesta--2.8.2--2.8.3.sql \
	nfiesta--2.8.3--2.9.0.sql \
	nfiesta--2.9.0--2.9.1.sql \
	nfiesta--2.9.1--2.10.0.sql \
	nfiesta--2.10.0--2.10.1.sql \
	nfiesta--2.10.1--2.10.2.sql \
	nfiesta--2.10.2--2.11.0.sql \
	nfiesta--2.11.0--2.11.1.sql \
	nfiesta--2.11.1--2.12.0.sql \
	nfiesta--2.12.0--3.0.0.sql \
	nfiesta--3.0.0--3.0.1.sql \
	nfiesta--3.0.1--3.0.2.sql \
	nfiesta--3.0.2--3.0.3.sql \
	nfiesta--3.0.3--3.0.4.sql \
	nfiesta--3.0.4--3.0.5.sql \
	nfiesta--3.0.5--3.0.6.sql \
	nfiesta--3.0.6--3.0.7.sql \
	nfiesta--3.0.7--3.0.8.sql \
	nfiesta--3.0.8--3.0.9.sql \
	nfiesta--3.0.9--3.0.10.sql \
	nfiesta--3.0.10--3.0.11.sql \
	nfiesta--3.0.11--3.0.12.sql \
	nfiesta--3.0.12--3.0.13.sql \
	nfiesta--3.0.13--3.0.14.sql \
	nfiesta--3.0.14--3.1.0.sql \
	nfiesta--3.1.0--3.1.1.sql \
	nfiesta--3.1.1--3.1.2.sql \
	nfiesta--3.1.2--3.1.3.sql \
	nfiesta--3.1.3--3.1.4.sql \
	nfiesta--3.1.4--3.1.5.sql \
	nfiesta--3.1.5--3.1.6.sql \
	nfiesta--3.1.6--3.1.7.sql \
	nfiesta--3.1.7--3.1.8.sql \
	nfiesta--3.1.8--3.1.9.sql \
	nfiesta--3.1.9--3.2.0.sql \
	nfiesta--3.2.0--3.2.1.sql \
	nfiesta--3.2.1--3.2.2.sql \
	nfiesta--3.2.2--3.2.3.sql \
	nfiesta--3.2.3--3.2.4.sql \
	nfiesta--3.2.4--3.2.5.sql \
	nfiesta--3.2.5--3.2.6.sql \
	nfiesta--3.2.6--3.2.7.sql \
	nfiesta--3.2.7--3.2.8.sql \
	nfiesta--3.2.8--3.2.9.sql \
	nfiesta--3.2.9--3.2.10.sql \
	nfiesta--3.2.10--3.2.11.sql \
	nfiesta--3.2.11--3.2.12.sql \
	nfiesta--3.2.12--3.3.0.sql \
	nfiesta--3.3.0--3.4.0.sql \
	nfiesta--3.4.0--3.5.0.sql \
	nfiesta--3.5.0--3.5.1.sql \
	nfiesta--3.5.1--3.5.2.sql \
	nfiesta--3.5.2--3.5.3.sql \
	nfiesta--3.5.3--3.5.4.sql \
	nfiesta--3.5.4--3.6.0.sql \
	nfiesta--3.6.0--3.7.0.sql \
	nfiesta--3.7.0--3.8.0.sql \
	nfiesta--3.8.0--3.9.0.sql \
	nfiesta--3.9.0--3.9.1.sql \
	nfiesta--3.9.1--3.9.2.sql \
	nfiesta--3.9.2--3.9.3.sql \
	nfiesta--3.9.3--3.9.4.sql \
	nfiesta--3.9.4--3.9.5.sql \
	nfiesta--3.9.5--3.9.6.sql \
	nfiesta--3.9.6--3.9.7.sql \
	nfiesta--3.9.7--3.9.8.sql \
	nfiesta--3.9.8--3.9.9.sql \
	nfiesta--3.9.9--3.9.10.sql \
	nfiesta--3.9.10--3.10.0.sql \
	nfiesta--3.10.0--3.10.1.sql \
	nfiesta--3.10.1--3.11.0.sql \
	nfiesta--3.11.0--3.11.1.sql \
	nfiesta--3.11.1--3.12.0.sql \
	nfiesta--3.12.0--3.12.1.sql \
	nfiesta--3.12.1--3.13.0.sql \
	nfiesta--3.13.0--3.13.1.sql \
	nfiesta--3.13.1--3.13.2.sql \
	nfiesta--3.13.2--3.13.3.sql \
	nfiesta--3.13.3--3.14.0.sql \
	nfiesta--3.14.0--3.14.1.sql \
	nfiesta--3.14.1--3.15.0.sql \
	nfiesta--3.15.0--3.15.1.sql \
	nfiesta--3.15.1--3.15.2.sql \
	nfiesta--3.15.2--3.15.3.sql \
	nfiesta--3.15.3--3.15.4.sql \
	nfiesta--3.15.4--3.15.5.sql \
	nfiesta--3.15.5--3.16.0.sql \
	nfiesta--3.16.0--3.16.1.sql \
	nfiesta--3.16.1--3.17.0.sql \
	nfiesta--3.17.0--3.17.1.sql \
	nfiesta--3.17.1--3.18.0.sql \
	nfiesta--3.18.0--3.18.1.sql \
	nfiesta--3.18.1--3.19.0.sql \
	nfiesta--3.19.0--3.20.0.sql \
	nfiesta--3.20.0--3.20.1.sql \
	nfiesta--3.20.1--3.20.2.sql \
	nfiesta--3.20.2--3.20.3.sql \
	nfiesta--3.20.3--3.20.4.sql \
	nfiesta--3.20.4--3.21.0.sql \
	nfiesta--3.21.0--3.21.1.sql \
	nfiesta--3.21.1--3.21.2.sql \
	nfiesta--3.21.2--3.22.0.sql \
	nfiesta--3.22.0--3.22.1.sql \
	nfiesta--3.22.1--3.22.2.sql \
	nfiesta--3.22.2--3.22.3.sql \
	nfiesta--3.22.3--3.22.4.sql \
	nfiesta--3.22.4--3.22.5.sql \
	nfiesta--3.22.5--3.22.6.sql \
	nfiesta--3.22.6--3.23.0.sql \
	nfiesta--3.23.0--3.24.0.sql \
	nfiesta--3.24.0--3.24.1.sql \
	nfiesta--3.24.1--3.24.2.sql \
	nfiesta--3.24.2--3.25.0.sql \
	nfiesta--3.25.0--3.26.0.sql \
	nfiesta--3.26.0--3.26.1.sql \
	nfiesta--3.26.1--3.27.0.sql \
	nfiesta--3.27.0--3.28.0.sql \
	nfiesta--3.28.0--3.29.0.sql \
	nfiesta--3.29.0--3.29.1.sql \
	nfiesta--3.29.1--3.30.0.sql \
	nfiesta--3.30.0--3.31.0.sql \
	nfiesta--3.31.0--3.32.0.sql \
	nfiesta--3.32.0--3.32.1.sql \
	nfiesta--3.32.1--3.32.2.sql \
	nfiesta--3.32.2--3.32.3.sql \
	nfiesta--3.32.3--3.32.4.sql \
	nfiesta--3.32.4--3.33.0.sql \
	nfiesta--3.33.0--3.34.0.sql \
	nfiesta--3.34.0--3.34.1.sql \
	nfiesta--3.34.1--3.35.0.sql \
	nfiesta--3.35.0--3.36.0.sql \
	nfiesta--3.36.0--3.37.0.sql \
	nfiesta--3.37.0--4.0.0.sql

# Base regress tests executed by plain "make installcheck"
REGRESS = install_test so_version fn_inverse

# ---- Environment helpers ----
export SRC_DIR := $(shell pwd)

# psql helpers (overridable from environment or CI)
PSQL ?= psql
PSQLQ = $(PSQL) --quiet --no-psqlrc

# Postgres build stuff
PG_CONFIG = pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)

# Include local configuration if it exists (git-ignored, for ARM64 support etc.)
-include Makefile.local

# Portable directories for purge
SHAREDIR := $(shell $(PG_CONFIG) --sharedir)
LIBDIR   := $(shell $(PG_CONFIG) --libdir)
EXTDIR   := $(SHAREDIR)/extension

# ---- Phony targets ----
.PHONY: all installcheck-all installcheck-sdesign installcheck-sdesign-cz \
	    installcheck-data installcheck-data-gen installcheck-upd \
	    installcheck-fst-1p installcheck-fst-2p installcheck-rpa \
	    installcheck-fst-add installcheck-etl installcheck-gregmap-config-api \
	    installcheck-update-panel-group installcheck-manage-estimation-period \
	    installcheck-manage-model installcheck-greg2p-config-api csv-export purge-db purge print-vars

# Default
all:

# --- Orchestration chain ---
installcheck-all:
	$(MAKE) installcheck REGRESS_OPTS="--dbname=contrib_regression_nfiesta"
	$(MAKE) restore-expected || true
	$(MAKE) installcheck-sdesign
	$(MAKE) installcheck-sdesign-cz
	$(MAKE) installcheck-data
	$(MAKE) installcheck-data-gen
	$(MAKE) csv-export
	$(MAKE) installcheck-upd
	$(MAKE) installcheck-fst-1p
	$(MAKE) installcheck-fst-2p
	$(MAKE) installcheck-rpa
	$(MAKE) installcheck-fst-add
	$(MAKE) installcheck-etl
	$(MAKE) installcheck-gregmap-config-api
	$(MAKE) installcheck-update-panel-group
	$(MAKE) installcheck-manage-estimation-period
	$(MAKE) installcheck-manage-model
	$(MAKE) installcheck-greg2p-config-api
	$(MAKE) restore-expected || true

installcheck-sdesign:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_sdesign;" -c "create database contrib_regression_nfiesta_sdesign template contrib_regression_nfiesta;"
	$(MAKE) -C deps/nfiesta_sdesign installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_sdesign" REGRESS="sdesign4nfiesta/csv sdesign4nfiesta/fn_import_data sdesign4nfiesta/check_data sdesign4nfiesta/check_triggers"
	$(MAKE) restore-expected || true

installcheck-sdesign-cz:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_sdesign_cz;" -c "create database contrib_regression_nfiesta_sdesign_cz template contrib_regression_nfiesta;"
	$(MAKE) -C deps/nfiesta_sdesign installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_sdesign_cz" REGRESS="csv fn_import_data check_data check_triggers"
	$(MAKE) restore-expected || true

installcheck-data:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_data;" -c "create database contrib_regression_nfiesta_data template contrib_regression_nfiesta_sdesign;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_data" REGRESS="fst_data fst_conf fst_get_num_denom fst_analyze"
	$(MAKE) restore-expected || true

installcheck-data-gen:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_data_gen;" -c "create database contrib_regression_nfiesta_data_gen template contrib_regression_nfiesta_data;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_data_gen" REGRESS="fst_data_generations fst_analyze"
	$(MAKE) restore-expected || true

installcheck-upd:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_upd;" -c "create database contrib_regression_nfiesta_upd template contrib_regression_nfiesta_data_gen;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_upd" REGRESS="fst_update"
	$(MAKE) restore-expected || true

installcheck-fst-1p:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_1p;" -c "create database contrib_regression_nfiesta_fst_1p template contrib_regression_nfiesta_upd;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_fst_1p" REGRESS="fst_1p_est_conf fst_1p_v_conf_overview fst_1p_data fst_1p_total fst_1p_ratio"
	$(MAKE) restore-expected || true

installcheck-fst-2p:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_2p;" -c "create database contrib_regression_nfiesta_fst_2p template contrib_regression_nfiesta_fst_1p;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_fst_2p" REGRESS="fst_2p_g_beta fst_2p_est_conf fst_2p_v_conf_overview fst_2p_data fst_2p_total fst_2p_ratio"
	$(MAKE) restore-expected || true

installcheck-rpa:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_rpa;" -c "create database contrib_regression_nfiesta_rpa template contrib_regression_nfiesta_fst_2p;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_rpa" REGRESS="fst_add_remove_param_area"
	$(MAKE) restore-expected || true

installcheck-fst-add:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_add;" -c "create database contrib_regression_nfiesta_fst_add template contrib_regression_nfiesta_fst_2p;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_fst_add" REGRESS="fst_result_generations fst_add_plot_level fst_add_aux_total fst_add_result"
	$(MAKE) restore-expected || true

installcheck-etl:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_etl;" -c "create database contrib_regression_nfiesta_etl template contrib_regression_nfiesta_data_gen;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_etl" REGRESS="etl_fce"
	$(MAKE) restore-expected || true

installcheck-gregmap-config-api:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_gregmap_total_config_api;" -c "drop database if exists contrib_regression_nfiesta_gregmap_ratio_config_api;" -c "drop database if exists contrib_regression_nfiesta_gregmap_config_api;" -c "create database contrib_regression_nfiesta_gregmap_config_api template contrib_regression_nfiesta_fst_2p;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_gregmap_config_api" REGRESS="fst_gregmap_total_config_api fst_gregmap_ratio_config_api fst_single_phase_multistrata_config_api"
	$(MAKE) restore-expected || true

installcheck-update-panel-group:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_update_panel_group;" -c "create database contrib_regression_nfiesta_update_panel_group template contrib_regression_nfiesta_gregmap_config_api;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_update_panel_group" REGRESS="fst_update_panel_refyearset_group"
	$(MAKE) restore-expected || true

installcheck-manage-estimation-period:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_manage_estimation_period;" -c "create database contrib_regression_nfiesta_manage_estimation_period template contrib_regression_nfiesta_gregmap_config_api;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_manage_estimation_period" REGRESS="fst_manage_estimation_period"
	$(MAKE) restore-expected || true

installcheck-manage-model:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_manage_model;" -c "create database contrib_regression_nfiesta_manage_model template contrib_regression_nfiesta_gregmap_config_api;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_manage_model" REGRESS="fst_manage_model fst_get_estimation_cell_collections"
	$(MAKE) restore-expected || true

installcheck-greg2p-config-api:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_greg2p_config_api;" -c "create database contrib_regression_nfiesta_greg2p_config_api template contrib_regression_nfiesta_manage_model;"
	$(MAKE) installcheck REGRESS_OPTS="--use-existing --dbname=contrib_regression_nfiesta_greg2p_config_api" REGRESS="fst_greg2p_total_config_api"
	$(MAKE) restore-expected || true

# --- CSV export (fail-fast řetězení) ---
csv-export:
	$(PSQLQ) contrib_regression_nfiesta_data -f sql/csv/create_csv.sql && \
	cp sql/csv/plot_auxiliary_data.csv sql/csv/plot_auxiliary_data_before.csv && \
	cp sql/csv/plot_target_data.csv sql/csv/plot_target_data_before.csv && \
	$(PSQLQ) contrib_regression_nfiesta_data_gen -f sql/csv/create_csv.sql && \
	git diff --quiet sql/csv/*.csv

# --- DB cleanup ---
purge-db:
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_sdesign;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_sdesign_cz;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_data;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_data_gen;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_upd;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_1p;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_2p;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_rpa;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_fst_add;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_etl;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_api_regrest;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_gregmap_config_api;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_update_panel_group;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_manage_estimation_period;"
	$(PSQL) -d postgres -c "drop database if exists contrib_regression_nfiesta_manage_model;"

# --- Filesystem purge for extension payload ---
PG_MAJOR_VERSION := $(shell $(PG_CONFIG) --version | sed -E 's/PostgreSQL ([0-9]+).*/\1/')
purge:
	# Remove control and SQL scripts from the extension directory
	rm -f "$(EXTDIR)/nfiesta.control" || true
	rm -f "$(EXTDIR)"/nfiesta--*.sql || true
	# If you ship a shared library (.so), uncomment the next line:
	# rm -f "$(LIBDIR)/nfiesta.so" || true
	# If you install any custom assets under MODULEDIR (rare), add their paths here:
	# rm -rf "/usr/share/postgresql/$(PG_MAJOR_VERSION)/$(MODULEDIR)" || true

# Debug helper
print-vars:
	@echo "SRC_DIR=$(SRC_DIR)"
	@echo "PSQL=$(PSQL)"
	@echo "EXTDIR=$(EXTDIR)"
	@echo "LIBDIR=$(LIBDIR)"
