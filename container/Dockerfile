FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates cmake curl git ninja-build openssh-client qemu-user \
    && rm -rf /var/lib/apt/lists/*

ARG SDK_REV=824b817f889c2cbff1d48fcdb18ab494a68f69d1
ENV LUCKFOX_TOOLCHAIN=/opt/luckfox-toolchain
RUN set -eu; path=tools/linux/toolchain/arm-rockchip830-linux-uclibcgnueabihf; \
    git init -q /tmp/sdk; cd /tmp/sdk; \
    git remote add origin https://github.com/LuckfoxTECH/luckfox-pico.git; \
    git config remote.origin.promisor true; \
    git config remote.origin.partialclonefilter blob:none; \
    git fetch --filter=blob:none --depth=1 origin "$SDK_REV"; \
    git sparse-checkout set --no-cone "/$path/"; git checkout -q --detach FETCH_HEAD; mv "$path" "$LUCKFOX_TOOLCHAIN"; \
    cd /; rm -rf /tmp/sdk

RUN pip install --no-cache-dir 'copier==9.19.1' \
    'specify-cli @ https://codeload.github.com/github/spec-kit/zip/18bd5a9b9fe150cd6bb7184daa5601722d189a89'

ARG CODEX_VERSION=0.174.0
RUN curl -fsSL "https://registry.npmjs.org/@openai/codex/-/codex-${CODEX_VERSION}-linux-x64.tgz" -o /tmp/codex.tgz \
    && echo '8e5c8e15326c377a93e4fc713120dfe3c3bb0f29582ec89d053ac8c36fb29052  /tmp/codex.tgz' | sha256sum -c - \
    && mkdir /opt/codex && tar xzf /tmp/codex.tgz -C /opt/codex --strip-components=3 package/vendor/x86_64-unknown-linux-musl \
    && rm /tmp/codex.tgz && ln -s /opt/codex/bin/codex /usr/local/bin/codex

ARG DEV_UID=1000
ARG DEV_GID=1000
RUN groupadd -g "$DEV_GID" dev && useradd -m -u "$DEV_UID" -g dev -s /bin/bash dev \
    && install -d -o dev -g dev /workspace /home/dev/.codex
USER dev
WORKDIR /workspace
CMD ["bash"]
