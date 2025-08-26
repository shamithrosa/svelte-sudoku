FROM node:16-alpine AS build

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy source code
COPY . .

# Build the app
RUN npm run build

# Production stage
FROM node:16-alpine

WORKDIR /app

# Copy package files and install production dependencies
COPY package*.json ./
RUN npm install --only=production

# Copy built app
COPY --from=build /app/public ./public
COPY --from=build /app/package.json ./

# Expose port
EXPOSE 3000

# Start the application
CMD ["npm", "run", "serve"]
