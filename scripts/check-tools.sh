#!/usr/bin/env bash
set -euo pipefail
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cd "$scratch"

cat > hello.c <<'C'
#include <Python.h>
#include <stdio.h>
int main(void) { puts("native-build-ok"); return 0; }
C
cc $(python3-config --includes) hello.c -o hello
test "$(./hello)" = native-build-ok
printf 'int main() { return 0; }\n' > hello.cpp
c++ hello.cpp -o hello-cpp
./hello-cpp
make --version | head -n 1
pkg-config --exists python3
test "$(printf '{"value":42}' | jq -r .value)" = 42
test "$(sqlite3 :memory: 'select 6 * 7;')" = 42
zip -q hello.zip hello.c
unzip -q hello.zip -d extracted
cmp hello.c extracted/hello.c
xz -k hello.c
xz -dc hello.c.xz | cmp hello.c -
ssh -V
gh --version
uv --version
uvx --version
uv venv --offline --python /usr/bin/python3 uv-env
uv-env/bin/python -c 'import sys; assert sys.prefix != sys.base_prefix'
playwright --version
node /opt/claude-smoke/smoke-browser.cjs
