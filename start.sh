#!/bin/sh
export LD_LIBRARY_PATH=/volume1/HDD1/minidlna/lib
PID=/volume1/HDD1/minidlna/var/run/minidlna.pid

if [ -f "$PID" ]; then
    OLDPID=$(cat "$PID" 2>/dev/null)
    # kill -0 проверяет только существование PID, не принадлежность процесса —
    # после перезагрузки тот же PID может принадлежать другому процессу.
    # Дополнительно проверяем cmdline, чтобы убедиться что это именно minidlnad.
    if kill -0 "$OLDPID" 2>/dev/null && grep -q minidlna /proc/$OLDPID/cmdline 2>/dev/null; then
        exit 0
    fi
    rm -f "$PID"
fi

/volume1/HDD1/minidlna/sbin/minidlnad \
    -f /volume1/HDD1/minidlna/etc/minidlna.conf \
    -P "$PID"
