# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2024-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Builds the goredoer container image with Podman. The variable STP tracks
# whether the script started the Podman VM and should stop it on exit. Exit
# code 125 from podman machine start means the VM is already running, is still
# starting up, or is not defined, as on Linux, which runs containers natively.
# Any other code fails the build, such as 127 when podman is not installed.
# The script closes the redo jobserver descriptors 3 and 4 for podman machine
# start, so the VM daemon does not inherit them and stall redo. The script
# prints OK to stdout for the redo target.
#
# Sets the shellcheck dialect and silences warnings about unused variables and
# sourced files:
#  shellcheck shell=sh disable=SC2034,SC1091
redo-ifchange ./Containerfile
readonly BASE_APP_VERSION=0.9.20261212
. base.sh
STP=true
cmd_run sh -c 'podman machine start 3>&- 4>&-' || {
	[ $? = 125 ] || die
	log Podman VM is already running.
	STP=false
}
cmd_run podman build \
	--file ./Containerfile \
	--format docker \
	.
[ "$STP" = false ] || cmd_run podman machine stop
printf OK
