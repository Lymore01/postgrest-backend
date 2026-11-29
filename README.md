# PostgREST Learning Backend

A small PostgreSQL and PostgREST API built for learning REST endpoints, database roles, JWT authentication, and row-level security.

## Stack

- PostgreSQL
- PostgREST
- Docker

The `api` PostgreSQL schema is exposed as the REST API. It includes a `students` table, role-based access, row-level security policies, and an RPC function.

## Prerequisites

- Docker Desktop
- Git Bash or a terminal that supports Docker Compose

PostgreSQL is not required on your machine. Docker Compose runs PostgreSQL and PostgREST in containers.

## Setup

Start the complete project from the repository directory:

```bash
docker compose up -d
```

Docker Compose:

- Creates a PostgreSQL database named `minis`
- Applies `migration.sql` automatically on first startup
- Starts PostgREST at `http://localhost:3000`

Stop the containers:

```bash
docker compose down
```

To remove the database and start with a fresh migration:

```bash
docker compose down -v
docker compose up -d
```

### Optional local PostgreSQL setup

If you already run PostgreSQL locally instead of using Docker for the database:

1. Create a database named `minis`.
2. Apply the migration:

   ```bash
   psql -d minis -f migration.sql
   ```

3. Start PostgREST on Windows:

   ```bat
   run.bat
   ```

## Example Requests

The [`client.rest`](client.rest) file contains ready-to-use requests for VS Code REST Client. Examples include:

- `GET /students`
- `GET /students?id=eq.2`
- `GET /students?select=first_name,last_name`
- `POST /students`
- `PATCH /students?id=eq.1`
- `DELETE /students?id=eq.1`
- `GET /rpc/get_student_by_id?student_id=2`

Example:

```bash
curl http://localhost:3000/students
```

Filtered and paginated requests use PostgREST query syntax:

```bash
curl "http://localhost:3000/students?last_name=eq.lovelace"
curl "http://localhost:3000/students?limit=2&offset=0"
```

## Authentication and Authorization

The SQL setup creates:

- `web_anon` for anonymous access
- `authenticated_user` for JWT-authenticated access
- `super_admin` for testing elevated access
- `authenticator` for PostgREST database connections

Protected requests send a JWT bearer token:

```http
Authorization: Bearer <token>
```

The `authenticated_user` row-level security policy limits a user to the row whose ID matches the JWT `sub` claim. `super_admin` is allowed to access all records.

> This project uses example credentials and static development tokens. It is for learning only and should not be used in production.
