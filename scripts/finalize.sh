#!/bin/bash
# finalize.sh SUFFIX : copy newest lineage zip to artifacts with suffix + sha256
mkdir -p /workspace/n910u-port/artifacts
Z=$(ls -t /var/tmp/n910u-out/target/product/trhpltexx/lineage-20.0-*-UNOFFICIAL-trhpltexx.zip | head -1)
D=/workspace/n910u-port/artifacts/$(basename ${Z%.zip})-$1.zip
cp -v "$Z" "$D"; cp -v /var/tmp/n910u-out/target/product/trhpltexx/boot.img /workspace/n910u-port/artifacts/boot-$1.img
cd /workspace/n910u-port/artifacts; sha256sum $(basename $D) boot-$1.img | tee -a SHA256SUMS; ls -l
