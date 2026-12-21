// For more information about this file see https://feathersjs.com
import fs from 'fs' // ADDED: Required to read secured/index.html from disk
import path from 'path' // ADDED: Required to build the file path safely
import { feathers } from '@feathersjs/feathers'
import configuration from '@feathersjs/configuration'
import { koa, rest, bodyParser, errorHandler, parseAuthentication, cors, serveStatic } from '@feathersjs/koa'
import socketio from '@feathersjs/socketio'

import { configurationValidator } from './configuration.js'
import { logError } from './hooks/log-error.js'
import { mysql } from './mysql.js'
import { authentication } from './authentication.js'
import { services } from './services/index.js'
import { channels } from './channels.js'

const app = koa(feathers())

// Load our app configuration (see config/ folder)
app.configure(configuration(configurationValidator))

// Set up Koa middleware
app.use(cors())
app.use(serveStatic(app.get('public')))
app.use(errorHandler())
app.use(parseAuthentication())
app.use(bodyParser())

// Configure services and transports
app.configure(rest())
app.configure(
  socketio({
    cors: {
      origin: app.get('origins')
    }
  })
)
app.configure(mysql)

app.configure(authentication)

app.configure(services)
app.configure(channels)

// ADDED: Custom Koa middleware to protect and serve secured/index.html
app.use(async (ctx, next) => { // ADDED
  if (ctx.path === '/secured') { // ADDED: Intercept requests to /secured
    const token = ctx.cookies.get('feathers-jwt') // ADDED: Read JWT from browser cookie

    if (!token) { // ADDED: If no cookie is present, send user back to login page
      ctx.redirect('/') // ADDED
      return // ADDED
    } // ADDED

    try { // ADDED
      await app.service('authentication').verifyAccessToken(token) // ADDED: Verify JWT is valid and not expired
      ctx.type = 'html' // ADDED: Set response content-type to HTML
      ctx.body = fs.createReadStream(path.join(process.cwd(), 'secured/index.html')) // ADDED: Stream the protected HTML file
      return // ADDED
    } catch (error) { // ADDED: If token verification fails, redirect to login page
      ctx.redirect('/') // ADDED
      return // ADDED
    } // ADDED
  } // ADDED
  await next() // ADDED: Pass all other requests down the middleware chain
}) // ADDED

// Register hooks that run on all service methods
app.hooks({
  around: {
    all: [logError]
  },
  before: {},
  after: {},
  error: {}
})
// Register application setup and teardown hooks here
app.hooks({
  setup: [],
  teardown: []
})

export { app }
