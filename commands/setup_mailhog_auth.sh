#!/bin/sh
set -eu

if [ -n "${MH_AUTH_FILE:-}" ]; then
    : "${MAILHOG_USER:?Set MAILHOG_USER when enabling authentication}"
    : "${MAILHOG_PASSWORD:?Set MAILHOG_PASSWORD when enabling authentication}"
    umask 077
    hash=$(MailHog bcrypt "$MAILHOG_PASSWORD")
    printf '%s:%s\n' "$MAILHOG_USER" "$hash" > "$MH_AUTH_FILE"
fi

exec MailHog "$@"
