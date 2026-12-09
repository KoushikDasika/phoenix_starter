if Code.ensure_loaded?(Igniter.Mix.Task) do
  defmodule Mix.Tasks.Starter.Ignite do
    @shortdoc "Apply the Phoenix starter baseline to this checkout"
    @moduledoc """
    Applies toolchain, secret-handling, command, and lint conventions.

    Run `mix starter.ignite` to review the proposed diff, or pass `--yes` to
    apply it without prompting. Existing unrelated settings are preserved.
    This patches an existing Phoenix project; it does not generate one.
    """
    use Igniter.Mix.Task

    @impl Igniter.Mix.Task
    def igniter(igniter), do: PhoenixStarter.Bootstrap.apply(igniter)
  end
end
