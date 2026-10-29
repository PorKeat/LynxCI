#!/bin/sh
set -e

# Create lynx-ci group if it doesn't exist
if ! getent group lynx-ci > /dev/null 2>&1; then
    groupadd --system lynx-ci
fi

# Create lynx-ci user if it doesn't exist
if ! getent passwd lynx-ci > /dev/null 2>&1; then
    useradd \
        --system \
        --gid lynx-ci \
        --no-create-home \
        --home-dir /var/lib/lynx-ci \
        --shell /sbin/nologin \
        lynx-ci
fi
