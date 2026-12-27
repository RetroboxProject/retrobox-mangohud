# The tarball: see build.sh
FROM debian:bookworm AS build
WORKDIR /src
COPY scripts/common.sh scripts/install-build-deps.sh scripts/
COPY packaging/build-deps-deb.txt packaging/
COPY patches/BASE patches/
RUN scripts/install-build-deps.sh
COPY . .
# (not in the folder of retrobox-core, whose installer replaces it whole)
ENV PREFIX=/opt/retrobox-mangohud
ARG MH_REF MH_BUILD_EPOCH
RUN scripts/fetch.sh work/src && scripts/build.sh work/src && scripts/build-tarball.sh work/src /dist

FROM scratch
COPY --from=build /dist /
