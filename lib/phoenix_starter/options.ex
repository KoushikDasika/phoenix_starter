defmodule PhoenixStarter.Options do
  @moduledoc """
  Command-line options for the generators, declared as NimbleOptions schemas.

  Igniter parses argv with `OptionParser`, using the switches that `switches/1`
  derives from a schema. `validate!/2` then fills in defaults and checks the
  values, and `docs/1` writes the "Options" section of the task's docs.
  """

  @port [
    type: {:in, 1..65_535},
    default: 5434,
    doc:
      "Host port for the development database. Give each app its own port if you run several at once."
  ]

  @doc "The `--db-port` option."
  @spec db_port() :: keyword()
  def db_port, do: @port

  @doc "`OptionParser` switches for the options in `schema`."
  @spec switches(keyword()) :: keyword(atom())
  def switches(schema) do
    for {name, spec} <- schema, do: {name, switch(spec[:type])}
  end

  defp switch(:boolean), do: :boolean
  defp switch(:string), do: :string
  defp switch(type) when type in [:integer, :pos_integer, :non_neg_integer], do: :integer
  defp switch({:in, %Range{}}), do: :integer

  @doc """
  Validates the options in `schema` and fills in their defaults.

  Igniter adds its own options, such as `--yes`, to `options`; those are ignored.
  Invalid values stop the task with an error that names the flag.
  """
  @spec validate!(keyword(), keyword()) :: keyword()
  def validate!(options, schema) do
    case NimbleOptions.validate(Keyword.take(options, Keyword.keys(schema)), schema) do
      {:ok, valid} -> valid
      {:error, error} -> Mix.raise("Invalid #{flag(error.key)}: #{error_detail(error)}")
    end
  end

  defp error_detail(%NimbleOptions.ValidationError{message: message}) do
    message |> String.split(": ", parts: 2) |> List.last()
  end

  @doc "Markdown that lists the options in `schema` as command-line flags."
  @spec docs(keyword()) :: String.t()
  def docs(schema) do
    Enum.map_join(schema, "\n", fn {name, spec} ->
      default = if Keyword.has_key?(spec, :default), do: " Defaults to `#{spec[:default]}`."
      "  * `#{flag(name)}` - #{spec[:doc]}#{default}"
    end)
  end

  defp flag(name), do: "--" <> String.replace(to_string(name), "_", "-")
end
