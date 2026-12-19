ARG DEBIAN_SUITE=forky
FROM debian:${DEBIAN_SUITE}

ARG DEBIAN_SUITE
ENV DEBIAN_FRONTEND=noninteractive

RUN rm -f /etc/apt/sources.list.d/debian.sources && \
    echo "deb http://deb.debian.org/debian ${DEBIAN_SUITE} main" > /etc/apt/sources.list && \
    if [ "${DEBIAN_SUITE}" != "sid" ] && [ "${DEBIAN_SUITE}" != "unstable" ]; then \
        echo "deb http://deb.debian.org/debian-security ${DEBIAN_SUITE}-security main" >> /etc/apt/sources.list && \
        echo "deb http://deb.debian.org/debian ${DEBIAN_SUITE}-updates main" >> /etc/apt/sources.list; \
    fi

# Packaging tools
RUN apt-get -q -y update && \
    apt-get -q -y install --no-install-recommends \
    build-essential \
    blhc \
    devscripts \
    dgit \
    dh-make \
    diffutils \
    dput-ng \
    equivs \
    git \
    lintian \
    patch \
    patchutils \
    quilt

# Build dependencies, taken straight from debian/control so they always
# match the packaging of the version being built
COPY debian/control /tmp/webkit-control
RUN apt-get -q -y update && \
    mk-build-deps --install --remove \
        --tool "apt-get -q -y --no-install-recommends" \
        /tmp/webkit-control && \
    rm -f /tmp/webkit-control *.buildinfo *.changes && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /webkit

CMD [ "dpkg-buildpackage", "-b", "-us", "-uc", "--hook-done=mv ../*.deb ../*.buildinfo ../*.changes /webkit/" ]
