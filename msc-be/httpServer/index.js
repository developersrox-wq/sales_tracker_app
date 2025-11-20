import express from 'express';
import { Routes } from './router/index.js';
import bodyParser from 'body-parser';

// Instance of Express Application
const app = express();

// Configuration
app.disable('x-powered-by');
app.use(bodyParser.json());

// Append Routes to the app
app.use(function(req, res, nxt) {
    res.setHeaders(new Headers({
        'Access-Control-Allow-Origin' : '*',
        'Access-Control-Allow-Credentials': 'false',
        'Access-Control-Allow-Methods' : 'POST, PUT, DELETE'
    }));

    nxt();
});
app.use(Routes);

// Server Initiator
export default function initServer(PORT) {
    app.listen(PORT, function() {
        console.log(`HttpServer Running on PORT: ${PORT}`);
    });
}
