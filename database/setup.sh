#!/bin/bash

export PGPASSWORD="$POSTGRES_PASSWORD"

wait_global() {
    local host="$1"

    echo "Waiting for global data on $host..."

    until result=$(psql \
        -h "$host" \
        -U paco \
        -d bdd_sucursal \
        -Atqc "
            SELECT
                count(*) = 4
                AND COALESCE(bool_and(srsubstate = 'r'), false)
            FROM pg_subscription_rel
            WHERE srsubid = (
                SELECT oid
                FROM pg_subscription
                WHERE subname = 'sub_global'
            );
        " 2>/dev/null) && [[ "$result" == "t" ]]
    do
        echo "$host: global tables are not ready..."
        sleep 2
    done

    echo "$host: global data synchronized!"
}

psql -h central -U paco -d bdd_central -f /subscriptions/master_subscription.sql;
psql -h sucursal-1 -U paco -d bdd_sucursal -f /subscriptions/store_1_subscription.sql;
psql -h sucursal-2 -U paco -d bdd_sucursal -f /subscriptions/store_2_subscription.sql;

wait_global sucursal-1
wait_global sucursal-2

psql -h sucursal-1 -U paco -d bdd_sucursal -f /data/store_1.sql;
psql -h sucursal-2 -U paco -d bdd_sucursal -f /data/store_2.sql;