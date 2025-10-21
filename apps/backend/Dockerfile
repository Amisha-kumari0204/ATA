FROM node:20-alpine

WORKDIR /app

# Copy package files
COPY apps/backend/package.json ./

# Install production dependencies only
RUN npm install --only=production

# Copy source code
COPY apps/backend/src/ ./src/
COPY apps/backend/server.js .

# Expose the port the app runs on
ENV PORT=8080
EXPOSE 8080

# Start the application
CMD ["node", "server.js"]