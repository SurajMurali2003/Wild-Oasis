# Start a build stage named "build" with Node.js 22 and npm, which Vite needs.
FROM node:22-bookworm-slim AS build

# Set /app as the working folder inside the build stage.
WORKDIR /app

# Copy the npm manifests first so Docker can reuse the install layer when only source code changes.
COPY package.json package-lock.json ./

# Install the exact dependency versions in package-lock.json so builds are repeatable.
RUN npm ci

# Copy the app source and configuration Vite needs, excluding files listed in .dockerignore.
COPY . .

# Run the build script from package.json to generate the production files in /app/dist.
RUN npm run build

# Start the final image with Nginx, which serves the built files to browsers.
FROM nginx:alpine

# Install the Nginx config so refreshing a React route like /cabins loads the app correctly.
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy only the finished frontend files from the build stage into Nginx's web folder.
COPY --from=build /app/dist/ /usr/share/nginx/html/

# Document that Nginx listens on port 80 inside the container. Use -p 8080:80 to access it locally.
EXPOSE 80