const { createProxyMiddleware } = require('http-proxy-middleware');

module.exports = function (app) {
  app.use(
    '/mavenBoard',
    createProxyMiddleware({ target: 'http://localhost:8081' })
  );
};