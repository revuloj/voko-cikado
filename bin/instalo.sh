#!/bin/bash

# tuj finu se unuopa komando fiaskas 
# - necesas por distingi sukcesan de malsukcesa testaro
set -e

sqlite3=/usr/bin/sqlite3
sql_dir=sql
tmp_dir=tmp

target="${1:-kreu-db}"

case $target in

kreu-db)
    echo "kreante iniciale la sqlite-datumbazojn en ${sql_dir}..."
    #${sqlite3} ${sql_dir}/revo-inx.db -init ${sql_dir}/revo-skemo.sql
    if [[ -f ${sql_dir}/verkoj.db ]]; then
        echo "verkoj.db jam ekzistas!"
    else
        echo .quit | ${sqlite3} ${sql_dir}/verkoj.db -init bin/verkoj-skemo.sql
    fi
    ;;
update-db)
    echo "aktualigante datumbazon de verkoj..."
    /usr/bin/swipl -s ${revodb_upd} -g "${revodb_goal}" -t "halt"
    ls -l ${sql_dir}
    ;;
*)
    echo "Celo ne konata! Donu kiel argumenton unu el kreu-db, update-db"
esac
