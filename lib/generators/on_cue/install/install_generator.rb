require "rails/generators"
require "rails/generators/active_record"

module OnCue
  module Generators
    class InstallGenerator < Rails::Generators::Base
      include ActiveRecord::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      desc "Installs OnCue: copies the migration that creates its items table."

      def copy_migration
        migration_template "create_on_cue_items.rb.erb", "db/migrate/create_on_cue_items.rb"
      end
    end
  end
end
