#!/bin/sh
#
# Copyright (c) Tailscale Inc & AUTHORS
# SPDX-License-Identifier: BSD-3-Clause
#
# docker-build-apt-get.sh runs 'apt'-related commands inside
# the environment that /builds the docker image/
set -x
set -e

# Ubuntu mirrors briefly serve indexes that name packages they do not have
# yet (404 mid-sync). Refresh the index and try again before failing CI.
retry() {
	for delay in 20 40; do
		"$@" && return 0
		sleep "$delay"
		apt-get update || true
	done
	"$@"
}

apt-get update
retry apt-get -y upgrade

retry apt-get -y install \
        \
	libstdc++6 \
	libz1 \
	make \
	unzip \
	zip \
	\
	# end of sort region

retry apt-get -y --no-install-recommends install \
    \
    ca-certificates \
    curl \
    gcc \
    git \
    libc6-dev \
    \
    # end of sort region

apt-get -y clean

rm -rf \
   /var/cache/debconf \
   /var/lib/apt/lists \
   /var/lib/apt/dpkg
