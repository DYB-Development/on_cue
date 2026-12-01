require "test_helper"
require "rails/generators"
require "generators/on_cue/install/install_generator"

class OnCue::Generators::InstallGeneratorTest < ActiveSupport::TestCase
  def destination
    @destination ||= File.expand_path("../../tmp/install_generator_test", __dir__)
  end

  def setup
    FileUtils.mkdir_p(destination)
    Rails::Generators.invoke("on_cue:install", [], destination_root: destination, quiet: true)
  end

  def teardown
    FileUtils.rm_rf(destination)
  end

  test "copies a migration that creates the items table" do
    assert_includes migration, "create_table :on_cue_items"
  end

  private

  def migration
    File.read(Dir.glob("#{destination}/db/migrate/*_create_on_cue_items.rb").first.to_s)
  end
end
