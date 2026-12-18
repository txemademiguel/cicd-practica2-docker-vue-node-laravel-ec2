# ETAPA 1: Compilación de la SPA Vue 3 con Node.js / Vite
FROM node:18-alpine AS build-stage
WORKDIR /app

# Instalar dependencias incluyendo herramientas de desarrollo
COPY package*.json ./
RUN npm install --include=dev

# Copiar el código fuente
COPY . .

# Compilar la aplicación estática
RUN npm run build

# ETAPA 2: Servidor Web Nginx
FROM nginx:alpine
RUN rm -rf /usr/share/nginx/html/*
COPY --from=build-stage /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
