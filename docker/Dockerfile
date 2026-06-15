FROM debian:12-slim AS builder

ARG MUMMER_VERSION=4.0.1
ARG MUMMER_SHA256=bc20ae2701a0b2e323e4e515b7cfa18a0f0cb34a4ff5844b289b2de0154e3d3e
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
            perl; then \
            break; \
        fi; \
        if [ "$attempt" = 5 ]; then exit 1; fi; \
        apt-get -o Acquire::Retries=5 update; \
        sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/mummer-build

RUN set -eux; \
    curl -fsSL -o mummer.tar.gz "https://github.com/mummer4/mummer/releases/download/v${MUMMER_VERSION}/mummer-${MUMMER_VERSION}.tar.gz"; \
    echo "${MUMMER_SHA256}  mummer.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf mummer.tar.gz -C src --strip-components=1

WORKDIR /tmp/mummer-build/src

RUN set -eux; \
    ./configure --prefix=/opt/mummer --disable-dependency-tracking; \
    make -j"$(nproc)"; \
    make install; \
    mkdir -p /opt/mummer/share/doc/mummer4 /opt/mummer/share/licenses/mummer4; \
    cp README.md INSTALL.md ChangeLog /opt/mummer/share/doc/mummer4/; \
    curl -fsSL -o /opt/mummer/share/licenses/mummer4/LICENSE.md "https://raw.githubusercontent.com/mummer4/mummer/v${MUMMER_VERSION}/LICENSE.md"; \
    echo "${MUMMER_LICENSE_SHA256}  /opt/mummer/share/licenses/mummer4/LICENSE.md" | sha256sum -c -; \
    curl -fsSL -o /opt/mummer/share/licenses/mummer4/COPYRIGHT "https://raw.githubusercontent.com/mummer4/mummer/v${MUMMER_VERSION}/COPYRIGHT"; \
    echo "${MUMMER_COPYRIGHT_SHA256}  /opt/mummer/share/licenses/mummer4/COPYRIGHT" | sha256sum -c -

FROM debian:12-slim

ARG MUMMER_VERSION=4.0.1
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

ENV PATH=/opt/mummer/bin:/opt/mummer/libexec/mummer:${PATH}
ENV LD_LIBRARY_PATH=/opt/mummer/lib

RUN set -eux; \
    find /opt/mummer/bin /opt/mummer/libexec/mummer -maxdepth 1 -type f -perm /111 -exec ln -s {} /usr/local/bin/ \;

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=mummer4

RUN set -eux; \
    for cmd in nucmer promer dnadiff mummer delta-filter show-coords show-snps show-diff show-aligns show-tiling mummerplot repeat-match mgaps annotate combineMUMs exact-tandems gnuplot perl gawk; do \
        command -v "$cmd" >/dev/null; \
    done; \
    nucmer -V 2>&1 | grep -Fx "${MUMMER_VERSION}" >/dev/null; \
    nucmer --help 2>&1 | grep -F "Usage: nucmer" >/dev/null; \
    promer -h 2>&1 | grep -F "USAGE: promer" >/dev/null; \
    dnadiff -h 2>&1 | grep -F "USAGE: dnadiff" >/dev/null; \
    mummerplot -h 2>&1 | grep -F "USAGE: mummerplot" >/dev/null; \
    tmp=/tmp/taf-mummer4-build-check; \
    rm -rf "$tmp"; \
    mkdir -p "$tmp"; \
    cd "$tmp"; \
    printf ">ref\n" > ref.fa; \
    i=0; \
    while [ "$i" -lt 20 ]; do printf "ACGTTGCAAGTCGATCGTACGATCGTAGCTAG" >> ref.fa; i=$((i + 1)); done; \
    printf "\n" >> ref.fa; \
    printf ">qry\n" > qry.fa; \
    i=0; \
    while [ "$i" -lt 20 ]; do printf "ACGTTGCAAGTCGATCGTACGATCGTAGCTAG" >> qry.fa; i=$((i + 1)); done; \
    printf "\n" >> qry.fa; \
    nucmer -p smoke ref.fa qry.fa; \
    test -s smoke.delta; \
    delta-filter -m smoke.delta > smoke.m.delta; \
    test -s smoke.m.delta; \
    show-coords -T -H smoke.m.delta > smoke.coords; \
    test -s smoke.coords; \
    mummer -mum -b -c ref.fa qry.fa > smoke.mums; \
    test -s smoke.mums; \
    dnadiff -p diff ref.fa qry.fa; \
    test -s diff.report; \
    mummerplot -p plot -t png smoke.delta; \
    test -s plot.gp; \
    test -s plot.png; \
    cd /; \
    rm -rf "$tmp"; \
    find /opt/mummer -type f -perm /111 -exec sh -c 'for f do if file "$f" | grep -q "ELF"; then ldd "$f"; fi; done' sh {} + > /tmp/mummer4-ldd.txt; \
    if grep -F "not found" /tmp/mummer4-ldd.txt; then exit 1; fi; \
    rm -f /tmp/mummer4-ldd.txt
