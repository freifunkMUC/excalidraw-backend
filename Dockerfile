FROM node:22-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e AS build

WORKDIR /excalidraw-backend

COPY package*.json ./
RUN npm ci

COPY tsconfig.json ./
COPY src ./src
RUN npm run build && npm prune --omit=dev

FROM node:22-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e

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
