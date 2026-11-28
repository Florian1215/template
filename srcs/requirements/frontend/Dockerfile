##### Base build
FROM node:22-alpine AS base

WORKDIR /app
COPY package*.json ./
RUN npm ci


##### Development build (sources are bind-mounted in /app)
FROM base AS development

ENV NODE_ENV=development
EXPOSE 4200
CMD ["npm", "run", "dev"]


##### Production build
FROM base AS production-build

COPY . .
ENV NODE_ENV=production
RUN npm run build


##### Production runtime
FROM node:22-alpine AS production

WORKDIR /app
ENV NODE_ENV=production

COPY --from=production-build /app/package*.json ./
RUN npm ci --omit=dev

COPY --from=production-build --chown=node:node /app/.next ./.next
COPY --from=production-build /app/public ./public
COPY --from=production-build /app/next.config.ts ./

USER node
EXPOSE 4200
CMD ["npm", "start"]
