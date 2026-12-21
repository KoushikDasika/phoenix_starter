defmodule PhoenixStarter.OptionsTest do
  use ExUnit.Case, async: true

  alias PhoenixStarter.Options

  @schema [
    db_port: Options.db_port(),
    name: [type: :string, doc: "A name."],
    force: [type: :boolean, default: false, doc: "Overwrite files."]
  ]

  test "derives OptionParser switches from the schema" do
    assert Options.switches(@schema) == [db_port: :integer, name: :string, force: :boolean]
  end

  test "fills in defaults and ignores Igniter's own options" do
    valid = Options.validate!([yes: true, name: "x"], @schema)

    assert Enum.sort(valid) == [db_port: 5434, force: false, name: "x"]
  end

  test "names the flag when a value is invalid" do
    assert_raise Mix.Error, "Invalid --db-port: expected one of 1..65535, got: 0", fn ->
      Options.validate!([db_port: 0], @schema)
    end
  end

  test "documents options as flags, with their defaults" do
    docs = Options.docs(@schema)

    assert docs =~ "  * `--db-port` - Host port for the development database."
    assert docs =~ "Defaults to `5434`."
    assert docs =~ "  * `--name` - A name.\n"
    assert docs =~ "  * `--force` - Overwrite files. Defaults to `false`."
  end
end
