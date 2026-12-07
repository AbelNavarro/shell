#!/bin/bash

# picokoi-run - run a command and report how it went to a Picokoi heartbeat check
#
# usage: PICOKOI_PING_URL=https://ping.picokoi.com/<token> picokoi-run.sh <command> [args...]
#
# Sends a success ping when the command exits 0 and a /fail ping otherwise,
# then exits with the command's own status. A failed ping never changes it.

if [ $# -eq 0 ]; then
    echo "usage: PICOKOI_PING_URL=... $0 <command> [args...]" >&2
    exit 2
fi

"$@"
STATUS=$?

if [ -z "$PICOKOI_PING_URL" ]; then
    echo "picokoi-run: PICOKOI_PING_URL is not set, no ping sent" >&2
    exit $STATUS
fi

URL="$PICOKOI_PING_URL"
if [ $STATUS -ne 0 ]; then
    URL="$URL/fail"
fi

curl -fsS -m 10 --retry 5 --retry-connrefused -o /dev/null "$URL" \
    || echo "picokoi-run: ping failed" >&2

exit $STATUS
