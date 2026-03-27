var createError = require('http-errors');
var express = require('express');
var path = require('path');
var cookieParser = require('cookie-parser');
var logger = require('morgan');
const http = require('http');
const swaggerUi = require('swagger-ui-express');
const swaggerSpec = require('./swagger');

const { connectToMongoDB } = require('./db/db');
const body_parser = require('body-parser');

// import routers
const userRouter = require("./routers/user.router");
const musicRouter = require("./routers/music.router");

// import models
const UserModel = require('./models/user.model');
const MusicModel = require('./models/music.model');

var app = express();

require("dotenv").config();

app.use(logger('dev'));
app.use(express.json());
app.use(express.urlencoded({ extended: false }));
app.use(cookieParser());
app.use(express.static(path.join(__dirname, 'public')));
app.use(body_parser.json());
app.use("/musics", express.static(path.join(__dirname, "public", "musics"))); // ajouter folder pour image

// routers
app.use('/auth', userRouter);
app.use('/music', musicRouter);
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerSpec));
app.get('/api-docs.json', (req, res) => {
  res.setHeader('Content-Type', 'application/json');
  res.send(swaggerSpec);
});

// catch 404 and forward to error handler
app.use(function (req, res, next) {
  next(createError(404));
});

// error handler
app.use(function (err, req, res, next) {
  res.locals.message = err.message;
  res.locals.error = req.app.get('env') === 'development' ? err : {};

  // retourner l'erreur en JSON
  res.status(err.status || 500).json({
    status: false,
    message: err.message,
    error: req.app.get('env') === 'development' ? err : {}
  });
});

const server = http.createServer(app);
server.listen(process.env.PORT, '0.0.0.0', () => {
  connectToMongoDB();
  console.log("app is running on port", process.env.PORT);
});

module.exports = app;
