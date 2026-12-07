const { defineConfig } = require('playwright/test');

module.exports = defineConfig({
  use: {
    baseURL: 'http://127.0.0.1:8077',
    channel: 'chrome',
    launchOptions: {
      args: ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'],
    },
  },
  webServer: {
    command: 'python -m http.server 8077 --bind 127.0.0.1 --directory ../../build/web',
    url: 'http://127.0.0.1:8077',
    reuseExistingServer: false,
  },
});
