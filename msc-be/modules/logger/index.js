import chalk from "chalk";
import { createWriteStream } from "fs";

export function customLogger(prefix) {
  return function(message, type = "info") {
  switch (type) {
    case "info":
      console.log(chalk.blue(`${prefix} ${message}`));
      break;
    case "warn":
      console.warn(chalk.yellow(`${prefix} ${message}`));
      break;
    case "error":
      console.error(chalk.red(`${prefix} ${message}`));
      break;
    case "success":
      console.log(chalk.green(`${prefix} ${message}`));
      break;
    case "close":
      console.warn(chalk.magenta(`${prefix} ${message}`));
      break;
    default:
      console.log(`${prefix} ${message}`);
  }
    }
}

export function fileLogger(path) {
  const file = createWriteStream(path, { flags : 'a' });
  const BUFFER_THRESHOLD = 1000;

  var buffers = [];
  var flushTimer = null;
  var writing = false;
  var drainScheduled = false;

  function flush() {
    if (writing || buffers.length == 0) return;
    
    writing = true;
    
    var temporaryBuffer = Buffer.concat(buffers);
    buffers = [];

    var canSendMore = file.write(temporaryBuffer, function(err) {
      writing = false;
      if (err) buffers.push(temporaryBuffer);
      
      if (buffers.length > 0) flush();
    });

    if (!canSendMore && !drainScheduled) {
      drainScheduled = true;
      
      file.once('drain', function() {
        drainScheduled = false;
        flush();
      })
    }
  }

  function setFlushTimer() {
    flushTimer = setImmediate(() => {
      flush();
      flushTimer = null;
    });
  }

  function stringToBuffer(message) {
    return Buffer.from(`[${new Date().toISOString()}] ${message}\n`);
  }

  return {
    close : function() {
      if (buffers.length > 0 && flushTimer == null) flush();  
      return new Promise(resolve => file.end(resolve));
    },
    write : function(message) {
      buffers.push(stringToBuffer(message));

      if (buffers.length >= BUFFER_THRESHOLD) {
        flush();
      } else if (!flushTimer) {
        setFlushTimer();
      }
   } 
  };
};