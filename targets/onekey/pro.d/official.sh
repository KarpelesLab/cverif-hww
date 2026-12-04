# Runs in the OneKey Pro build container (see onekey_pro_in_env in ../pro.sh), from the
# checkout at CI's path: the steps of .github/workflows/build-pro.yml, before signing.
set -e -o pipefail
trap 'chown -R "$HOST_UID:$HOST_GID" . /home/runner /hww' EXIT
rm -rf core/build
nix-shell --run "poetry install"
for t in $MAKE_TARGETS; do
    nix-shell --run "poetry run make -C core $t JOBS=$JOBS"
done
cp "$BIN" /hww/official.bin
cp "$ELF" /hww/official.elf
