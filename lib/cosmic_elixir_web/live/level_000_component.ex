defmodule CosmicElixirWeb.Level000Component do
  use CosmicElixirWeb, :live_component

  def mount(socket) do
    {:ok,
     assign(socket,
       step: 1,
       user_code: "# System requires testing...\n# Type anything here.\n",
       compiling?: false,
       iex_logs: [
         %{type: :sys, text: "Interactive Elixir (IEx) - Terminal Ready"}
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
      </style>

      <!-- ================= STEP 1: AUDIO PLAYER ================= -->
      <div class={["transition-all duration-500", if(@step != 1, do: "opacity-30 grayscale pointer-events-none", else: "ring-2 ring-cyan-400 bg-cyan-900/20 z-10 relative")]}>

        <div phx-hook="StationLog" id="station-log-player" class="border-b border-cyan-900/50 p-4 flex flex-wrap items-center justify-between gap-4 text-xs font-space">
          <audio src="/audio/game/00_houston.mp3"></audio>

          <div class="flex items-center gap-4 w-full md:w-auto flex-grow">
            <span class="text-cyan-500 font-bold uppercase tracking-widest whitespace-nowrap">Log.000_Playback</span>

            <!-- Added phx-click to automatically advance the step when played! -->
            <button id="log-play" phx-click="advance_step_1" phx-target={@myself} class="hover:text-cyan-300 transition-colors tracking-widest w-12 text-2xl transform hover:scale-110 flex justify-center">▶</button>

            <input type="range" id="log-seeker" value="0" max="100" class="flex-grow h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500 min-w-[100px]" />
            <span id="log-time" class="text-gray-400 w-10 text-right">0:00</span>
          </div>

          <div class="flex items-center gap-4 text-gray-400 w-full md:w-auto justify-between">
            <div class="flex items-center gap-2">
              <span>VOL:</span>
              <input type="range" id="log-volume" min="0" max="1" step="0.1" value="0.8" class="w-16 h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500" />
            </div>
          </div>
        </div>

        <!-- Step 1 Tooltip -->
        <div :if={@step == 1} class="absolute top-16 left-4 bg-black border border-cyan-500 p-4 shadow-[0_0_20px_rgba(34,211,238,0.4)] z-50 animate-pulse pointer-events-none">
          <p class="text-cyan-300 mb-2 uppercase tracking-widest">>> Task: Audio Calibration</p>
          <p class="text-gray-400 text-xs">Click the PLAY [ ▶ ] button to test the comms link.</p>
        </div>
      </div>

      <div class="flex flex-col lg:flex-row flex-grow overflow-hidden relative">

        <!-- ================= STEP 2: CODE EDITOR ================= -->
        <div class={["w-full lg:w-1/2 flex flex-col border-b lg:border-b-0 lg:border-r border-cyan-900/50 bg-[#0a0a0c] transition-all duration-500 min-h-[40vh]", if(@step != 2, do: "opacity-30 grayscale pointer-events-none", else: "ring-2 ring-cyan-400 bg-cyan-900/10 z-10 relative")]}>
          <div class="p-4 lg:p-5 bg-cyan-950/20 border-b border-cyan-900/50 flex justify-between items-start">
            <h3 class="text-cyan-400 font-bold uppercase tracking-widest font-space">Mainframe Editor</h3>
          </div>

          <form phx-submit="compile_code" phx-target={@myself} class="flex flex-col flex-grow relative overflow-hidden">
            <input type="hidden" name="code" id="hidden-code" value={@user_code} />
            <div id="monaco-container" phx-hook="MonacoEditor" data-input-id="hidden-code" phx-update="ignore" class="flex-grow w-full h-full bg-transparent"></div>

            <button type="submit" disabled={@compiling?} class="w-full py-4 bg-cyan-950/50 hover:bg-cyan-900 text-cyan-400 hover:text-white transition-colors uppercase tracking-widest font-bold border-t border-cyan-900/50 shrink-0 flex items-center justify-center h-14">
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

          <!-- Step 2 Tooltip -->
          <div :if={@step == 2} class="absolute top-1/4 left-1/2 -translate-x-1/2 bg-black border border-cyan-500 p-4 shadow-[0_0_20px_rgba(34,211,238,0.4)] z-50 animate-pulse w-3/4 pointer-events-none">
            <p class="text-cyan-300 mb-2 uppercase tracking-widest">>> Task: Engine Ignition</p>
            <p class="text-gray-400 text-xs">Write a line of code in the Monaco Editor (e.g. <span class="text-pink-400">IO</span>.puts("Hello")) and click <strong>[ Compile Module ]</strong>.</p>
          </div>
        </div>

        <!-- ================= STEP 3: IEx CONSOLE ================= -->
        <div class={["w-full lg:w-1/2 flex flex-col bg-[#050505] transition-all duration-500 min-h-[40vh]", if(@step != 3, do: "opacity-30 grayscale pointer-events-none", else: "ring-2 ring-cyan-400 bg-cyan-900/10 z-10 relative")]}>
          <div class="p-4 lg:p-5 bg-gray-900/30 border-b border-gray-800">
            <h3 class="text-gray-500 uppercase tracking-widest font-space text-xs truncate">IEx Console Session</h3>
          </div>

          <div id="iex-output" class="flex-grow p-4 lg:p-5 overflow-y-auto space-y-1 font-code text-[14px]">
            <%= for log <- @iex_logs do %>
              <%= case log.type do %>
                <% :sys -> %> <p class="text-gray-600"><%= log.text %></p>
                <% :input -> %> <p class="text-cyan-500">iex> <span class="text-gray-300"><%= log.text %></span></p>
                <% :output -> %> <p class="text-green-400/90 whitespace-pre-wrap"><%= log.text %></p>
                <% :error -> %> <p class="text-red-500"><%= log.text %></p>
              <% end %>
            <% end %>
          </div>

          <form phx-submit="run_iex" phx-target={@myself} class="flex items-center p-4 border-t border-gray-800 bg-[#0a0a0c] shrink-0 overflow-hidden">
            <span class="text-cyan-600 mr-3 font-code font-bold flex-shrink-0">iex></span>
            <input type="text" name="command" id="iex-input" phx-hook="IexTerminal" autocomplete="off" spellcheck="false" placeholder="Enter command..." class="flex-grow bg-transparent text-gray-200 font-code outline-none border-none focus:ring-0 p-0 placeholder-gray-700 min-w-[200px]" />
          </form>

          <!-- Step 3 Tooltip -->
          <div :if={@step == 3} class="absolute top-1/4 left-1/2 -translate-x-1/2 bg-black border border-cyan-500 p-4 shadow-[0_0_20px_rgba(34,211,238,0.4)] z-50 animate-pulse w-3/4 pointer-events-none">
            <p class="text-cyan-300 mb-2 uppercase tracking-widest">>> Task: BEAM Execution</p>
            <p class="text-gray-400 text-xs">Verify terminal logic. Type <strong class="text-green-400">1 + 1</strong> and press ENTER to evaluate.</p>
          </div>
        </div>
      </div>

      <!-- ================= STEP 4: COMPLETION OVERLAY ================= -->
      <div :if={@step == 4} class="absolute inset-0 z-50 bg-black/90 backdrop-blur-md flex flex-col items-center justify-center pointer-events-auto">
        <h2 class="text-4xl text-cyan-400 font-space font-bold tracking-widest uppercase drop-shadow-[0_0_15px_rgba(34,211,238,0.5)] mb-4 animate-pulse">Diagnostics Complete</h2>
        <p class="text-gray-300 font-mono mb-8">System is calibrated and ready for primary directives.</p>
        <button phx-click="complete_tutorial" phx-target={@myself} class="border-2 border-cyan-500 bg-cyan-900/30 hover:bg-cyan-500 hover:text-black text-cyan-300 px-8 py-4 font-bold tracking-widest uppercase transition-all duration-300 hover:scale-105">
          [ Progress to Level 001 ]
        </button>
      </div>

    </div>
    """
  end

  # --- Event Handlers ---

  # User clicks play on the audio player
  def handle_event("advance_step_1", _, socket) do
    if socket.assigns.step == 1 do
      {:noreply, assign(socket, step: 2)}
    else
      {:noreply, socket}
    end
  end

  # User hits compile on the Monaco editor
  def handle_event("compile_code", %{"code" => code}, socket) do
    Process.send_after(self(), {:execute_compile_0, code}, 800)
    {:noreply, assign(socket, compiling?: true, user_code: code)}
  end

  # User enters a command in IEx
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

    # Clean the string of spaces to check if they typed 1+1 or if the result is 2
    clean_cmd = String.replace(cmd, " ", "")

    if clean_cmd == "1+1" or result == "2" do
      # SUCCESS! Unlock Step 4
      {:noreply, assign(socket, step: 4)}
    else
      # Wrong command, clear the input so they can try again
      {:noreply, push_event(socket, "clear_iex", %{})}
    end
  end

  def handle_event("complete_tutorial", _, socket) do
    send(self(), {:level_complete, 0})
    {:noreply, socket}
  end

  # --- State Updates (For the Compiler Delay) ---

  def update(%{execute_compile: code}, socket) do
    logs = socket.assigns.iex_logs ++ [%{type: :sys, text: "Compiling..."}]
    {status, result} = safe_eval(code)

    new_log =
      case status do
        :ok -> %{type: :output, text: result}
        :error -> %{type: :error, text: result}
      end

    # Turn off compiler, post logs, and automatically jump to STEP 3!
    {:ok, assign(socket, compiling?: false, step: 3, iex_logs: logs ++ [new_log])}
  end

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
