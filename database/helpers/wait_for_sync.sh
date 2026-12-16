
#!/bin/bash

set -e

echo "Waiting for global data synchronization..."

until psql \
    -h sucursal-2 \
    -U paco \
    -d bdd_sucursal \
    -tAc "
        SELECT
            count(*) = 4
            AND bool_and(srsubstate = 'r')
        FROM pg_subscription_rel
        WHERE srsubid = (
            SELECT oid
            FROM pg_subscription
            WHERE subname = 'sub_global'
        );
    " | grep -q t
do
    echo "Global data is not ready yet. Waiting..."
    sleep 2
done

echo "Global data synchronized successfully!"

psql -h sucursal-2 -U paco -d bdd_sucursal \
    -f /database/store_2_data.sql
