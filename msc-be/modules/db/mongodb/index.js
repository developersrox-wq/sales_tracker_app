import mongoose from "mongoose";
import messages from "./enums.json" with { type: "json" };
import { customLogger } from "../../logger/index.js";

const { DB } = messages;
const CONNECTION_RETRY_INTERVAL = messages.CONNECTION_RETRY_INTERVAL || 3000;
const customLog = customLogger('[mongo]');

let cachedConnection = null;

export default async function connectDB() {
  if (cachedConnection) return cachedConnection;

  cachedConnection = (async () => {
    const { readyState } = mongoose.connection;

    if (readyState === 1) {
      customLog(DB.ALREADY_CONNECTED, "warn");
      return mongoose.connection;
    }

    if (readyState === 2) {
      customLog(DB.CONNECTING, "warn");
      return mongoose.connection;
    }

    try {
      await mongoose.connect(DB.MONGO_URI, {
        maxPoolSize: DB.MONGO_MAX_POOL_SIZE,
        dbName: "items"
      });

      customLog(DB.CONNECTED, "success");
      bindConnectionEvents(mongoose.connection);

      return mongoose.connection;
    } catch (err) {
      customLog(`${DB.CONNECTION_ERROR}: ${err.message}`, "error");
      customLog(`Retrying in ${CONNECTION_RETRY_INTERVAL / 1000}s...`, "info");

      cachedConnection = null;
      await new Promise(res => setTimeout(res, CONNECTION_RETRY_INTERVAL));

      return connectDB();
    }
  })();

  return cachedConnection;
}

function bindConnectionEvents(conn) {
  if (conn.listenerCount("error") === 0) {
    conn.on("error", err => customLog(`${DB.CONNECTION_ERROR}: ${err.message}`, "error"));
  }

  if (conn.listenerCount("disconnected") === 0) {
    conn.on("disconnected", () => {
      cachedConnection = null;
      customLog(DB.RECONECTED_TRYING, "warn");
      setTimeout(connectDB, CONNECTION_RETRY_INTERVAL);
    });
  }

  if (conn.listenerCount("reconnected") === 0) {
    conn.on("reconnected", () => customLog(DB.RECONECTED_SUCCESSFUL, "success"));
  }

  if (conn.listenerCount("close") === 0) {
    conn.on("close", () => customLog(DB.CLOSED, "close"));
  }
}
