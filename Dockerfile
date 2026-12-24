FROM debian:bookworm

ARG kubeconform_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG KC_RELEASE

RUN mkdir -p /output/usr/bin
RUN mkdir -p /output/usr/share/doc/kubeconform
RUN mkdir -p /output/DEBIAN

COPY ${KC_RELEASE}/kubeconform /output/usr/bin/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst /output/DEBIAN/postinst
COPY output/copyright /output/usr/share/doc/kubeconform/
COPY output/changelog.Debian /output/usr/share/doc/kubeconform/
COPY output/README.md /output/usr/share/doc/kubeconform/

RUN sed -i "s/FULL_VERSION/$FULL_VERSION/" /output/usr/share/doc/kubeconform/changelog.Debian
RUN gzip -9n /output/usr/share/doc/kubeconform/changelog.Debian
RUN sed -i "s/kubeconform_VERSION/$kubeconform_VERSION/" /output/DEBIAN/control
RUN sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control
RUN sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# A 002 umask on the build host leaks group-write through COPY: normalise
# the modes, then restore the executables.
RUN chmod -R u=rwX,go=rX /output && \
    chmod 755 /output/usr/bin/kubeconform /output/DEBIAN/postinst

RUN dpkg-deb -Zxz --build /output /kubeconform_${FULL_VERSION}.deb
