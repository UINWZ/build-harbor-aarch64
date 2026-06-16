GIT_BRANCH="v2.14.4"

# first step: clone harbor ARM code
git clone https://github.com/alanpeng/harbor-arm.git

# Fix: redis-conf.patch path no longer exists in the 5.0 branch of vmware/photon; use 4.0 branch
sed -i 's|vmware/photon/5.0/SPECS/redis/redis-conf.patch|vmware/photon/4.0/SPECS/redis/redis-conf.patch|g' harbor-arm/redis/rpm_builder.sh

# Replace dev-arm image tag
sed -i "s#dev-arm#${GIT_BRANCH}-aarch64#g" harbor-arm/Makefile

# execute build command：Download harbor source code
cd harbor-arm
git clone --branch ${GIT_BRANCH} https://github.com/goharbor/harbor.git src/github.com/goharbor/harbor

# Fix: net-tools is not available in Photon OS 5.0 package repos; it is not needed in the db container
sed -i 's/tdnf install -y util-linux net-tools/tdnf install -y util-linux/g' src/github.com/goharbor/harbor/make/photon/db/Dockerfile.base
cp -f ../harbor/Makefile src/github.com/goharbor/harbor/
cp -f ../harbor/make/photon/Makefile src/github.com/goharbor/harbor/make/photon/
cp -f ../harbor/make/photon/portal/Dockerfile src/github.com/goharbor/harbor/make/photon/portal/
cp -f ../harbor/make/photon/registry/builder src/github.com/goharbor/harbor/make/photon/registry/
cp -f ../harbor/make/photon/registry/redis.patch src/github.com/goharbor/harbor/make/photon/registry/
cp -f ../harbor/src/portal/src/app/shared/components/about-dialog/about-dialog.component.html src/github.com/goharbor/harbor/src/portal/src/app/shared/components/about-dialog/

# compile redis
make compile_redis

# Prepare to build arm architecture image data:
make prepare_arm_data

# Replace build arm image parameters：
make pre_update

# Compile harbor components:
make compile COMPILETAG=compile_golangimage

# Build harbor arm image:
make build GOBUILDTAGS="include_oss include_gcs" BUILDBIN=true TRIVYFLAG=true GEN_TLS=true PULL_BASE_FROM_DOCKERHUB=false
