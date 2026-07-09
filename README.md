# E-Commerce Application - .NET Core API + Angular + JWT

This is a complete starter source code for an E-Commerce style application with:

- ASP.NET Core Web API backend
- Angular frontend
- SQL Server + Entity Framework Core
- User registration
- User login
- JWT authentication
- Protected users API
- Angular JWT interceptor
- Angular auth guard
- Users grid view

## Solution Structure

```text
ecommerce-dotnet-angular-jwt
├── backend
│   └── Ecommerce.Api
└── frontend
    └── ecommerce-angular
```

---

## Backend Setup

```bash
cd backend/Ecommerce.Api
dotnet restore
dotnet ef migrations add InitialCreate
dotnet ef database update
dotnet run
```

API Swagger URL:

```text
https://localhost:7001/swagger
```

If your API runs on a different port, update Angular environment file:

```text
frontend/ecommerce-angular/src/environments/environment.ts
```

---

## Frontend Setup

```bash
cd frontend/ecommerce-angular
npm install
ng serve
```

Angular URL:

```text
http://localhost:4200
```

---

## Test Flow

1. Open Angular app.
2. Register a user.
3. Login with the same user.
4. JWT token will be saved in localStorage.
5. Navigate to users grid.
6. Angular sends the JWT token in the Authorization header.
7. .NET Core validates the token and returns users.

---

## Important Notes

- JWT secret key is kept in appsettings.json for local development only.
- For production, store JWT secrets in Azure Key Vault or environment variables.
- Passwords are hashed using BCrypt.
- Users endpoint is protected using `[Authorize]`.
- EF Core uses `AsNoTracking()` for read performance.
