# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2024-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Builds the image and runs the linters and tests, the default target of redo.
#
# Sets the shellcheck dialect, since redo scripts lack a shebang:
#  shellcheck shell=sh
redo-ifchange build lint test
