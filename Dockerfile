FROM node:24-bookworm-slim AS builder
WORKDIR /app
RUN corepack enable

# Install dependencies on Linux
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# Copy source files
COPY . .

# Public site URL is needed during build
ARG EMDASH_SITE_URL
ENV EMDASH_SITE_URL=${EMDASH_SITE_URL}

# Build Astro
RUN pnpm build


# =====================================
# Runtime Stage
# =====================================
FROM node:24-bookworm-slim AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV HOST=0.0.0.0
ENV PORT=4321

# Copy production build
COPY --from=builder /app/dist ./dist

# Includes workerd and sandbox dependencies
COPY --from=builder /app/node_modules ./node_modules

COPY --from=builder /app/package.json ./package.json

# Persistent data directory
RUN mkdir -p /app/data /app/node_modules/.astro/sessions \
    && chown -R node:node /app/data /app/node_modules/.astro

USER node

EXPOSE 4321

CMD ["node", "./dist/server/entry.mjs"]

