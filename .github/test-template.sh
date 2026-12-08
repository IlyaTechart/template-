#!/usr/bin/env bash
set -euo pipefail

# Use the checked-out commit, including a PR merge commit, even when older release tags exist.
git archive HEAD | docker run --rm -i --network none luckfox-template-ci bash -euo pipefail -c '
    mkdir template
    tar -xf - -C template
    copier copy --defaults --data project_name=ci_sample ./template ./generated
    cd generated
    test ! -e .github
    test -s .copier-answers.yml

    cmake --workflow --preset host
    cmake --workflow --preset luckfox-ultra-w

    readelf -h build/luckfox-ultra-w/app | grep -E "Machine:[[:space:]]+ARM$"
'
