# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2024-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Removes the files that the build, clean, lint, and test targets leave
# behind.
#
# Sets the shellcheck dialect, since redo scripts lack a shebang:
#  shellcheck shell=sh
rm -f ./build ./clean ./lint ./test
