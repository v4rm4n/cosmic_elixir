defmodule CosmicElixirWeb.Level001Component do
  use CosmicElixirWeb, :live_component

  def mount(socket) do
    default_code = """
    defmodule Station do
      def boot(name) do
        # "Station [name] is online."


      end
    end
    """

    {:ok,
     assign(socket,
       user_code: default_code,
       compiling?: false,
       show_briefing?: true,
       iex_logs: [
         %{type: :sys, text: "Interactive Elixir (IEx) - Terminal Ready"},
         %{type: :sys, text: "Awaiting module compilation..."}
       ]
     )}
  end

  def render(assigns) do
    ~H"""
    <div class="w-full max-w-7xl h-[90vh] flex flex-col border border-cyan-900/50 bg-[#050505] shadow-[0_0_50px_rgba(8,145,178,0.2)] font-mono text-sm pointer-events-auto relative">

      <style>
        @import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:ital,wght@0,400;0,700;1,400&display=swap');
        .font-code { font-family: 'JetBrains Mono', monospace; }
        @keyframes spin3D { from { transform: rotate3d(.5, .5, .5, 360deg); } to { transform: rotate3d(0deg); } }
        .monaco-editor, .monaco-editor-background, .monaco-editor .margin { background-color: transparent !important; }
        .mini-orbit-container { position: relative; width: 24px; height: 24px; display: flex; justify-content: center; align-items: center; }
        .mini-leo { position: absolute; border-radius: 50%; display: flex; justify-content: center; align-items: center; }
        .mini-blue { width: 24px; height: 24px; border: 1px solid #91daffa5; animation: spin3D 3s linear .2s infinite; }
        .mini-green { width: 16px; height: 16px; border: 1px solid #91ffbfa5; animation: spin3D 2s linear 0s infinite; }
        .mini-red { width: 8px; height: 8px; border: 1px solid #ffca91a5; animation: spin3D 1s linear 0s infinite; }

        .cyber-scroll::-webkit-scrollbar { width: 8px; }
        .cyber-scroll::-webkit-scrollbar-track { background: rgba(0, 0, 0, 0.5); }
        .cyber-scroll::-webkit-scrollbar-thumb { background: rgba(8, 145, 178, 0.5); border-radius: 4px; }
        .cyber-scroll::-webkit-scrollbar-thumb:hover { background: rgba(34, 211, 238, 0.8); }
      </style>

      <!-- MISSION BRIEFING MODAL OVERLAY -->
      <div :if={@show_briefing?} class="absolute inset-0 z-50 bg-black/80 backdrop-blur-sm flex items-center justify-center p-4 md:p-8 pointer-events-auto">
        <div class="bg-[#0a0a0c] border-2 border-cyan-500 max-w-4xl w-full max-h-[85vh] flex flex-col p-6 md:p-10 shadow-[0_0_40px_rgba(34,211,238,0.3)] relative">

          <h2 class="text-2xl md:text-3xl text-cyan-400 font-space font-bold uppercase tracking-widest mb-6 border-b border-cyan-900/50 pb-4 shrink-0">
            Level 001: Station Blueprint
          </h2>

          <div class="text-gray-300 font-code text-[15px] md:text-base leading-relaxed space-y-6 overflow-y-auto pr-4 cyber-scroll flex-grow break-words">
            <p>Engineer, the kernel identity has been completely wiped. We need to re-establish the primary station identity module immediately.</p>
            <p>Define the <code class="text-pink-400">Station</code> module and fix the <code class="text-blue-300">boot/1</code> function.</p>

            <div class="bg-black/50 border-l-2 border-cyan-500 p-6 my-4 text-sm md:text-base">
              <p>It must accept a name argument and return this exact string using Elixir interpolation:</p>
              <p class="text-green-400 mt-4 text-lg">"Station [name] is online."</p>
            </div>

            <p class="text-sm text-gray-500">Listen to the audio log for further context, then close this panel to access the Monaco Editor and IEx Terminal.</p>
          </div>

          <button phx-click="toggle_briefing" phx-target={@myself} class="mt-8 w-full py-4 bg-cyan-950/50 hover:bg-cyan-900 text-cyan-400 hover:text-white transition-colors uppercase tracking-widest font-bold border border-cyan-900/50 shrink-0 text-lg shadow-[0_0_15px_rgba(8,145,178,0.2)]">
            [ CLOSE ]
          </button>
        </div>
      </div>

      <!-- RESPONSIVE TOP BAR -->
      <div phx-hook="StationLog" id="station-log-player" class="bg-cyan-950/40 border-b border-cyan-900/50 p-4 flex flex-wrap items-center justify-between gap-4 text-xs font-space">
        <audio src="/audio/game/00_houston.mp3"></audio>

        <div class="flex items-center gap-4 w-full md:w-auto flex-grow">
          <span class="text-cyan-500 font-bold uppercase tracking-widest whitespace-nowrap">Log.01_Playback</span>
          <button id="log-play" class="hover:text-cyan-300 transition-colors tracking-widest w-12 text-2xl transform hover:scale-110 flex justify-center">▶</button>
          <input type="range" id="log-seeker" value="0" max="100" class="flex-grow h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500 min-w-[100px]" />
          <span id="log-time" class="text-gray-400 w-10 text-right">0:00</span>
        </div>

        <div class="flex items-center gap-4 text-gray-400 w-full md:w-auto justify-between">
          <div class="flex items-center gap-2">
            <span>VOL:</span>
            <input type="range" id="log-volume" min="0" max="1" step="0.1" value="0.8" class="w-16 h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500" />
          </div>
          <div class="flex items-center gap-2">
            <span>SPD:</span>
            <select id="log-speed" class="bg-transparent border-none outline-none text-cyan-500 cursor-pointer p-0 focus:ring-0">
              <option value="0.5">0.5x</option><option value="1" selected>1.0x</option>
              <option value="1.5">1.5x</option><option value="2">2.0x</option>
            </select>
          </div>
        </div>
      </div>

      <!-- RESPONSIVE SPLIT VIEW -->
      <div class="flex flex-col lg:flex-row flex-grow overflow-hidden">

        <!-- LEFT SIDE: Editor -->
        <div class="w-full lg:w-1/2 flex flex-col border-b lg:border-b-0 lg:border-r border-cyan-900/50 bg-[#0a0a0c] min-h-[40vh]">

          <div class="p-4 lg:p-5 bg-cyan-950/20 border-b border-cyan-900/50 flex justify-between items-center shrink-0">
            <h3 class="text-cyan-400 font-bold uppercase tracking-widest font-space">Mainframe Editor</h3>
            <button phx-click="toggle_briefing" phx-target={@myself} class="text-[10px] md:text-xs text-cyan-300 border border-cyan-700 bg-cyan-950/50 px-3 py-1 hover:bg-cyan-900 transition-colors uppercase tracking-widest">
              [ Level Briefing ]
            </button>
          </div>

          <div class="flex flex-col flex-grow relative overflow-hidden">
            <div id="monaco-wrapper" phx-update="ignore" class="flex-grow w-full relative">
              <div id="monaco-container" phx-hook="MonacoEditor" data-input-id="hidden-code" class="absolute inset-0 bg-transparent"></div>
            </div>

            <form id="level-001-editor-form" phx-submit="compile_code" phx-target={@myself} class="shrink-0 flex flex-col border-t border-cyan-900/50">
              <input type="hidden" name="code" id="hidden-code" value={@user_code} />

              <button type="submit" disabled={@compiling?} class="w-full py-4 bg-cyan-950/50 hover:bg-cyan-900 text-cyan-400 hover:text-white transition-colors uppercase tracking-widest font-bold shrink-0 flex items-center justify-center h-14">
                <%= if @compiling? do %>
                  <div class="flex items-center gap-4 text-cyan-300">
                    <div class="mini-orbit-container"><div class="mini-blue mini-leo"></div><div class="mini-green mini-leo"></div><div class="mini-red mini-leo"></div></div>
                    <span class="animate-pulse">COMPILING_</span>
                  </div>
                <% else %>
                  [ Compile Module ]
                <% end %>
              </button>
            </form>
          </div>
        </div>

        <!-- RIGHT SIDE: IEx -->
        <div class="w-full lg:w-1/2 flex flex-col bg-[#050505] min-h-[40vh]">
          <div class="p-4 lg:p-5 bg-gray-900/30 border-b border-gray-800 flex justify-between items-center">
            <h3 class="text-gray-500 uppercase tracking-widest font-space text-xs truncate">IEx Console Session</h3>

            <!-- ADDED CLEAR BUTTON -->
            <div class="flex items-center gap-4">
              <button phx-click="clear_logs" phx-target={@myself} class="text-gray-500 hover:text-cyan-400 text-xs uppercase tracking-widest transition-colors flex-shrink-0">[ Clear ]</button>
              <button phx-click="abort" phx-target={@myself} class="text-red-900 hover:text-red-500 text-xs uppercase tracking-widest transition-colors flex-shrink-0">[ Abort ]</button>
            </div>
          </div>

          <div id="iex-output" class="flex-grow p-4 lg:p-5 overflow-y-auto space-y-1 font-code text-[14px]">
            <%= for log <- @iex_logs do %>
              <%= case log.type do %>
                <% :sys -> %> <p class="text-gray-600"><%= log.text %></p>
                <% :input -> %> <p class="text-cyan-500">iex> <span class="text-gray-300"><%= log.text %></span></p>

                <!-- NEW: STDOUT Rendering (Standard Terminal White/Gray) -->
                <% :stdout -> %> <p class="text-gray-300 whitespace-pre-wrap"><%= log.text %></p>

                <!-- Return values are still green -->
                <% :output -> %> <p class="text-green-400/90 whitespace-pre-wrap"><%= log.text %></p>
                <% :error -> %> <p class="text-red-500"><%= log.text %></p>
              <% end %>
            <% end %>
          </div>

          <form phx-submit="run_iex" phx-target={@myself} class="flex items-center p-4 border-t border-gray-800 bg-[#0a0a0c] shrink-0 overflow-hidden">
            <span class="text-cyan-600 mr-3 font-code font-bold flex-shrink-0">iex></span>
            <input type="text" name="command" id="iex-input" phx-hook="IexTerminal" autocomplete="off" spellcheck="false" placeholder={"e.g. Station.boot(\"Alpha\")"} class="flex-grow bg-transparent text-gray-200 font-code outline-none border-none focus:ring-0 p-0 placeholder-gray-700 min-w-[200px]" />
          </form>
        </div>

      </div>
    </div>
    """
  end

  # --- Component Events ---

  def handle_event("toggle_briefing", _, socket) do
    {:noreply, assign(socket, show_briefing?: !socket.assigns.show_briefing?)}
  end

  # Clears the IEx history via the UI button
  def handle_event("clear_logs", _, socket) do
    {:noreply, assign(socket, iex_logs: [%{type: :sys, text: "Terminal cleared."}])}
  end

  def handle_event("compile_code", %{"code" => code}, socket) do
    Process.send_after(self(), {:execute_compile, code}, 800)
    {:noreply, assign(socket, compiling?: true, user_code: code)}
  end

  def handle_event("run_iex", %{"command" => cmd}, socket) do
    # If they typed `clear` directly into the input, let's treat it as a command!
    if String.trim(cmd) == "clear" do
      socket = assign(socket, iex_logs: [%{type: :sys, text: "Terminal cleared."}])
      {:noreply, push_event(socket, "clear_iex", %{})}
    else
      input_log = %{type: :input, text: cmd}
      {status, eval_data} = safe_eval(cmd)

      new_entries =
        case status do
          :ok ->
            stdout_log = if eval_data.stdout != "", do: [%{type: :stdout, text: String.trim(eval_data.stdout)}], else: []
            result_log = [%{type: :output, text: eval_data.result}]
            stdout_log ++ result_log
          :error ->
            [%{type: :error, text: eval_data}]
        end

      new_logs = socket.assigns.iex_logs ++ [input_log] ++ new_entries
      socket = assign(socket, :iex_logs, new_logs)

      if status == :ok and is_binary(eval_data.result) and Regex.match?(~r/^"Station .* is online\."$/, eval_data.result) do
        send(self(), {:level_complete, 1})
        {:noreply, socket}
      else
        {:noreply, push_event(socket, "clear_iex", %{})}
      end
    end
  end

  def handle_event("abort", _, socket) do
    send(self(), :return_to_menu)
    {:noreply, socket}
  end

  def update(%{execute_compile: code}, socket) do
    logs = socket.assigns.iex_logs ++ [%{type: :sys, text: "Compiling..."}]
    {status, eval_data} = safe_eval(code)

    new_entries =
      case status do
        :ok ->
          stdout_log = if eval_data.stdout != "", do: [%{type: :stdout, text: String.trim(eval_data.stdout)}], else: []
          result_log = [%{type: :output, text: eval_data.result}]
          stdout_log ++ result_log
        :error ->
          [%{type: :error, text: eval_data}]
      end

    {:ok, assign(socket, compiling?: false, iex_logs: logs ++ new_entries)}
  end

  def update(assigns, socket) do
    {:ok, assign(socket, assigns)}
  end

  # --- Code Evaluation Engine ---

  defp safe_eval(code) do
    try do
      # 1. Create a dummy IO process
      {:ok, pid} = StringIO.open("")

      # 2. Steal the BEAM's group leader so prints route to our process
      original_gl = Process.group_leader()
      Process.group_leader(self(), pid)

      {result, _bindings} =
        try do
          Code.eval_string(code)
        after
          # Always safely return the group leader so the server doesn't break
          Process.group_leader(self(), original_gl)
        end

      # 3. Read everything that was printed!
      {:ok, {stdout, _}} = StringIO.close(pid)

      clean_result =
        case result do
          {:module, mod, _bytecode, _exports} -> "{:module, #{inspect(mod)}}"
          _ -> inspect(result)
        end

      # Return BOTH the result and the printed text
      {:ok, %{result: clean_result, stdout: stdout}}
    rescue
      e in CompileError -> {:error, "CompileError: #{e.description}"}
      e in SyntaxError -> {:error, "SyntaxError: #{e.description}"}
      _e in UndefinedFunctionError -> {:error, "Error: Function or Module not found."}
      e -> {:error, Exception.message(e)}
    end
  end
end
