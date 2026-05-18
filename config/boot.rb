ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

if ENV["RAILS_ENV"] == "test" || ARGV.any? { |arg| arg == "test" || arg.start_with?("test:") }
  require_relative "../lib/commenty/test_postgresql"
  Commenty::TestPostgresql.boot!
end

require "bundler/setup" # Set up gems listed in the Gemfile.
require "bootsnap/setup" # Speed up boot time by caching expensive operations.
