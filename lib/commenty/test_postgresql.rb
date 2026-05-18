require "fileutils"

module Commenty
  module TestPostgresql
    extend self

    APP_ROOT = File.expand_path("../..", __dir__)
    DATA_DIR = File.join(APP_ROOT, "tmp", "postgresql-test")
    SOCKET_DIR = File.join(APP_ROOT, "tmp", "postgresql-test-socket")
    LOG_FILE = File.join(APP_ROOT, "log", "test-postgresql.log")
    PORT = ENV.fetch("COMMENTY_TEST_PGPORT", "55432")
    USER = ENV.fetch("COMMENTY_TEST_PGUSER", "postgres")
    DATABASE = ENV.fetch("COMMENTY_TEST_DB", "commenty_test")

    def boot!
      return if postgres_ready?

      ensure_binary!("initdb")
      ensure_binary!("pg_ctl")
      ensure_binary!("pg_isready")
      ensure_binary!("psql")
      ensure_binary!("createdb")

      FileUtils.mkdir_p(DATA_DIR)
      FileUtils.mkdir_p(SOCKET_DIR)
      FileUtils.mkdir_p(File.dirname(LOG_FILE))

      init_cluster! unless File.exist?(File.join(DATA_DIR, "PG_VERSION"))
      start_server!
      configure_environment!
      create_database!
      at_exit { stop_server! }
    end

    private

    def postgres_ready?
      system("pg_isready", out: File::NULL, err: File::NULL)
    end

    def configure_environment!
      ENV["PGHOST"] = SOCKET_DIR
      ENV["PGPORT"] = PORT
      ENV["PGUSER"] = USER
      ENV["COMMENTY_TEST_DB"] = DATABASE
    end

    def init_cluster!
      system!("initdb", "-D", DATA_DIR, "--username=#{USER}", "--auth=trust")
    end

    def start_server!
      configure_environment!
      return if managed_server_ready?

      system!(
        "pg_ctl",
        "-D",
        DATA_DIR,
        "-l",
        LOG_FILE,
        "-o",
        "-c listen_addresses='' -k #{SOCKET_DIR} -p #{PORT}",
        "start"
      )

      30.times do
        return if managed_server_ready?

        sleep 0.5
      end

      abort "Temporary PostgreSQL did not become ready. See #{LOG_FILE}."
    end

    def managed_server_ready?
      system("pg_isready", "-h", SOCKET_DIR, "-p", PORT, "-U", USER, out: File::NULL, err: File::NULL)
    end

    def create_database!
      output = capture(
        "psql",
        "-h",
        SOCKET_DIR,
        "-p",
        PORT,
        "-U",
        USER,
        "-d",
        "postgres",
        "-tAc",
        "SELECT 1 FROM pg_database WHERE datname = '#{DATABASE}'"
      )

      return if output.strip == "1"

      system!("createdb", "-h", SOCKET_DIR, "-p", PORT, "-U", USER, DATABASE)
    end

    def stop_server!
      return unless File.exist?(File.join(DATA_DIR, "postmaster.pid"))

      system("pg_ctl", "-D", DATA_DIR, "stop", "-m", "fast", out: File::NULL, err: File::NULL)
    end

    def capture(*command)
      IO.popen(command, err: [ :child, :out ], &:read)
    end

    def ensure_binary!(name)
      return if ENV["PATH"].to_s.split(File::PATH_SEPARATOR).any? { |path| File.executable?(File.join(path, name)) }

      abort "#{name} is required to run tests with PostgreSQL."
    end

    def system!(*command)
      return if system(*command)

      abort "Command failed: #{command.join(' ')}"
    end
  end
end
