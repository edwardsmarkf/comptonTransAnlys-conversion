// For more information about this file see https://feathersjs.com
import { AuthenticationService, JWTStrategy } from '@feathersjs/authentication'
import { oauth, OAuthStrategy } from '@feathersjs/authentication-oauth'

class Auth0Strategy extends OAuthStrategy {
  async getEntityData(profile, existing, params) {
    const id = profile.id || profile.sub
    const baseData = await super.getEntityData({ ...profile, id }, existing, params)

    return {
      ...baseData,
      email: profile.email
    }
  }
}

export const authentication = app => {
  const authentication = new AuthenticationService(app)

  authentication.register('jwt', new JWTStrategy())
  authentication.register('auth0', new Auth0Strategy())

  app.use('authentication', authentication)
  app.configure(oauth())
}
