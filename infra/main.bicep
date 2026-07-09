@description('Azure region for all resources')
param location string = resourceGroup().location

@description('Short unique prefix. Use lowercase letters/numbers only, for example ecomjwtdev')
@minLength(5)
@maxLength(18)
param appPrefix string

@description('PostgreSQL administrator username')
param postgresAdminUser string = 'pgadminuser'

@secure()
@description('PostgreSQL administrator password. Pass from GitHub secret.')
param postgresAdminPassword string

@secure()
@description('JWT signing key. Pass from GitHub secret.')
param jwtKey string

@description('JWT issuer used by backend API')
param jwtIssuer string = 'EcommerceAPI'

@description('JWT audience used by Angular client')
param jwtAudience string = 'EcommerceAngularClient'

var appServicePlanName = '${appPrefix}-asp'
var apiAppName = '${appPrefix}-api'
var frontendAppName = '${appPrefix}-ui'
var postgresServerName = '${appPrefix}-pg'
var postgresDbName = 'ecommercedb'
var apiUrl = 'https://${apiAppName}.azurewebsites.net/api'

resource appPlan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: appServicePlanName
  location: location
  sku: {
    name: 'B1'
    tier: 'Basic'
    capacity: 1
  }
  kind: 'linux'
  properties: {
    reserved: true
  }
}

resource postgres 'Microsoft.DBforPostgreSQL/flexibleServers@2023-06-01-preview' = {
  name: postgresServerName
  location: location
  sku: {
    name: 'Standard_B1ms'
    tier: 'Burstable'
  }
  properties: {
    administratorLogin: postgresAdminUser
    administratorLoginPassword: postgresAdminPassword
    version: '16'
    storage: {
      storageSizeGB: 32
    }
    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    network: {
      publicNetworkAccess: 'Enabled'
    }
  }
}

resource postgresDb 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2023-06-01-preview' = {
  name: postgresDbName
  parent: postgres
  properties: {
    charset: 'UTF8'
    collation: 'en_US.utf8'
  }
}

// Allows Azure services such as App Service to connect to PostgreSQL.
resource allowAzureServices 'Microsoft.DBforPostgreSQL/flexibleServers/firewallRules@2023-06-01-preview' = {
  name: 'AllowAzureServices'
  parent: postgres
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

resource apiApp 'Microsoft.Web/sites@2023-12-01' = {
  name: apiAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: appPlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'DOTNETCORE|8.0'
      alwaysOn: true
      appSettings: [
        {
          name: 'ASPNETCORE_ENVIRONMENT'
          value: 'Production'
        }
        {
          name: 'ConnectionStrings__DefaultConnection'
          value: 'Host=${postgres.name}.postgres.database.azure.com;Port=5432;Database=${postgresDbName};Username=${postgresAdminUser};Password=${postgresAdminPassword};Ssl Mode=Require;Trust Server Certificate=true'
        }
        {
          name: 'Jwt__Key'
          value: jwtKey
        }
        {
          name: 'Jwt__Issuer'
          value: jwtIssuer
        }
        {
          name: 'Jwt__Audience'
          value: jwtAudience
        }
        {
          name: 'AllowedOrigins__0'
          value: 'https://${frontendAppName}.azurewebsites.net'
        }
      ]
      cors: {
        allowedOrigins: [
          'https://${frontendAppName}.azurewebsites.net'
        ]
        supportCredentials: false
      }
    }
  }
}

resource frontendApp 'Microsoft.Web/sites@2023-12-01' = {
  name: frontendAppName
  location: location
  kind: 'app,linux'
  properties: {
    serverFarmId: appPlan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'NODE|20-lts'
      appCommandLine: 'pm2 serve /home/site/wwwroot --no-daemon --spa'
      appSettings: [
        {
          name: 'WEBSITE_NODE_DEFAULT_VERSION'
          value: '~20'
        }
        {
          name: 'API_BASE_URL'
          value: apiUrl
        }
      ]
    }
  }
}

output apiAppName string = apiApp.name
output frontendAppName string = frontendApp.name
output apiUrl string = 'https://${apiApp.name}.azurewebsites.net'
output frontendUrl string = 'https://${frontendApp.name}.azurewebsites.net'
output postgresServer string = postgres.name
