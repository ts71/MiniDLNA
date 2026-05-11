#!/bin/sh
export LD_LIBRARY_PATH=/volume1/HDD1/minidlna/lib
PID=/volume1/HDD1/minidlna/var/run/minidlna.pid
if [ -f $PID ] && kill -0 $(cat $PID) 2>/dev/null; then
    exit 0
fi
/volume1/HDD1/minidlna/sbin/minidlnad   -f /volume1/HDD1/minidlna/etc/minidlna.conf   -P $PID
