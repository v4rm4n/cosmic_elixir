defmodule CosmicElixirWeb.Level01Component do
  use CosmicElixirWeb, :live_component

  def mount(socket) do
    default_code = """
    defmodule Station do
      def boot(name) do
        # TODO: Use string interpolation \#{name} to return:
        # "Station [name] is online."


      end
    end
    """

    {:ok,
     assign(socket,
       user_code: default_code,
       compiling?: false,
       syntax_on?: false,
       iex_logs: [
         %{type: :sys, text: "Interactive Elixir (IEx) - Terminal Ready"},
         %{type: :sys, text: "Awaiting module compilation..."}
       ]
     )}
  end

  def render(assigns) do
    ~H"""
    <div class="w-full max-w-7xl h-[90vh] flex flex-col border border-cyan-900/50 bg-[#050505] shadow-[0_0_50px_rgba(8,145,178,0.2)] font-mono text-sm pointer-events-auto">

      <!-- Import JetBrains Mono and Custom Compiling Animations -->
      <style>
        @import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:ital,wght@0,400;0,700;1,400&display=swap');
        .font-code { font-family: 'JetBrains Mono', monospace; }

        /* 3D Orbit Keyframes */
        @keyframes spin3D {
          from { transform: rotate3d(.5, .5, .5, 360deg); }
          to   { transform: rotate3d(0deg); }
        }

        /* Scaled down orbits for the button */
        .mini-orbit-container {
          position: relative; width: 24px; height: 24px;
          display: flex; justify-content: center; align-items: center;
        }
        .mini-leo { position: absolute; border-radius: 50%; display: flex; justify-content: center; align-items: center; }
        .mini-blue { width: 24px; height: 24px; border: 1px solid #91daffa5; animation: spin3D 3s linear .2s infinite; }
        .mini-green { width: 16px; height: 16px; border: 1px solid #91ffbfa5; animation: spin3D 2s linear 0s infinite; }
        .mini-red { width: 8px; height: 8px; border: 1px solid #ffca91a5; animation: spin3D 1s linear 0s infinite; }
      </style>

      <!-- TOP BAR: Station Log Audio Player -->
      <div phx-hook="StationLog" id="station-log-player" class="bg-cyan-950/40 border-b border-cyan-900/50 p-4 flex items-center justify-between text-xs font-space">
        <audio src="/audio/game/00_houston.mp3"></audio>

        <div class="flex items-center gap-4 w-1/2">
          <span class="text-cyan-500 font-bold uppercase tracking-widest flex-shrink-0">Log.01_Playback</span>
          <button id="log-play" class="hover:text-cyan-300 transition-colors tracking-widest w-12 text-2xl transform hover:scale-110 flex items-center justify-center">▶</button>

          <input type="range" id="log-seeker" value="0" max="100" class="flex-grow h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500" />
          <span id="log-time" class="text-gray-400 w-10 text-right">0:00</span>
        </div>

        <div class="flex items-center gap-6 text-gray-400">
          <div class="flex items-center gap-2">
            <span>VOL:</span>
            <input type="range" id="log-volume" min="0" max="1" step="0.1" value="0.8" class="w-16 h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500" />
          </div>
          <div class="flex items-center gap-2">
            <span>SPD:</span>
            <select id="log-speed" class="bg-transparent border-none outline-none text-cyan-500 cursor-pointer p-0 focus:ring-0">
              <option value="0.5">0.5x</option>
              <option value="1" selected>1.0x</option>
              <option value="1.5">1.5x</option>
              <option value="2">2.0x</option>
            </select>
          </div>
        </div>
      </div>

      <!-- SPLIT VIEW CONTAINER -->
      <div class="flex flex-grow overflow-hidden">

        <!-- LEFT SIDE: Editor -->
        <div class="w-1/2 flex flex-col border-r border-cyan-900/50 bg-[#0a0a0c]">
          <div class="p-5 bg-cyan-950/20 border-b border-cyan-900/50 flex justify-between items-start">
            <div>
              <h3 class="text-cyan-400 font-bold uppercase tracking-widest mb-3 font-space">Mission: Station Blueprint</h3>
              <p class="text-gray-400 text-xs leading-relaxed font-code">
                The kernel identity is wiped. Define the <code class="text-pink-400">Station</code> module.
              </p>
            </div>

            <!-- Syntax Toggle -->
            <button phx-click="toggle_syntax" phx-target={@myself} class={["text-[10px] uppercase tracking-widest border px-2 py-1 transition-colors", if(@syntax_on?, do: "border-cyan-500 text-cyan-400", else: "border-gray-700 text-gray-500")]}>
              <%= if @syntax_on?, do: "Syntax: ON", else: "Syntax: OFF" %>
            </button>
          </div>

          <form phx-submit="compile_code" phx-target={@myself} class="flex flex-col flex-grow relative overflow-hidden">
            <!-- Dynamic color based on syntax toggle -->
            <textarea
              name="code"
              phx-hook="CodeEditor"
              id="main-editor"
              spellcheck="false"
              class={["flex-grow w-full h-full bg-transparent p-6 font-code text-[15px] resize-none focus:outline-none focus:ring-0 border-none leading-loose selection:bg-cyan-900/50", if(@syntax_on?, do: "text-green-400", else: "text-gray-300")]}
            ><%= @user_code %></textarea>

            <button
              type="submit"
              disabled={@compiling?}
              class="w-full py-4 bg-cyan-950/50 hover:bg-cyan-900 text-cyan-400 hover:text-white transition-colors uppercase tracking-widest font-bold border-t border-cyan-900/50 shrink-0 flex items-center justify-center h-14"
            >
              <%= if @compiling? do %>
                <div class="flex items-center gap-4 text-cyan-300">
                  <!-- The Mini 3D Orbits -->
                  <div class="mini-orbit-container">
                    <div class="mini-blue mini-leo"></div>
                    <div class="mini-green mini-leo"></div>
                    <div class="mini-red mini-leo"></div>
                  </div>
                  <span class="animate-pulse">COMPILING_</span>
                </div>
              <% else %>
                [ Compile Module ]
              <% end %>
            </button>
          </form>
        </div>

        <!-- RIGHT SIDE: IEx -->
        <div class="w-1/2 flex flex-col bg-[#050505]">
          <div class="p-5 bg-gray-900/30 border-b border-gray-800 flex justify-between items-center">
            <h3 class="text-gray-500 uppercase tracking-widest font-space text-xs">IEx Console Session</h3>
            <button phx-click="abort" phx-target={@myself} class="text-red-900 hover:text-red-500 text-xs uppercase tracking-widest transition-colors">[ Abort ]</button>
          </div>

          <div id="iex-output" class="flex-grow p-5 overflow-y-auto space-y-1 font-code text-[14px]">
            <%= for log <- @iex_logs do %>
              <%= case log.type do %>
                <% :sys -> %> <p class="text-gray-600"><%= log.text %></p>
                <% :input -> %> <p class="text-cyan-500">iex> <span class="text-gray-300"><%= log.text %></span></p>
                <% :output -> %> <p class="text-green-400/90 whitespace-pre-wrap"><%= log.text %></p>
                <% :error -> %> <p class="text-red-500"><%= log.text %></p>
              <% end %>
            <% end %>
          </div>

          <form phx-submit="run_iex" phx-target={@myself} class="flex items-center p-4 border-t border-gray-800 bg-[#0a0a0c] shrink-0">
            <span class="text-cyan-600 mr-3 font-code font-bold">iex></span>
            <!-- SPELLCHECK FALSE ADDED HERE -->
            <input
              type="text"
              name="command"
              id="iex-input"
              phx-hook="IexTerminal"
              autocomplete="off"
              spellcheck="false"
              placeholder={"e.g. Station.boot(\"Alpha\")"}
              class="flex-grow bg-transparent text-gray-200 font-code outline-none border-none focus:ring-0 p-0 placeholder-gray-700"
            />
          </form>
        </div>

      </div>
    </div>
    """
  end

  # --- Component Events ---

  def handle_event("compile_code", %{"code" => code}, socket) do
    # Trigger the artificial 800ms delay by sending a message to this exact LiveView process
    Process.send_after(self(), {:execute_compile, code}, 800)

    {:noreply, assign(socket, compiling?: true, user_code: code)}
  end

  def handle_event("run_iex", %{"command" => cmd}, socket) do
    input_log = %{type: :input, text: cmd}
    {status, result} = safe_eval(cmd)

    output_log =
      case status do
        :ok -> %{type: :output, text: result}
        :error -> %{type: :error, text: result}
      end

    new_logs = socket.assigns.iex_logs ++ [input_log, output_log]
    socket = assign(socket, :iex_logs, new_logs)

    if status == :ok and is_binary(result) and Regex.match?(~r/^"Station .* is online\."$/, result) do
      send(self(), {:level_complete, 1})
      {:noreply, socket}
    else
      # Clear the input box manually via JS event
      {:noreply, push_event(socket, "clear_iex", %{})}
    end
  end

  def handle_event("abort", _, socket) do
    send(self(), :return_to_menu)
    {:noreply, socket}
  end

  def handle_event("toggle_syntax", _, socket) do
    {:noreply, assign(socket, :syntax_on?, !socket.assigns.syntax_on?)}
  end

  # 1. This catches the forwarded message from MenuLive
  def update(%{execute_compile: code}, socket) do
    logs = socket.assigns.iex_logs ++ [%{type: :sys, text: "Compiling..."}]

    {status, result} = safe_eval(code)

    new_log =
      case status do
        :ok -> %{type: :output, text: result}
        :error -> %{type: :error, text: result}
      end

    # Turn off compiling state, append logs
    {:ok, assign(socket, compiling?: false, iex_logs: logs ++ [new_log])}
  end

  # 2. This is the default update function Phoenix needs to mount the component initially
  def update(assigns, socket) do
    {:ok, assign(socket, assigns)}
  end

  # --- Code Evaluation Engine ---

  defp safe_eval(code) do
    try do
      {result, _bindings} = Code.eval_string(code)

      clean_result =
        case result do
          {:module, mod, _bytecode, _exports} -> "{:module, #{inspect(mod)}}"
          _ -> inspect(result)
        end

      {:ok, clean_result}
    rescue
      e in CompileError -> {:error, "CompileError: #{e.description}"}
      e in SyntaxError -> {:error, "SyntaxError: #{e.description}"}
      _e in UndefinedFunctionError -> {:error, "Error: Function or Module not found."}
      e -> {:error, Exception.message(e)}
    end
  end
end
