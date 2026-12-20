defmodule PhoenixStarter.Files do
  @moduledoc """
  Copies template files into the target app.

  Templates are ordinary source files for an app called `sample_app`. Copying
  one swaps that name for the target app's, in both the path and the contents.
  """

  alias Igniter.Project.Application, as: App
  alias Igniter.Project.IgniterConfig
  alias Igniter.Project.Module, as: ProjectModule
  alias Rewrite.Source

  @doc """
  Copies every file under `priv/templates/<tree>`, skipping files that exist.

  ## Options

    * `:stock` - a map of template path to a string that only appears in the
      version `mix phx.new` wrote. Those files are replaced while they still
      contain it.
    * `:replace` - extra `{from, to}` pairs to apply to the contents.
  """
  def copy_tree(igniter, tree, opts \\ []) do
    stock = Keyword.get(opts, :stock, %{})
    replacements = names(igniter) ++ Keyword.get(opts, :replace, [])
    root = Application.app_dir(:phoenix_starter, Path.join("priv/templates", tree))

    root
    |> Path.join("**")
    |> Path.wildcard(match_dot: true)
    |> Enum.filter(&File.regular?/1)
    |> Enum.reduce(igniter, fn file, igniter ->
      template = Path.relative_to(file, root)
      target = substitute(template, replacements)
      contents = file |> File.read!() |> substitute(replacements)

      igniter = keep_in_place(igniter, target)

      if contains?(igniter, target, stock[template]) do
        overwrite(igniter, target, contents)
      else
        Igniter.create_new_file(igniter, target, contents, on_exists: :skip)
      end
    end)
  end

  @doc "Appends `text` to a file unless the file already contains `marker`."
  def append_missing(igniter, path, marker, text) do
    if contains?(igniter, path, marker), do: igniter, else: append(igniter, path, text)
  end

  @doc "Replaces `from` with `to` in an existing file. Does nothing if `from` is not there."
  def replace(igniter, path, from, to) do
    if contains?(igniter, path, from) do
      Igniter.update_file(igniter, path, fn source ->
        Source.update(source, :content, &String.replace(&1, from, to))
      end)
    else
      igniter
    end
  end

  @doc "Adds a commented group of rules to `.gitignore`, skipping rules already there."
  def ignore(igniter, comment, rules) do
    case rules -- (igniter |> read(".gitignore") |> String.split("\n")) do
      [] ->
        igniter

      missing ->
        append(igniter, ".gitignore", Enum.join(["# " <> comment | missing], "\n") <> "\n")
    end
  end

  @doc "Whether `path` exists in the app and contains `text`."
  def contains?(_igniter, _path, nil), do: false
  def contains?(igniter, path, text), do: igniter |> read(path) |> String.contains?(text)

  @doc "The target app's main module, web module and OTP app name."
  def app(igniter) do
    module = ProjectModule.module_name_prefix(igniter)
    %{name: App.app_name(igniter), module: module, web: Module.concat([inspect(module) <> "Web"])}
  end

  defp read(igniter, path) do
    if Igniter.exists?(igniter, path) do
      igniter
      |> Igniter.include_existing_file(path)
      |> Map.fetch!(:rewrite)
      |> Rewrite.source!(path)
      |> Source.get(:content)
    else
      ""
    end
  end

  defp append(igniter, path, text) do
    Igniter.create_or_update_file(igniter, path, text, fn source ->
      contents = source |> Source.get(:content) |> String.trim_trailing()
      Source.update(source, :content, contents <> "\n\n" <> text)
    end)
  end

  defp overwrite(igniter, path, contents) do
    Igniter.create_or_update_file(igniter, path, contents, &Source.update(&1, :content, contents))
  end

  # Igniter moves new modules to the folder it derives from their name, which
  # would take LiveViews out of live/. This applies to the current run only.
  defp keep_in_place(igniter, path) do
    pinned = [path | IgniterConfig.get(igniter, :dont_move_files)]
    config = Keyword.put(igniter.assigns[:igniter_exs] || [], :dont_move_files, pinned)
    Igniter.assign(igniter, :igniter_exs, config)
  end

  defp names(igniter) do
    %{name: name, module: module} = app(igniter)
    [{"SampleApp", inspect(module)}, {"sample_app", to_string(name)}]
  end

  defp substitute(text, replacements) do
    Enum.reduce(replacements, text, fn {from, to}, text -> String.replace(text, from, to) end)
  end
end
