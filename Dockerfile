FROM node:26-alpine@sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e AS base

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci

COPY . .

FROM base AS migrations

CMD ["npx", "prisma", "migrate", "deploy"]

FROM base AS build

RUN npx prisma generate && npm run build && npm prune --omit=dev

FROM node:26-alpine@sha256:86e5f875d14818ce8131f24a3e8936c20694140045b8f03b645e60534852424e AS prod

ENV NODE_ENV=production

WORKDIR /app

COPY --from=build --chown=node:node /app/package.json ./package.json
COPY --from=build --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist

USER node

EXPOSE 3000

CMD ["node", "dist/main.js"]
