# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Runs every test case under app/ with Podman. A case whose name ends in -ok
# must succeed, and a case whose name ends in -no must fail. The variable STP
# tracks whether the script started the Podman VM and should stop it on exit.
# Exit code 125 from podman machine start means the VM is already running, is
# still starting up, or is not defined, as on Linux, which runs containers
# natively. Any other code fails the tests, such as 127 when podman is not
# installed. The script closes the redo jobserver descriptors 3 and 4 for
# podman machine start, so the VM daemon does not inherit them and stall redo.
# Test output streams to the console through stderr, and the script prints OK
# to stdout for the redo target.
#
# Sets the shellcheck dialect and silences warnings about unused variables and
# sourced files:
#  shellcheck shell=sh disable=SC2034,SC1091
redo-ifchange \
	./Containerfile \
	./app/*
readonly BASE_APP_VERSION=0.9.20261212
. base.sh
STP=true
cmd_run sh -c 'podman machine start 3>&- 4>&-' || {
	[ $? = 125 ] || die
	log Podman VM is already running.
	STP=false
}
for TST in ./app/*-ok; do
	"$TST" >&2 || die "$TST" returns negative.
	log "$TST" passed.
done
for TST in ./app/*-no; do
	if "$TST" >&2; then
		die "$TST" returns positive.
	fi
	log "$TST" passed.
done
[ "$STP" = false ] || cmd_run podman machine stop
printf OK
