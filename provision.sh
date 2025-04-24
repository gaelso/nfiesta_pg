# turn off JIT
sudo sed -i "s/#jit = on/jit = off/" /etc/postgresql/16/main/postgresql.conf
sudo sed -i "s/#max_locks_per_transaction = 64/max_locks_per_transaction = 256/" /etc/postgresql/16/main/postgresql.conf
sudo sed -i "s/#from_collapse_limit = 8/from_collapse_limit = 80/" /etc/postgresql/16/main/postgresql.conf
sudo sed -i "s/#join_collapse_limit = 8/join_collapse_limit = 80/" /etc/postgresql/16/main/postgresql.conf
sudo sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/16/main/postgresql.conf
sudo sed -i "/host    all             all             127.0.0.1\/32            scram-sha-256/ a host    all             vagrant         172.0.0.0\/8              scram-sha-256" /etc/postgresql/16/main/pg_hba.conf
# start postgres
sudo service postgresql restart
# create DB user (preferably with same name as Linux user to bypass password provision)
sudo -u postgres psql -c "CREATE USER vagrant SUPERUSER;"
sudo -u postgres psql -c "ALTER USER vagrant WITH PASSWORD 'vagrant';"
sudo -u postgres psql -c "CREATE ROLE adm_nfiesta; CREATE ROLE app_nfiesta; CREATE ROLE app_nfiesta_mng; GRANT app_nfiesta TO app_nfiesta_mng;"
# gitlab complains about dubious ownership in the repo, probably gitlab runner issue (on local machine this is not necessary):
git config --global --add safe.directory $(pwd)
git config --global --add safe.directory $(pwd)/deps/nfiesta_sdesign
git config --global --add safe.directory $(pwd)/deps/nfiesta_htc
# build install extensions
git submodule sync
git submodule update --init --progress
cd deps/nfiesta_htc
make clean
make
sudo make install
# run automated tests
make installcheck
cd ..
cd nfiesta_sdesign
# create folder not created automatically by tests
mkdir results
mkdir results/sdesign4nfiesta
sudo make install
# not possible to run test in this directory (absolute path to data CSV files)
cd ../..
# install extension [nfiesta](https://gitlab.com/nfiesta/nfiesta_pg)
# no need to clone, sources already clonned in current directory (/builds)
sudo make install
# run all automated tests
make installcheck-all

