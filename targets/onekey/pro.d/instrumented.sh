# Runs in the OneKey Pro build container (see onekey_pro_in_env in ../pro.sh): the
# official build again, with every arm-none-eabi-gcc/ar/as call of $VERIFIED_TARGET recorded
# (lib/container/ccwrap.sh), then the source bundle of $ELF.
set -e -o pipefail
trap 'chown -R "$HOST_UID:$HOST_GID" . /home/runner /hww' EXIT
rm -rf core/build /hww/cclog /hww/ccwrap /hww/bundle
cat >/tmp/inner.sh <<'INNER'
set -e -o pipefail
for t in $MAKE_TARGETS; do
    if [ "$t" = "$VERIFIED_TARGET" ]; then
        mkdir -p /hww/cclog /hww/ccwrap
        for x in arm-none-eabi-gcc arm-none-eabi-ar arm-none-eabi-as; do ln -sf /hww-lib/ccwrap.sh /hww/ccwrap/$x; done
        # nix-shell put the toolchain on PATH: the wrappers go in front of it here.
        HWW_CCLOG=/hww/cclog PATH=/hww/ccwrap:$PATH poetry run make -C core "$t" JOBS="$JOBS"
    else
        poetry run make -C core "$t" JOBS="$JOBS"
    fi
done
cp "$BIN" /hww/instrumented.bin
poetry run python -I /hww-lib/export_bundle.py --log /hww/cclog --elf "$ELF" --out /hww/bundle
INNER
nix-shell --run "bash /tmp/inner.sh"
