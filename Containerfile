# vi: lbr noet sw=2 ts=2 tw=79 wrap
# SPDX-FileCopyrightText: 2023-2026 David Rabkin
# SPDX-License-Identifier: 0BSD
FROM golang:1.27.4-alpine3.24 AS builder
ENV \
	SHA=53fd8d48ff80a936b697dae515924a59c80fe9709dbad5a952ba79303951359b \
	VER=2.11.0
ENV \
	NME=goredo-$VER.tar.zst \
	URL=http://www.goredo.stargrave.org/download/goredo-$VER.tar.zst
SHELL ["/bin/ash", "-o", "pipefail", "-c"]
RUN \
	apk add --no-cache --update \
		curl=8.23.0-r0 \
		zstd=1.6.0-r1 \
	&& curl \
		--fail \
		--location \
		--remote-name \
		--show-error \
		--silent \
		$URL \
	&& printf '%s  %s' $SHA $NME | sha256sum -cs \
	&& zstd --decompress < $NME | \
		tar --extract --file - --strip-components=2 goredo-$VER/src \
	&& unset GOPATH \
	&& go build -mod=vendor

FROM alpine:3.25.0
RUN \
	apk add --no-cache --update \
		busybox=1.37.0-r32 \
		busybox-binsh=1.37.0-r32 \
		libcrypto3=3.5.10-r0 \
		libssl3=3.5.10-r0 \
		ssl_client=1.37.0-r32
LABEL \
	maintainer=David\ Rabkin\ <david@rabkin.co.il> \
	org.opencontainers.image.description='Includes the Goredo utility' \
	org.opencontainers.image.licenses=0BSD \
	org.opencontainers.image.source=https://github.com/rdavid/goredoer \
	org.opencontainers.image.title=Goredoer \
	org.opencontainers.image.vendor=David\ Rabkin
COPY LICENSES/* /licenses/
COPY --from=builder /go/goredo /
