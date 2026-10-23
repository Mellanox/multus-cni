# This Dockerfile is used to build the image available on DockerHub
FROM golang:1.26.10 as build

# Add everything
ADD . /usr/src/multus-cni

ARG TARGETPLATFORM
RUN  cd /usr/src/multus-cni && \
     ./hack/build-go.sh

FROM nvcr.io/nvidia/distroless/go:v4.1.6
LABEL org.opencontainers.image.source https://github.com/k8snetworkplumbingwg/multus-cni
COPY --from=build /usr/src/multus-cni/bin/multus /usr/src/multus-cni/bin/
COPY --from=build /usr/src/multus-cni/LICENSE /usr/src/multus-cni/LICENSE
WORKDIR /

COPY --from=build /usr/src/multus-cni/bin/thin_entrypoint /
CMD ["/thin_entrypoint"]
