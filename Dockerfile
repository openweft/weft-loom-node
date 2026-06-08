# weft-loom-node — Node.js compile/run sandbox image for weft-loom.
#
# Consumed by weft-agent when a weft-loom compile job has
# language="javascript" or language="typescript". JS is interpreted ;
# the "compile" job typically runs npm install then npm test or
# the project's build script (vite build, tsc -p, esbuild, etc.).
# Default command runs `npm install && npm test`.
#
# Invocation contract :
#
#   docker run --rm \
#     -v <project>:/workspace:ro \
#     -v <scratch>:/workspace/.build:rw \
#     ghcr.io/openweft/weft-loom-node \
#     /bin/sh -c "cd /workspace && npm install && npm test"

FROM node:22-bookworm-slim

# build-essential covers native modules (sharp / canvas / better-
# sqlite3 / etc.) ; git for git+ pip-style npm installs.
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        build-essential \
        git \
        ca-certificates \
        python3 \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# node's image already has a `node` user uid 1000 ; reuse it as the
# build identity rather than minting a parallel uid that fights the
# stock npm cache layout.
RUN mkdir -p /workspace && chown node:node /workspace

USER node
WORKDIR /workspace

CMD ["/bin/sh", "-c", "npm install && npm test"]

LABEL org.opencontainers.image.title="weft-loom-node"
LABEL org.opencontainers.image.description="Node.js compile/run sandbox for weft-loom (Node 22 + npm + build-essential)"
LABEL org.opencontainers.image.source="https://github.com/openweft/weft-loom-node"
LABEL org.opencontainers.image.licenses="BSD-3-Clause"
