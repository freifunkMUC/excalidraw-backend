FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS build

WORKDIR /excalidraw-backend

COPY package*.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src ./src
RUN npm run build && npm prune --omit=dev

FROM node:26-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e

# Keep the Debian packages current; the base image is rebuilt less often.
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/* \
    # npm and corepack are not needed to run the server.
    /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/corepack \
    /usr/local/bin/npm /usr/local/bin/npx /usr/local/bin/corepack

WORKDIR /excalidraw-backend

COPY --from=build --chown=node:node /excalidraw-backend/package*.json ./
COPY --from=build --chown=node:node /excalidraw-backend/node_modules ./node_modules
COPY --from=build --chown=node:node /excalidraw-backend/dist ./dist

USER node

EXPOSE 80
EXPOSE 9090

CMD ["node", "dist/index.js"]
