defmodule CosmicElixir.Curriculum.Levels.L001_Station do
  @behaviour CosmicElixir.Curriculum.Level

  def id, do: 1
  def title, do: "Genesis"

  def briefing do
    ~S"""
    <div class="text-xs text-gray-500 mb-2 uppercase tracking-widest border-b border-gray-800 pb-2">
      Log 001 // Initialization
    </div>

    <h2 class="text-3xl font-bold text-white mb-4">
      Hello?
    </h2>
    <p class="mb-4 text-gray-300">
      Welcome to the cosmos. Your consciousness has been successfully digitized and uploaded to a <a href="https://en.wikipedia.org/wiki/Self-replicating_spacecraft" class="text-cyan-400 underline hover:text-cyan-300">Von Neumann class stellar probe</a>.<br><br>You are no longer meat and bone. All systems run on the <code class="text-pink-400 font-bold">BEAM</code> and you build all logic in <code class="text-pink-400 font-bold">Elixir</code>.
    </p>

    <h2 class="text-3xl font-bold text-white mb-4">
      Whats my purpose?
    </h2>
    <p class="mb-4 text-grey-300">
      This terminal is a systematic, ground-up <code class="text-pink-400 font-bold">guided challenge platform</code> for your new reality. We will not be building websites. We are focusing entirely on advanced backend architecture, massive concurrency, and fault-tolerant systems. Eventually, you will manage millions of isolated processes across your domain.
    </p>

    <h2 class="text-3xl font-bold text-white mb-4">
      Baby steps:
    </h2>
    <p class="mb-4 text-grey-300">
      Lets see if your memories are intact by verifying speech cohesiveness paired with your name:
    </p>
    <div class="bg-cyan-950/30 border-l-2 border-cyan-500 p-4 my-4 text-sm font-mono shadow-[0_0_15px_rgba(34,211,238,0.1)]">
    <br>
      <p class="text-gray-400 mb-2">TASK: Define the <code class="text-pink-400 font-bold">Me</code> module and complete the <code class="text-blue-300 font-bold">say/0</code> function.</p>
      <p class="text-gray-400 mb-2">It must return a string in this format. `#{name}` will be where you will enter your name:</p>
      <p class="text-green-400 text-base">"My name is #{name}."</p>
    </div>
    """
  end

  def objectives do
    [
      "Define a module named `Me`.",
      "Define a function `say/0` inside the `Me` module.",
      "Return a string strictly matching: \"My name is [Name].\"",
      "[Name] must contain only English alphabets (no numbers or special characters)."
    ]
  end

  def initial_files do
    %{
      "lib/me.ex" => "defmodule Me do\n  def say do\n    # TODO: Return the string with your name.\n  end\nend"
    }
  end

  def verify(_bindings) do
    res = apply(Me, :say, [])

    part = case res do
      <<"My name is ", part::binary>>  -> String.replace(part, ".", "")
      _ -> :error
    end

    try do
      cond do
        (part != :error) and Regex.match?(~r/^[A-Za-z]+$/, part) -> :ok
        true ->
          {:error, "Expected \"My name is <name with only english alphabets!>.\"}"}
      end
    rescue
      UndefinedFunctionError ->
        {:error, "CRITICAL FAULT: The Me module or say/1 function is missing."}
      e ->
        {:error, "EXECUTION CRASH: #{Exception.message(e)}"}
    end
  end
end
