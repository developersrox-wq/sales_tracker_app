import configuration from "./env.json" with { type : "json" };
import connectDB from "./modules/db/mongodb/index.js";
import initServer from "./httpServer/index.js";
import { fileLogger } from "./modules/logger/index.js";

process.env = configuration;

async function main() {
    process.log = fileLogger('./logs/log.log');
    await connectDB();
    initServer(process.env.PORT);
}

main();