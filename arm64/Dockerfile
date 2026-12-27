FROM golang:1.27.5-trixie@sha256:9e90ede802d84ae4c908cea5ebd9751386bd5c925d94e51c45b38844341e4e50 AS source
WORKDIR /src
COPY build.sh ./
FROM source AS ctools
RUN apt-get update && apt-get install -y --no-install-recommends cmake && rm -rf /var/lib/apt/lists/*
FROM ctools AS game-build
COPY patches/ktx-hardening.patch patches/
RUN sh build.sh mvdsv
FROM source AS tv-build
COPY patches/qtv-*.patch patches/
RUN sh build.sh qtv
FROM ctools AS proxy-build
COPY patches/qwfwd-local.patch patches/
RUN sh build.sh qwfwd

FROM debian:trixie-slim@sha256:faa19aad47c2bab02ff384beff2e98af8a452d6a089015a639b502e123d48979 AS runtime
COPY --chmod=0444 start.sh /opt/
WORKDIR /run/qw
USER 65532:65532
ENTRYPOINT ["/bin/sh", "/opt/start.sh"]

FROM runtime AS mvdsv
COPY --from=game-build /out/ /opt/
COPY --chmod=0444 config/server.cfg /opt/
CMD ["mvdsv"]

FROM runtime AS qtv
COPY --from=tv-build /out/ /opt/
COPY --chmod=0444 config/qtv.cfg /opt/
CMD ["qtv"]

FROM runtime AS qwfwd
COPY --from=proxy-build /out/ /opt/
CMD ["qwfwd"]
