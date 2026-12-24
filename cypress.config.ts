import { defineConfig } from "cypress";
import webpack = require("@cypress/webpack-preprocessor");
import { addCucumberPreprocessorPlugin } from "@badeball/cypress-cucumber-preprocessor";
import fs = require('fs');
import child_process = require('child_process');

const getFiles = (path: string) => {
  return fs.readdirSync(`${__dirname}/${path}`)
}

async function setupNodeEvents(on: Cypress.PluginEvents, config: Cypress.PluginConfigOptions): Promise<Cypress.PluginConfigOptions> {

  // Cypress 16 only exposes the 'expose' configuration to the browser (and the preprocessor reads its options from there),
  // so copy the tags passed using '--env tags=...' or CYPRESS_TAGS (no longer mapped automatically) to keep the existing way of selecting the tests working
  config.expose = config.expose || {};
  const tags = config.env.tags || process.env.CYPRESS_TAGS;
  if (tags && !config.expose.tags) config.expose.tags = tags;

  // This is required for the preprocessor to be able to generate JSON reports after each run, and more,
  await addCucumberPreprocessorPlugin(on, config);
  
  on('task', {
    log(message) { console.log(message);return null;},
    // info(message) { console.info(message);return null;},
    // warn(message) { console.warn(message);return null;},
    error(message) { console.error(message);return null;},
    resolve(result) { return result;},
    // replacement for cy.exec (removed in Cypress 16), see cypress/support/commands.ts
    exec({ command, env, timeout }: { command: string, env: object, timeout: number }) {
      return new Promise(resolve => {
        child_process.exec(command, { env: { ...process.env, ...env }, timeout: timeout, maxBuffer: 256 * 1024 * 1024 }, (error, stdout, stderr) => {
          const code = error ? (typeof error.code === 'number' ? error.code : 1) : 0;
          resolve({ code: code, stdout: stdout.trim(), stderr: stderr.trim() });
        });
      });
    },
  });

  on(
    "file:preprocessor",
    webpack({
      webpackOptions: {
        resolve: {
          extensions: [".ts", ".js"],
          fallback: {
            "string_decoder": require.resolve("string_decoder/"),
          },
        },
        module: {
          rules: [
            {
              test: /\.ts$/,
              exclude: [/node_modules/],
              use: [
                {
                  loader: "ts-loader",
                },
              ],
            },
            {
              test: /\.feature$/,
              use: [
                {
                  loader: "@badeball/cypress-cucumber-preprocessor/webpack",
                  options: config,
                },
              ],
            },
          ],
        },
      },
    })
  );

  // add simulator ParkAndRide data set
  const parkAndRideDataFolder = './data/parkAndRide';
  config.expose.parkAndRide = getFiles(parkAndRideDataFolder).map(x => `${parkAndRideDataFolder}/${x}`);

  const geomobilityDataFolder = './data/geomobility';
  config.expose.geomobility = getFiles(geomobilityDataFolder).map(x => `${geomobilityDataFolder}/${x}`);

  // read user environment file
  function parseEnvironmentFile(filePath: string) {
    const content = filePath && fs.existsSync(filePath) && fs.readFileSync(filePath, 'utf-8');
    const lines = content?.split('\n').filter(x => !!x);
    const parsed = lines?.reduce((aggregated, line, _) => {
      const keyValue = line.split('=').map(x => x.trim());
      const key = keyValue[0];
      const value = keyValue[1];
      aggregated[key] = value;
      return aggregated;
    }, {});
    return parsed;
  }
  config.expose.userEnvironment = parseEnvironmentFile(config.env.userEnv);
  if (config.expose.userEnvironment) console.log("User Environment: ", config.expose.userEnvironment);
  
  // Make sure to return the config object as it might have been modified by the plugin.
  return config;
}

export default defineConfig({
  e2e: {
    specPattern: "**/*.feature",
    video: false,
    // videoUploadOnPasses: false,
    setupNodeEvents,
  },
});
