defmodule CosmicElixir.Curriculum.Levels.L001_Station do
  @behaviour CosmicElixir.Curriculum.Level

  def id, do: 1
  def title, do: "Station Blueprint"

  def briefing do
    """
    Engineer, the kernel identity has been completely wiped. We need to re-establish the primary station identity module immediately.

    Define the <code class="text-pink-400">Station</code> module and fix the <code class="text-blue-300">boot/1</code> function inside <strong>lib/station.ex</strong>.

    <div class="bg-black/50 border-l-2 border-cyan-500 p-6 my-4 text-sm md:text-base">
      <p>It must accept a name argument and return this exact string using Elixir interpolation:</p>
      <p class="text-green-400 mt-4 text-lg">"Station [name] is online."</p>
    </div>
    """
  end

  def initial_files do
    %{
      "lib/station.ex" => "defmodule Station do\n  def boot(name) do\n    # TODO\n  end\nend",
    }
  end

  def verify(_bindings) do
    try do
      # We dynamically test their compiled code!
      if apply(Station, :boot, ["Alpha"]) == "Station Alpha is online." do
        :ok
      else
        {:error, "Station.boot/1 did not return the exact expected string."}
      end
    rescue
      _ -> {:error, "Station.boot/1 is not defined or crashed during execution."}
    end
  end
end
