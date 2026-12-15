#!/usr/bin/env bash
# Copyright (c) Tailpark contributors
# SPDX-License-Identifier: BSD-3-Clause
#
# Runs ./gradlew from the current directory. When Gradle fails only because
# it could not download a plugin or dependency (Gradle Plugin Portal or Maven
# blips, e.g. foojay-resolver-convention in CI runs 49456473761 and
# 49622132283), it waits and tries again. Other failures exit at once.

set -uo pipefail

log="$(mktemp)"
trap 'rm -f "${log}"' EXIT

for delay in 30 60 0; do
    ./gradlew "$@" 2>&1 | tee "${log}"
    rc=${PIPESTATUS[0]}
    if [[ "${rc}" -eq 0 ]]; then
        exit 0
    fi
    if ! grep -qE "was not found in any of the following sources|Could not resolve (all|plugin)|Could not (GET|HEAD) '" "${log}"; then
        exit "${rc}"
    fi
    if [[ "${delay}" -eq 0 ]]; then
        exit "${rc}"
    fi
    echo "Gradle could not download a dependency; retrying in ${delay}s" >&2
    sleep "${delay}"
done
