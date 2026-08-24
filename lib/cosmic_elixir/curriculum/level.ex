defmodule CosmicElixir.Curriculum.Level do
  @callback id() :: integer()
  @callback title() :: String.t()
  @callback briefing() :: String.t()

  # Returns the initial Virtual File System
  @callback initial_files() :: %{String.t() => String.t()}

  # A custom test runner for this specific level
  @callback verify(bindings :: list()) :: :ok | {:error, String.t()}
end
