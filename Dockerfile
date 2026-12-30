FROM ghcr.io/linuxserver/baseimage-alpine:3.21

ARG BUILD_DATE=""
ARG VERSION="dev"

LABEL build_version="chrischambers.net version:${VERSION} Build-date:${BUILD_DATE}" \
      org.opencontainers.image.title="docker-bind9" \
      org.opencontainers.image.description="Lightweight multi-arch BIND9 DNS server container based on LinuxServer Alpine with s6-overlay" \
      org.opencontainers.image.source="https://github.com/cachamber/docker-bind9" \
      org.opencontainers.image.authors="Chris Chambers <ccdocker@chrischambers.net>" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.created="${BUILD_DATE}"

# environment settings
ENV S6_BEHAVIOUR_IF_STAGE2_FAILS=2

RUN \
 echo "**** install packages ****" && \
 apk add --no-cache \
	bind bind-tools bind-plugins bind-dnssec-tools && \
 echo "**** clean up ****" && \
 rm -rf \
	/tmp/* \
	/var/tmp/*

# add local files
COPY root/ /

EXPOSE 53/tcp 53/udp 953/tcp 5353/tcp
VOLUME /config
VOLUME /log
