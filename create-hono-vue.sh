#!/bin/bash
# === Crear proyecto Cloudflare Workers + Hono + Vue 3 ===
# Requisitos: Node 18+, npm 9+, Wrangler CLI instalado globalmente (npm i -g wrangler)

echo "🚀 Creando proyecto Hono + Vue para Cloudflare Workers..."
read -p "Nombre del proyecto: " project

# Crear proyecto base de Hono para Cloudflare Workers
npm create hono@latest $project -- --template cloudflare-workers

cd $project

# Instalar dependencias
npm install

# Crear carpeta frontend con Vue 3 + Vite
npm create vite@latest frontend -- --template vue

# Instalar dependencias del frontend
cd frontend
npm install
cd ..

# Crear script de build integrado
echo '{
  "name": "'$project'",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "wrangler dev",
    "build": "cd frontend && npm run build && cd .. && wrangler deploy --dry-run",
    "deploy": "cd frontend && npm run build && cd .. && wrangler deploy"
  },
  "engines": {
    "node": ">=18"
  },
  "devDependencies": {},
  "dependencies": {
    "hono": "^4.6.0"
  }
}' > package.json

# Configurar Wrangler para servir frontend/dist y API
echo '
name = "'$project'"
main = "src/index.ts"
compatibility_date = "2024-04-01"

[site]
bucket = "./frontend/dist"
entry-point = "src"
' > wrangler.toml

# Ajustar el index.ts de Hono
mkdir -p src
echo '
import { Hono } from "hono"
import { serveStatic } from "hono/cloudflare-workers"

const app = new Hono()

// Ruta API de ejemplo
app.get("/api/hello", (c) => c.json({ message: "Hola desde Hono + Cloudflare Workers 🚀" }))

// Servir archivos estáticos (Vue SPA)
app.use("*", serveStatic({ root: "./frontend/dist" }))
app.use("*", serveStatic({ path: "./frontend/dist/index.html" }))

export default app
' > src/index.ts

echo "✅ Proyecto creado correctamente en ./$project"
echo ""
echo "➡️ Para iniciar:"
echo "cd $project"
echo "npm run dev"
