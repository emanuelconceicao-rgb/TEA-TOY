# Estágio 1: Build
FROM debian:stable-slim AS build-env

# Instala dependências do sistema
RUN apt-get update && apt-get install -y \
    curl git wget unzip xz-utils libglu1-mesa \
    && rm -rf /var/lib/apt/lists/*

# Instala o Flutter SDK
RUN git clone https://github.com/flutter/flutter.git -b stable /usr/local/flutter
ENV PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

# Pre-download dos binários do Flutter
RUN flutter doctor

# Prepara o projeto
WORKDIR /app
COPY . .
RUN flutter pub get
RUN flutter build web

# Estágio 2: Servidor Web leve (Nginx)
FROM nginx:alpine
# Copia o resultado do build para a pasta que o Nginx serve
COPY --from=build-env /app/build/web /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]