# ─── BUILD ─────────────────────────────────
FROM node:26.13.1-alpine AS build

WORKDIR /app

COPY package.json package-lock.json ./

RUN npm ci

COPY . .

RUN npm run build


# ─── DEVELOPMENT ───────────────────────────
FROM node:26.13.1-alpine AS development

WORKDIR /app

COPY --from=build /app /app

EXPOSE 5173

ENTRYPOINT ["tail", "-f", "/dev/null"]
