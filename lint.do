# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2024-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Runs every installed linter on the project. Shellbase loggers stream the
# linter output to the console. The script prints OK to stdout as the redo
# target.
#
# Sets the shellcheck dialect and silences warnings about unused variables and
# sourced files:
#  shellcheck shell=sh disable=SC2034,SC1091
redo-ifchange \
	./.conform.yaml \
	./.github/*.yml \
	./.github/workflows/*.yml \
	./.vale.ini \
	./*.do \
	./Containerfile \
	./README.adoc \
	./REUSE.toml \
	./_typos.toml \
	./lychee.toml
readonly \
	BASE_APP_VERSION=0.9.20261210 \
	BASE_MIN_VERSION=0.9.20260707
. base.sh
cmd_runif actionlint
cmd_runif conform enforce \
	--commit-ref HEAD
cmd_runif hadolint ./Containerfile
cmd_runif lychee \
	--no-progress \
	'./*.do' \
	'./.github/**/*.yml' \
	'./.github/pages/*.html' \
	./Containerfile \
	./README.adoc
cmd_runif reuse lint
cmd_runif shellcheck ./*.do
cmd_runif shfmt \
	--diff \
	--language-dialect posix \
	./*.do
cmd_runif tombi lint \
	--error-on-warnings \
	./*.toml
cmd_runif typos
cmd_runif vale sync
cmd_runif vale ./README.adoc
cmd_runif yamllint \
	./.conform.yaml \
	./.github/*.yml \
	./.github/workflows/*.yml
cmd_runif zizmor .
printf OK
