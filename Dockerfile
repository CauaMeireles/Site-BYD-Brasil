# Imagem leve de Nginx para servir o site estático
FROM nginx:1.27-alpine

# Remove a página padrão do Nginx
RUN rm -rf /usr/share/nginx/html/*

# Copia o site para o diretório público do Nginx
COPY index.html /usr/share/nginx/html/

# (Opcional) se você criar uma pasta com imagens reais dos carros, descomente:
# COPY assets/ /usr/share/nginx/html/assets/

# O Nginx escuta na porta 80 dentro do container
EXPOSE 80

# Mantém o Nginx em primeiro plano (necessário em containers)
CMD ["nginx", "-g", "daemon off;"]
