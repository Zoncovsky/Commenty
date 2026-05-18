# Commenty

## After cloning the repository

1. Install dependencies:

   ```bash
   bundle install
   ```

2. Make sure PostgreSQL is running locally for the development environment.

3. Prepare the database:

   ```bash
   bin/setup --skip-server
   ```

   This command installs gem dependencies, runs `db:prepare`, and clears old logs and temp files.

## Running the server

Start the app in development mode:

```bash
bin/dev
```

`bin/dev` starts the Rails server and the Tailwind watcher. By default, the app is available at `http://localhost:3000`.

## Seeds

To load sample users:

```bash
bin/rails db:seed
```

This creates the following users:

- `lebron@example.com`
- `jordan@example.com`
- `kobe@example.com`

Password for all users: `password`

## Tests

Recommended command:

```bash
bin/test
```

`bin/test` runs `db:prepare` and starts a temporary local PostgreSQL instance for the test environment when a regular database server is not already running.

If PostgreSQL is already running locally, you can also use:

```bash
bundle exec rails test
```
