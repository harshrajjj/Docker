FROM node:20-alpine3.19 as base


# Stage 1: Build Stuff
FROM base as builder

WORKDIR /home/build

COPY package*.json .
COPY tsconfig.json .

RUN npm install

COPY src/ src/

RUN npm run build

# Stage 2: Runner
FROM base as runner

WORKDIR /home/app


# Copy only the necessary files(dist) from the builder stage to the runner stage
#copy the dist folder and package.json files to the runner stage and ignore the rest of the files
COPY --from=builder /home/build/dist dist/
COPY --from=builder /home/build/package*.json .

# Only install production dependencies
RUN npm install --omit=dev 

# Create a non-root user and switch to it for security reasons
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nodejs

USER nodejs


EXPOSE 8000
ENV PORT=8000

CMD [ "npm", "start" ]

