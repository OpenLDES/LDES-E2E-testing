/// <reference types="cypress" />
// ***********************************************
// This example commands.ts shows you how to
// create various custom commands and overwrite
// existing commands.
//
// For more comprehensive examples of custom
// commands please read more here:
// https://on.cypress.io/custom-commands
// ***********************************************
//
//
// -- This is a parent command --
// Cypress.Commands.add('login', (email, password) => { ... })
//
//
// -- This is a child command --
// Cypress.Commands.add('drag', { prevSubject: 'element'}, (subject, options) => { ... })
//
//
// -- This is a dual command --
// Cypress.Commands.add('dismiss', { prevSubject: 'optional'}, (subject, options) => { ... })
//
//
// -- This will overwrite an existing command --
// Cypress.Commands.overwrite('visit', (originalFn, url, options) => { ... })
//
// declare global {
//   namespace Cypress {
//     interface Chainable {
//       login(email: string, password: string): Chainable<void>
//       drag(subject: string, options?: Partial<TypeOptions>): Chainable<Element>
//       dismiss(subject: string, options?: Partial<TypeOptions>): Chainable<Element>
//       visit(originalFn: CommandOriginalFn, url: string, options: Partial<VisitOptions>): Chainable<Element>
//     }
//   }
// }

// -- Replacement for cy.exec (removed in Cypress 16) --
// Runs the shell command in the Node.js process using the 'exec' task (see cypress.config.ts)
// and keeps the cy.exec signature and result, so existing tests remain unchanged.
export interface ExecOptions {
  log: boolean;
  env: object;
  failOnNonZeroExit: boolean;
  timeout: number;
}

export interface ExecResult {
  code: number;
  stdout: string;
  stderr: string;
}

declare global {
  namespace Cypress {
    interface Chainable {
      exec(command: string, options?: Partial<ExecOptions>): Chainable<ExecResult>
    }
  }
}

// note: the command name still exists in Cypress 16 (but no longer works), so it needs to be overwritten
// @ts-ignore: 'exec' is no longer part of the Cypress command typings
Cypress.Commands.overwrite('exec', (_originalFn: unknown, command: string, options: Partial<ExecOptions> = {}) => {
  const { log = true, env = {}, failOnNonZeroExit = true, timeout = 60000 } = options;
  if (log) Cypress.log({ name: 'exec', message: command });
  return cy.task<ExecResult>('exec', { command, env, timeout }, { log: false, timeout: timeout + 1000 }).then(result => {
    if (failOnNonZeroExit && result.code !== 0) {
      throw new Error(`cy.exec('${command}') failed with exit code ${result.code}\nstdout: ${result.stdout}\nstderr: ${result.stderr}`);
    }
    return result;
  });
});
