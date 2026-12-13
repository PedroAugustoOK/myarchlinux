#!/bin/sh
# Yay invokes sudo directly when maintaining its credential.
exec /usr/bin/sudo -n "$@"
