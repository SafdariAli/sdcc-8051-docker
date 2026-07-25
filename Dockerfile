# ============================================================
# Stage 1 - Build SDCC from source
# ============================================================
# Base image pinned for reproducible builds
FROM alpine:3.24.1 AS builder

# Install build dependencies
RUN apk add --no-cache \
    build-base \
    autoconf \
    automake \
    libtool \
    bison \
    flex \
    patch \
    wget \
    tar \
    bzip2 \
    python3 \
    zlib \
    zlib-dev \
    boost-dev \
    boost-static

# Download SDCC development snapshot
WORKDIR /tmp

ARG SDCC_SNAPSHOT=20260715-16701

RUN wget -O sdcc-src.tar.bz2 \
    "https://sourceforge.net/projects/sdcc/files/snapshot_builds/sdcc-src/sdcc-src-${SDCC_SNAPSHOT}.tar.bz2/download"

RUN tar -xjf sdcc-src.tar.bz2 && rm sdcc-src.tar.bz2

# Normalize extracted directory name
RUN if [ -d "sdcc-src-${SDCC_SNAPSHOT}" ]; then \
        mv "sdcc-src-${SDCC_SNAPSHOT}" sdcc-src ; \
    elif [ -d "sdcc" ]; then \
        mv sdcc sdcc-src ; \
    elif [ ! -d "sdcc-src" ]; then \
        echo "Unable to locate extracted SDCC source directory." && exit 1 ; \
    fi

WORKDIR /tmp/sdcc-src

# Configure only the required MCS-51 backend
RUN ./configure \
    --prefix=/usr/local \
    --enable-device-lib \
    --disable-ucsim \
    --disable-ds390-port \
    --disable-ds400-port \
    --disable-hc08-port \
    --disable-s08-port \
    --disable-pic14-port \
    --disable-pic16-port \
    --disable-z80-port \
    --disable-z180-port \
    --disable-r2k-port \
    --disable-r2ka-port \
    --disable-r3ka-port \
    --disable-r4k-port \
    --disable-r5k-port \
    --disable-r6k-port \
    --disable-sm83-port \
    --disable-tlcs90-port \
    --disable-ez80-port \
    --disable-z80n-port \
    --disable-r800-port \
    --disable-stm8-port \
    --disable-pdk13-port \
    --disable-pdk14-port \
    --disable-pdk15-port \
    --disable-pdk16-port \
    --disable-mos6502-port \
    --disable-mos65c02-port \
    --disable-f8-port \
    --disable-f8l-port

RUN make -j"$(nproc)"

RUN make install DESTDIR=/tmp/install

# ============================================================
# Stage 2 - Runtime image
# ============================================================
# Base image pinned for reproducible builds
FROM alpine:3.24.1


LABEL org.opencontainers.image.title="SDCC 8051 Toolchain"
LABEL org.opencontainers.image.description="Lightweight SDCC toolchain for Intel MCS-51 on Alpine Linux."
LABEL org.opencontainers.image.vendor="Mohammad-Ali Safdari"
LABEL org.opencontainers.image.licenses="MIT"
LABEL org.opencontainers.image.source="https://github.com/SafdariAli/sdcc-8051-docker"

RUN apk add --no-cache \
    libgcc \
    libstdc++ \
    zstd

COPY --from=builder /tmp/install/usr/local/ /usr/local/

ENV PATH="/usr/local/bin:${PATH}"
ENV SDCC_HOME="/usr/local"

# Verify installation during image build
RUN sdcc --version

CMD ["sdcc", "--version"]