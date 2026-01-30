// Server Entry Point
// Starts the Express server and handles graceful shutdown

import app from './app.js';
import { config, disconnectDatabase, disconnectRedis } from './config/index.js';

const PORT = config.PORT;
const HOST = config.HOST;

// Start server
const server = app.listen(PORT, HOST, () => {
  console.log(`GoalMate API Server`);
  console.log(`==================`);
  console.log(`Environment: ${config.NODE_ENV}`);
  console.log(`Server running at http://${HOST}:${PORT}`);
  console.log(`Health check: http://${HOST}:${PORT}/api/v1/health`);
  console.log(`==================`);
});

// Graceful shutdown handler
async function gracefulShutdown(signal: string): Promise<void> {
  console.log(`\nReceived ${signal}. Starting graceful shutdown...`);

  // Stop accepting new connections
  server.close(async () => {
    console.log('HTTP server closed');

    try {
      // Disconnect from databases
      await Promise.all([disconnectDatabase(), disconnectRedis()]);
      console.log('All connections closed');
      process.exit(0);
    } catch (error) {
      console.error('Error during shutdown:', error);
      process.exit(1);
    }
  });

  // Force close after 30 seconds
  setTimeout(() => {
    console.error('Forcefully shutting down after timeout');
    process.exit(1);
  }, 30000);
}

// Handle shutdown signals
process.on('SIGTERM', () => {
  void gracefulShutdown('SIGTERM');
});
process.on('SIGINT', () => {
  void gracefulShutdown('SIGINT');
});

// Handle uncaught exceptions and unhandled rejections
process.on('uncaughtException', (error) => {
  console.error('Uncaught Exception:', error);
  void gracefulShutdown('uncaughtException');
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('Unhandled Rejection at:', promise, 'reason:', reason);
});

export default server;
