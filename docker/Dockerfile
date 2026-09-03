FROM debian:12-slim@sha256:88200866dfff7ea7f5cbcb6ec7c8a701889efe6fe859fe64d6990e4b07ea4171 AS builder

ARG MUMMER_VERSION=4.0.1
ARG MUMMER_SHA256=bc20ae2701a0b2e323e4e515b7cfa18a0f0cb34a4ff5844b289b2de0154e3d3e
ARG MUMMER_TAG_COMMIT=eb734606f2d516f42a0e0dce7a116bfb88ec1ebf
ARG MUMMERPLOT_ORIGINAL_SHA256=4a58a8ba1305c475237fcc809c770de8c3af1dc2dacdccd4401cf0680a420e90
ARG MUMMERPLOT_PATCH_SHA256=9087f4982ff073229b20745062444d919f7362de5f5a1d4cc8efcde13c740e3c
ARG MUMMERPLOT_PATCHED_SOURCE_SHA256=b93eb8f88547eec68e17a56410706e9f11deb3535eaf7227afb4f317ce8a6129
ARG MUMMERPLOT_PATCHED_INSTALLED_SHA256=f8eef4a5c3a9694b51539c6786cd779adefd466c6fd679be303f813ff026e739
ARG MUMMER_LICENSE_SHA256=bfa1e6460e4086c49f80a22ee90305e11461c77983c20f2beaa480953a66fa05
ARG MUMMER_COPYRIGHT_SHA256=9469bbabef5583edf9995e2bc5b0f62d8c611ccb22374e2a0f6f2567f1b6a146
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    for attempt in 1 2 3 4 5; do \
        if apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            ca-certificates \
            curl \
            g++ \
            gawk \
            make \
            patch \
            perl; then \
            break; \
        fi; \
        if [ "$attempt" = 5 ]; then exit 1; fi; \
        apt-get -o Acquire::Retries=5 update; \
        sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/mummer-build

COPY docker/patches/0001-only-signal-an-x11-listener.patch /tmp/mummerplot.patch

RUN set -eux; \
    echo "${MUMMERPLOT_PATCH_SHA256}  /tmp/mummerplot.patch" | sha256sum -c -; \
    curl -fsSL -o mummer.tar.gz "https://github.com/mummer4/mummer/releases/download/v${MUMMER_VERSION}/mummer-${MUMMER_VERSION}.tar.gz"; \
    echo "${MUMMER_SHA256}  mummer.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf mummer.tar.gz -C src --strip-components=1; \
    echo "${MUMMERPLOT_ORIGINAL_SHA256}  src/scripts/mummerplot.pl" | sha256sum -c -; \
    patch --batch -d src -p1 < /tmp/mummerplot.patch; \
    echo "${MUMMERPLOT_PATCHED_SOURCE_SHA256}  src/scripts/mummerplot.pl" | sha256sum -c -

WORKDIR /tmp/mummer-build/src

RUN set -eux; \
    ./configure --prefix=/opt/mummer --disable-dependency-tracking; \
    make -j"$(nproc)"; \
    make install; \
    echo "${MUMMERPLOT_PATCHED_INSTALLED_SHA256}  /opt/mummer/bin/mummerplot" | sha256sum -c -; \
    rm -rf /opt/mummer/include /opt/mummer/lib/pkgconfig; \
    rm -f /opt/mummer/lib/libumdmummer.a /opt/mummer/lib/libumdmummer.la; \
    mkdir -p /opt/mummer/share/doc/mummer4 /opt/mummer/share/licenses/mummer4; \
    cp README.md INSTALL.md ChangeLog /opt/mummer/share/doc/mummer4/; \
    printf '%s\n' \
        "upstream_release=v${MUMMER_VERSION}" \
        "upstream_tag_commit=${MUMMER_TAG_COMMIT}" \
        "source_sha256=${MUMMER_SHA256}" \
        "mummerplot_patch_sha256=${MUMMERPLOT_PATCH_SHA256}" \
        "mummerplot_patched_source_sha256=${MUMMERPLOT_PATCHED_SOURCE_SHA256}" \
        > /opt/mummer/share/doc/mummer4/source.txt; \
    curl -fsSL -o /opt/mummer/share/licenses/mummer4/LICENSE.md "https://raw.githubusercontent.com/mummer4/mummer/v${MUMMER_VERSION}/LICENSE.md"; \
    echo "${MUMMER_LICENSE_SHA256}  /opt/mummer/share/licenses/mummer4/LICENSE.md" | sha256sum -c -; \
    curl -fsSL -o /opt/mummer/share/licenses/mummer4/COPYRIGHT "https://raw.githubusercontent.com/mummer4/mummer/v${MUMMER_VERSION}/COPYRIGHT"; \
    echo "${MUMMER_COPYRIGHT_SHA256}  /opt/mummer/share/licenses/mummer4/COPYRIGHT" | sha256sum -c -

FROM debian:12-slim@sha256:88200866dfff7ea7f5cbcb6ec7c8a701889efe6fe859fe64d6990e4b07ea4171

ARG MUMMER_VERSION=4.0.1
ARG MUMMER_SMOKE_SHA256=ea0dabb3801c9ed3df92fdc5fbb9a1de68e3139c6d9f037463dea753c4d3ff02
ENV DEBIAN_FRONTEND=noninteractive

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    for attempt in 1 2 3 4 5; do \
        if apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            bash \
            ca-certificates \
            coreutils \
            file \
            gawk \
            gnuplot-nox \
            gzip \
            libgomp1 \
            libstdc++6 \
            perl \
            sed \
            zlib1g; then \
            break; \
        fi; \
        if [ "$attempt" = 5 ]; then exit 1; fi; \
        apt-get -o Acquire::Retries=5 update; \
        sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/mummer /opt/mummer
COPY docker/mummer4-smoke.sh /opt/mummer/share/testdata/mummer4-smoke.sh

ENV PATH=/opt/mummer/bin:/opt/mummer/libexec/mummer:${PATH}
ENV LD_LIBRARY_PATH=/opt/mummer/lib

RUN set -eux; \
    echo "${MUMMER_SMOKE_SHA256}  /opt/mummer/share/testdata/mummer4-smoke.sh" | sha256sum -c -; \
    chmod 0755 /opt/mummer/share/testdata/mummer4-smoke.sh; \
    find /opt/mummer/bin /opt/mummer/libexec/mummer -maxdepth 1 -type f -perm /111 -exec ln -s {} /usr/local/bin/ \;

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=mummer4

RUN set -eux; \
    for cmd in nucmer promer dnadiff mummer delta-filter show-coords show-snps show-diff show-aligns show-tiling mummerplot repeat-match mgaps annotate combineMUMs exact-tandems gnuplot perl gawk bash sed grep ldd mktemp tail; do \
        command -v "$cmd" >/dev/null; \
    done; \
    /opt/mummer/share/testdata/mummer4-smoke.sh buildtime; \
    find /opt/mummer -type f -perm /111 -exec sh -c 'for f do if file "$f" | grep -q "ELF"; then ldd "$f"; fi; done' sh {} + > /tmp/mummer4-ldd.txt; \
    if grep -F "not found" /tmp/mummer4-ldd.txt; then exit 1; fi; \
    rm -f /tmp/mummer4-ldd.txt
