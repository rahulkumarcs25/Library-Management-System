const path = require("node:path");
require("dotenv").config({ path: path.join(__dirname, ".env") });

const { createApp } = require("./backend/app");
const { pool, verifyDatabase } = require("./backend/config/database");

const port = Number(process.env.PORT) || 3002;
const sessionSecret = process.env.SESSION_SECRET;
const isProduction = process.env.NODE_ENV === "production";
const databaseEnvironmentIsComplete = ["DB_HOST", "DB_USER", "DB_PASSWORD", "DB_NAME"]
  .every((name) => Boolean(process.env[name]));
const adminCredentialsAreSecure = Boolean(
  process.env.ADMIN_USERNAME
  && process.env.ADMIN_PASSWORD
  && !process.env.ADMIN_USERNAME.startsWith("replace-this")
  && !process.env.ADMIN_PASSWORD.startsWith("replace-this")
  && process.env.ADMIN_USERNAME.length >= 3
  && process.env.ADMIN_USERNAME.length <= 60
  && Buffer.byteLength(process.env.ADMIN_PASSWORD, "utf8") >= 12
  && Buffer.byteLength(process.env.ADMIN_PASSWORD, "utf8") <= 72
);

if (isProduction && (!databaseEnvironmentIsComplete
  || !adminCredentialsAreSecure
  || typeof sessionSecret !== "string"
  || sessionSecret.length < 32
  || sessionSecret.startsWith("replace-this"))) {
  throw new Error("Production requires MySQL settings, secure admin credentials, and a unique SESSION_SECRET of at least 32 characters.");
}

if (!sessionSecret || sessionSecret.length < 32 || sessionSecret.startsWith("replace-this")) {
  console.warn("No valid SESSION_SECRET configured; sessions will not survive server restarts.");
}

const app = createApp({ pool, sessionSecret });

async function startServer() {
  try {
    await verifyDatabase();
    app.locals.databaseAvailable = true;
    console.log("MySQL connected; student services are enabled.");
  } catch (error) {
    console.error("MySQL is unavailable; public pages will still load, but student services are disabled.", error.message);
  }

  return new Promise((resolve, reject) => {
    const server = app.listen(port);
    const onError = (error) => {
      server.removeListener("listening", onListening);
      if (error.code === "EADDRINUSE") {
        reject(new Error(`Port ${port} is already in use. Stop the existing server before starting another copy, or set PORT to an available port in .env.`));
        return;
      }
      reject(error);
    };
    const onListening = () => {
      server.removeListener("error", onError);
      console.log(`Library app running at http://localhost:${port}`);
      resolve(server);
    };

    server.once("error", onError);
    server.once("listening", onListening);
  });
}

if (require.main === module) {
  startServer().catch(async (error) => {
    console.error(error.message);
    try {
      await pool.end();
    } catch (closeError) {
      console.error("Could not close the MySQL pool after startup failed.", closeError.message);
    }
    process.exitCode = 1;
  });
}

module.exports = { app, startServer, pool };
