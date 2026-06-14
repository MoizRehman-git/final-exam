FROM nginx:1.27-alpine

LABEL maintainer="student@example.com"
LABEL description="Static HTML web application served by Nginx for DevOps final lab"

COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
