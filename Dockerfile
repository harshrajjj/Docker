# # Base Image
# FROM ubuntu

# RUN apt-get update
# RUN apt install -y curl
# # Install Node.js
# RUN curl -sL https://deb.nodesource.com/setup_25.x -o /tmp/nodesource_setup.sh
# RUN bash /tmp/nodesource_setup.sh
# RUN apt install -y nodejs

# #copy the project files to the container
# COPY index.js /home/app/index.js
# COPY package.json /home/app/package.json
# COPY package-lock.json /home/app/package-lock.json

# # Set the working directory
# WORKDIR /home/app

# # Install dependencies
# RUN npm install


# Base Image
FROM node:20.17.0-alpine3.19

WORKDIR /home/app/

COPY package*.json .
RUN npm install

# Copying the source code to docker image
COPY index.js index.js

COPY Dockerfile Dockerfile


# Expose the port on which the application will run
ENV PORT=8000
EXPOSE 8000

CMD [ "npm", "start" ]