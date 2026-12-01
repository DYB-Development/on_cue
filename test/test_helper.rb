# Configure Rails Environment
ENV["RAILS_ENV"] = "test"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [ File.expand_path("../test/dummy/db/migrate", __dir__) ]
ActiveRecord::Migrator.migrations_paths << File.expand_path("../db/migrate", __dir__)
require "rails/test_help"

ActiveRecord::Migration.verbose = false
ActiveRecord::Schema.define do
  create_table :accounts, force: true do |t|
    t.string :name
  end

  create_table :widgets, force: true do |t|
    t.string :name
  end
end

template = File.expand_path("../lib/generators/on_cue/install/templates/create_on_cue_items.rb.erb", __dir__)
ActiveRecord::Base.connection.drop_table(:on_cue_items, if_exists: true)
eval(ERB.new(File.read(template)).result) # rubocop:disable Security/Eval
CreateOnCueItems.migrate(:up)

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_paths=)
  ActiveSupport::TestCase.fixture_paths = [ File.expand_path("fixtures", __dir__) ]
  ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths
  ActiveSupport::TestCase.file_fixture_path = File.expand_path("fixtures", __dir__) + "/files"
  ActiveSupport::TestCase.fixtures :all
end
