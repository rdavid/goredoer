# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2023-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
#
# Builds goredo from the pinned source tarball and copies the binary into a
# minimal Alpine image. Checks the tarball against its checksum before the
# build. Installs coreutils in the builder stage, since the BusyBox sha256sum
# lacks long options.
FROM golang:1.27.4-alpine3.24 AS builder
ENV \
	SHA=53fd8d48ff80a936b697dae515924a59c80fe9709dbad5a952ba79303951359b \
	SRC=http://www.goredo.stargrave.org/download/ \
	VER=2.11.0
ENV \
	NME=goredo-$VER.tar.zst
SHELL ["/bin/ash", "-o", "pipefail", "-c"]
RUN \
	apk add \
		--no-cache \
		--update \
		coreutils=9.11-r0 \
		curl=8.23.0-r0 \
		zstd=1.6.0-r1 \
	&& curl \
		--fail \
		--location \
		--remote-name \
		--show-error \
		--silent \
		$SRC$NME \
	&& printf '%s  %s' $SHA $NME | \
		sha256sum \
			--check \
			--status \
	&& zstd --decompress < $NME | \
		tar \
			--extract \
			--file - \
			--strip-components=2 \
			goredo-$VER/src \
	&& unset GOPATH \
	&& go build -mod=vendor

FROM alpine:3.25.0
LABEL \
	maintainer=David\ Rabkin\ <david@rabkin.co.il> \
	org.opencontainers.image.description='Includes the Goredo utility' \
	org.opencontainers.image.licenses=0BSD \
	org.opencontainers.image.source=https://github.com/rdavid/goredoer \
	org.opencontainers.image.title=Goredoer \
	org.opencontainers.image.vendor=David\ Rabkin
COPY LICENSES/* /licenses/
COPY --from=builder /go/goredo /
