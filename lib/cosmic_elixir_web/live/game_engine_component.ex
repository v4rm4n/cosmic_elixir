defmodule CosmicElixirWeb.GameEngineComponent do
  use CosmicElixirWeb, :live_component

  # Define common SFX paths for easy reuse
  @sfx_click "/audio/sfx/pop.mp3"

  def mount(socket) do
    {:ok,
     assign(socket,
       processing: :idle,
       show_briefing?: true,
       show_objectives?: false, # <--- NEW STATE
       iex_logs: [],
       level_completed?: false
     )}
  end

  def update(%{level_module: module} = assigns, socket) do
    socket = assign(socket, assigns)

    socket =
      if Map.has_key?(socket.assigns, :vfs) do
        socket
      else
        vfs = module.initial_files()
        active_file = List.first(Map.keys(vfs))

        assign(socket,
          vfs: vfs,
          active_file: active_file,
          briefing: module.briefing(),
          objectives: module.objectives(),
          title: module.title(),
          iex_logs: [
            %{type: :sys, text: "VFS Mounted. Loaded #{map_size(vfs)} files."},
            %{type: :sys, text: "Interactive Elixir (IEx) - Terminal Ready"}
          ]
        )
      end

    {:ok, socket}
  end

  # --- ASYNC COMPILATION / TESTING CALLBACKS ---

  def update(%{execute_compile: vfs}, socket) do
    logs = socket.assigns.iex_logs ++ [%{type: :sys, text: "Compiling VFS into BEAM memory..."}]
    {status, eval_data} = compile_vfs_only(vfs)

    new_entries = build_log_entries(status, eval_data)
    {:ok, assign(socket, processing: :idle, iex_logs: logs ++ new_entries)}
  end

  def update(%{execute_test: vfs}, socket) do
    logs = socket.assigns.iex_logs ++ [%{type: :sys, text: "Running System Diagnostics..."}]
    {status, eval_data} = compile_and_verify_vfs(vfs, socket.assigns.level_module)

    new_entries = build_log_entries(status, eval_data)

    is_complete = if status == :ok, do: true, else: socket.assigns.level_completed?

    {:ok, assign(socket, processing: :idle, iex_logs: logs ++ new_entries, level_completed?: is_complete)}
  end

  def update(assigns, socket) do
    {:ok, assign(socket, assigns)}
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

      <!-- 1. MISSION BRIEFING MODAL (Narrative only) -->
      <div
        :if={@show_briefing?}
        class="absolute inset-0 z-50 bg-black/80 backdrop-blur-sm flex items-center justify-center p-4 md:p-8 pointer-events-auto"
      >
        <div class="bg-[#0a0a0c] border-2 border-cyan-500 max-w-4xl w-full max-h-[85vh] flex flex-col p-6 md:p-10 shadow-[0_0_40px_rgba(34,211,238,0.3)] relative">
          <h2 class="text-2xl md:text-3xl text-cyan-400 font-space font-bold uppercase tracking-widest mb-6 border-b border-cyan-900/50 pb-4 shrink-0">
            {@title}
          </h2>

          <div class="text-gray-300 font-code text-[15px] md:text-base leading-relaxed overflow-y-auto pr-4 cyber-scroll flex-grow break-words">
            {raw(@briefing)}
          </div>

          <button
            type="button"
            phx-click="toggle_briefing"
            phx-target={@myself}
            class="mt-8 w-full py-4 bg-cyan-950/50 hover:bg-cyan-900 text-cyan-400 hover:text-white transition-colors uppercase tracking-widest font-bold border border-cyan-900/50 shrink-0 text-lg shadow-[0_0_15px_rgba(8,145,178,0.2)]"
          >
            ACKNOWLEDGE
          </button>
        </div>
      </div>

      <!-- 2. TASKS / OBJECTIVES MODAL (Technical requirements only) -->
      <div
        :if={@show_objectives?}
        class="absolute inset-0 z-50 bg-black/80 backdrop-blur-sm flex items-center justify-center p-4 md:p-8 pointer-events-auto"
      >
        <div class="bg-[#0a0a0c] border-2 border-purple-500 max-w-3xl w-full max-h-[85vh] flex flex-col p-6 md:p-10 shadow-[0_0_40px_rgba(168,85,247,0.3)] relative">
          <h2 class="text-2xl md:text-3xl text-purple-400 font-space font-bold uppercase tracking-widest mb-6 border-b border-purple-900/50 pb-4 shrink-0 flex items-center gap-3">
            <i class="fa-solid fa-list-check"></i> Diagnostic Criteria
          </h2>

          <div class="text-gray-300 font-code text-[15px] md:text-base leading-relaxed overflow-y-auto pr-4 cyber-scroll flex-grow break-words">
            <ul class="space-y-4">
              <%= for {objective, index} <- Enum.with_index(@objectives, 1) do %>
                <li class="flex items-start gap-4 p-4 bg-purple-950/20 border-l-2 border-purple-500">
                  <span class="text-pink-400 font-bold">[{index}]</span>
                  <span>{objective}</span>
                </li>
              <% end %>
            </ul>
          </div>

          <button
            type="button"
            phx-click="toggle_objectives"
            phx-target={@myself}
            class="mt-8 w-full py-4 bg-purple-950/50 hover:bg-purple-900 text-purple-400 hover:text-white transition-colors uppercase tracking-widest font-bold border border-purple-900/50 shrink-0 text-lg shadow-[0_0_15px_rgba(168,85,247,0.2)]"
          >
            CLOSE DIAGNOSTICS
          </button>
        </div>
      </div>

      <!-- TOP BAR -->
      <div
        phx-hook="StationLog"
        id="station-log-player"
        class="bg-cyan-950/40 border-b border-cyan-900/50 p-4 flex flex-wrap items-center justify-between gap-4 text-xs font-space shrink-0"
      >
        <audio src="/audio/game/00_houston.mp3"></audio>
        <div class="flex items-center gap-4 w-full md:w-auto flex-grow">
          <span class="text-cyan-500 font-bold uppercase tracking-widest whitespace-nowrap">Audio Log</span>
          <button
            id="log-play"
            class="hover:text-cyan-300 transition-colors tracking-widest w-12 text-2xl transform hover:scale-110 flex justify-center"
          >▶</button>
          <input
            type="range"
            id="log-seeker"
            value="0"
            max="100"
            class="flex-grow h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500 min-w-[100px]"
          />
          <span id="log-time" class="text-gray-400 w-10 text-right">0:00</span>
        </div>
        <div class="flex items-center gap-4 text-gray-400 w-full md:w-auto justify-between">
          <div class="flex items-center gap-2">
            <span>VOL:</span><input
              type="range"
              id="log-volume"
              min="0"
              max="1"
              step="0.1"
              value="0.8"
              class="w-16 h-1 bg-gray-800 rounded-lg appearance-none cursor-pointer accent-cyan-500"
            />
          </div>
          <div class="flex items-center gap-2">
            <span>SPD:</span><select
              id="log-speed"
              class="bg-transparent border-none outline-none text-cyan-500 cursor-pointer p-0 focus:ring-0"
            ><option value="1" selected>1.0x</option></select>
          </div>
        </div>
      </div>

      <!-- FLATTENED SPLIT VIEW -->
      <div class="flex flex-col lg:flex-row flex-grow overflow-hidden w-full">
        <!-- 1. FILE EXPLORER PANE -->
        <div
          id="pane-explorer"
          class="flex flex-col bg-[#050505] shrink-0"
          style="width: 20%; min-width: 150px;"
        >
          <div class="p-3 bg-cyan-950/20 border-b border-cyan-900/50 text-[10px] md:text-xs text-cyan-600 font-bold uppercase tracking-widest font-space shrink-0 truncate">
            Explorer
          </div>
          <div class="flex-grow overflow-y-auto cyber-scroll p-2 space-y-1">
            <%= for {filename, _} <- @vfs do %>
              <button
                phx-click="select_file"
                phx-value-file={filename}
                phx-target={@myself}
                class={[
                  "w-full text-left px-2 py-2 text-xs font-code transition-colors truncate",
                  if(@active_file == filename,
                    do: "bg-cyan-900/40 text-cyan-300 border-l-2 border-cyan-400",
                    else: "text-gray-500 hover:text-gray-300 hover:bg-white/5"
                  )
                ]}
              >
                {filename}
              </button>
            <% end %>
          </div>
        </div>

        <!-- RESIZER 1 -->
        <div
          id="resizer-explorer"
          phx-hook="PanelResizer"
          data-target="pane-explorer"
          data-direction="left"
          class="hidden lg:block w-[6px] bg-cyan-900/30 hover:bg-cyan-500 cursor-col-resize shrink-0 transition-colors z-10 border-x border-cyan-900/50"
        >
        </div>

        <!-- 2. MONACO EDITOR PANE -->
        <div
          id="pane-editor"
          class="flex flex-col flex-grow bg-[#0a0a0c] relative overflow-hidden"
          style="min-width: 300px;"
        >
          <div class="p-3 lg:p-4 bg-cyan-950/20 border-b border-cyan-900/50 flex justify-between items-center shrink-0">
            <h3 class="text-cyan-400 font-bold tracking-widest font-code text-xs truncate mr-2">
              {@active_file}
            </h3>

            <!-- NEW: DUAL BUTTONS -->
            <div class="flex items-center gap-2">
              <button
                type="button"
                phx-click="toggle_objectives"
                phx-target={@myself}
                class="text-[10px] text-purple-300 border border-purple-700 bg-purple-950/50 px-2 py-1 hover:bg-purple-900 transition-colors uppercase tracking-widest shrink-0"
              >☑ TASKS</button>

              <button
                type="button"
                phx-click="toggle_briefing"
                phx-target={@myself}
                class="text-[10px] text-cyan-300 border border-cyan-700 bg-cyan-950/50 px-2 py-1 hover:bg-cyan-900 transition-colors uppercase tracking-widest shrink-0"
              >☷ BRIEF</button>
            </div>
          </div>

          <!-- ISOLATED EDITOR WRAPPER -->
          <div
            id={"monaco-wrapper-#{@active_file}"}
            phx-update="ignore"
            class="flex-grow w-full relative"
          >
            <div
              id={"monaco-#{@active_file}"}
              phx-hook="MonacoEditor"
              data-input-id="hidden-code"
              class="absolute inset-0 bg-transparent"
            >
            </div>
          </div>

          <!-- ISOLATED FORM -->
          <form
            id="level-editor-form"
            phx-change="save_file"
            phx-submit="execute_action"
            phx-target={@myself}
            class="shrink-0 flex flex-col border-t border-cyan-900/50"
          >
            <input type="hidden" name="code" id="hidden-code" value={@vfs[@active_file]} />

            <div class="flex w-full">
              <!-- COMPILE BUTTON -->
              <button
                type="submit"
                name="action"
                value="compile"
                disabled={@processing != :idle}
                class="group w-1/2 h-10 py-3
                      bg-cyan-950/30 hover:bg-cyan-900/60
                      text-cyan-400 hover:text-cyan-200
                      transition-all duration-200
                      uppercase tracking-[0.18em] font-bold
                      border-r border-cyan-900/50
                      flex items-center justify-center gap-3
                      disabled:opacity-60 disabled:cursor-not-allowed"
              >
                <%= if @processing == :compile do %>
                  <div class="flex items-center gap-3 text-cyan-300">
                    <div class="mini-orbit-container scale-90">
                      <div class="mini-blue mini-leo"></div>
                      <div class="mini-green mini-leo"></div>
                      <div class="mini-red mini-leo"></div>
                    </div>
                    <span class="animate-pulse text-xs sm:text-sm">COMPILING_</span>
                  </div>
                <% else %>
                  <div class="flex items-center justify-center gap-2.5">
                    <img
                      src="/images/compile_flat.png"
                      alt="Compile"
                      class="w-5 h-5 md:w-6 md:h-6 object-contain brightness-0 invert
                            transition-transform duration-200
                            group-hover:scale-110"
                    />
                    <span class="text-xs sm:text-sm md:text-base">
                      COMPILE
                    </span>
                  </div>
                <% end %>
              </button>

              <!-- VERIFY / TEST BUTTON -->
              <button
                type="submit"
                name="action"
                value="test"
                disabled={@processing != :idle}
                class="group w-1/2 h-10 py-3
                      bg-purple-950/20 hover:bg-purple-900/60
                      text-purple-400 hover:text-purple-200
                      transition-all duration-200
                      uppercase tracking-[0.18em] font-bold
                      flex items-center justify-center gap-3
                      disabled:opacity-60 disabled:cursor-not-allowed"
              >
                <%= if @processing == :test do %>
                  <div class="flex items-center gap-3 text-purple-300">
                    <div class="mini-orbit-container scale-90">
                      <div class="mini-blue mini-leo"></div>
                      <div class="mini-green mini-leo"></div>
                      <div class="mini-red mini-leo"></div>
                    </div>
                    <span class="animate-pulse text-xs sm:text-sm">DIAGNOSTICS_</span>
                  </div>
                <% else %>
                  <div class="flex items-center justify-center gap-2.5">
                    <img
                      src="/images/test_flat.png"
                      alt="Test"
                      class="w-5 h-5 md:w-6 md:h-6 object-contain brightness-0 invert
                            transition-transform duration-200
                            group-hover:scale-110"
                    />
                    <span class="text-xs sm:text-sm md:text-base">
                      TEST
                    </span>
                  </div>
                <% end %>
              </button>
            </div>
          </form>
        </div>

        <!-- RESIZER 2 -->
        <div
          id="resizer-iex"
          phx-hook="PanelResizer"
          data-target="pane-iex"
          data-direction="right"
          class="hidden lg:block w-[6px] bg-cyan-900/30 hover:bg-cyan-500 cursor-col-resize shrink-0 transition-colors z-10 border-x border-cyan-900/50"
        >
        </div>

        <!-- 3. IEX PANE -->
        <div
          id="pane-iex"
          class="flex flex-col bg-[#050505] shrink-0"
          style="width: 40%; min-width: 300px;"
        >
          <div class="p-4 lg:p-5 bg-gray-900/30 border-b border-gray-800 flex justify-between items-center shrink-0">
            <h3 class="text-gray-500 uppercase tracking-widest font-space text-xs truncate">
              IEx Session
            </h3>

            <div class="flex items-center gap-4">
              <!-- THE COMPLETE BUTTON -->
              <button
                :if={@level_completed?}
                type="button"
                phx-click="complete_level"
                phx-target={@myself}
                class="text-green-400 hover:text-white border border-green-500 bg-green-900/30 hover:bg-green-600 transition-colors px-3 py-1 text-[10px] md:text-xs uppercase tracking-widest font-bold shadow-[0_0_15px_rgba(34,197,94,0.4)] animate-pulse rounded-sm"
              >
                [ Finish Sequence ]
              </button>

              <button
                type="button"
                phx-click="clear_logs"
                phx-target={@myself}
                class="group opacity-50 hover:opacity-100 transition-all duration-200 flex items-center justify-center"
                title="Clear Console"
              >
                <img
                  src="/images/wiping-swipe-for-floors.png"
                  alt="Clear"
                  class="w-4 h-4 md:w-5 md:h-5 object-contain brightness-0 invert transition-all duration-300 ease-out group-hover:scale-125 group-hover:rotate-[-12deg] group-hover:drop-shadow-[0_0_6px_rgba(34,211,238,0.8)]"
                />
              </button>
              <button
                type="button"
                phx-click="abort"
                phx-target={@myself}
                class="group opacity-70 hover:opacity-100 flex items-center justify-center transition-all duration-200"
                title="Abort"
              >
                <img
                  src="/images/close_flat.png"
                  alt="Abort"
                  class="w-4 h-4 md:w-5 md:h-5 object-contain brightness-0 saturate-100 [filter:invert(18%)_sepia(96%)_saturate(5100%)_hue-rotate(345deg)_brightness(65%)_contrast(110%)] transition-all duration-200 ease-out group-hover:scale-125 group-hover:rotate-90 group-hover:[filter:invert(25%)_sepia(100%)_saturate(6000%)_hue-rotate(345deg)_brightness(100%)_contrast(115%)] group-hover:drop-shadow-[0_0_7px_rgba(239,68,68,0.9)]"
                />
              </button>
            </div>
          </div>

          <div
            id="iex-output"
            class="flex-grow p-4 lg:p-5 overflow-y-auto space-y-1 font-code text-[14px]"
          >
            <%= for log <- @iex_logs do %>
              <%= case log.type do %>
                <% :sys -> %>
                  <p class="text-gray-600">{log.text}</p>
                <% :input -> %>
                  <p class="text-cyan-500">iex> <span class="text-gray-300">{log.text}</span></p>
                <% :stdout -> %>
                  <p class="text-gray-300 whitespace-pre-wrap">{log.text}</p>
                <% :output -> %>
                  <p class="text-green-400/90 whitespace-pre-wrap">{log.text}</p>
                <% :error -> %>
                  <p class="text-red-500">{log.text}</p>
              <% end %>
            <% end %>
          </div>

          <form
            phx-submit="run_iex"
            phx-target={@myself}
            class="flex items-center p-4 border-t border-gray-800 bg-[#0a0a0c] shrink-0"
          >
            <span class="text-cyan-600 mr-3 font-code font-bold">iex></span>
            <input
              type="text"
              name="command"
              id="iex-input"
              phx-hook="IexTerminal"
              autocomplete="off"
              spellcheck="false"
              placeholder="Execute terminal command..."
              class="flex-grow bg-transparent text-gray-200 font-code outline-none border-none focus:ring-0 p-0"
            />
          </form>
        </div>
      </div>
    </div>
    """
  end

  # --- Events ---

  def handle_event("complete_level", _, socket) do
    send(self(), {:level_complete, socket.assigns.level_module.id()})
    {:noreply, socket}
  end

  def handle_event("toggle_briefing", _, socket) do
    socket =
      socket
      # Toggling briefing ON closes objectives
      |> assign(show_briefing?: !socket.assigns.show_briefing?, show_objectives?: false)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  def handle_event("toggle_objectives", _, socket) do
    socket =
      socket
      # Toggling objectives ON closes briefing
      |> assign(show_objectives?: !socket.assigns.show_objectives?, show_briefing?: false)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  def handle_event("clear_logs", _, socket) do
    socket =
      socket
      |> assign(iex_logs: [%{type: :sys, text: "Terminal cleared."}])
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  def handle_event("abort", _, socket) do
    send(self(), :return_to_menu)

    socket =
      socket
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  def handle_event("select_file", %{"file" => file}, socket) do
    socket =
      socket
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, assign(socket, active_file: file)}
  end

  def handle_event("save_file", %{"code" => code}, socket) do
    vfs = Map.put(socket.assigns.vfs, socket.assigns.active_file, code)
    {:noreply, assign(socket, vfs: vfs)}
  end

  def handle_event("execute_action", %{"action" => action, "code" => code}, socket) do
    vfs = Map.put(socket.assigns.vfs, socket.assigns.active_file, code)

    socket =
      socket
      |> push_event("play_sfx", %{file: @sfx_click})

    if action == "compile" do
      Process.send_after(self(), {:execute_compile, vfs}, 800)

      {:noreply, assign(socket, processing: :compile, vfs: vfs)}
    else
      Process.send_after(self(), {:execute_test, vfs}, 800)
      {:noreply, assign(socket, processing: :test, vfs: vfs)}
    end
  end

  def handle_event("run_iex", %{"command" => cmd}, socket) do
    if String.trim(cmd) == "clear" do
      socket = assign(socket, iex_logs: [%{type: :sys, text: "Terminal cleared."}])
      {:noreply, push_event(socket, "clear_iex", %{})}
    else
      input_log = %{type: :input, text: cmd}
      {status, eval_data} = safe_eval_single(cmd)

      new_entries = build_log_entries(status, eval_data)
      new_logs = socket.assigns.iex_logs ++ [input_log] ++ new_entries

      is_complete =
        if socket.assigns.level_module.verify([]) == :ok, do: true, else: socket.assigns.level_completed?

      socket = assign(socket, iex_logs: new_logs, level_completed?: is_complete)

      {:noreply, push_event(socket, "clear_iex", %{})}
    end
  end

  # --- Compilation Engines ---

  defp build_log_entries(status, eval_data) do
    case status do
      :ok ->
        stdout_log =
          if eval_data.stdout != "",
            do: [%{type: :stdout, text: String.trim(eval_data.stdout)}],
            else: []

        stdout_log ++ [%{type: :output, text: eval_data.result}]

      :error ->
        stdout_log =
          if eval_data.stdout != "",
            do: [%{type: :stdout, text: String.trim(eval_data.stdout)}],
            else: []

        stdout_log ++ [%{type: :error, text: eval_data.result}]
    end
  end

  defp compile_vfs_only(vfs) do
    try do
      {:ok, pid} = StringIO.open("")
      original_gl = Process.group_leader()
      Process.group_leader(self(), pid)

      try do
        Enum.each(vfs, fn {_filename, code} -> Code.eval_string(code) end)
      after
        Process.group_leader(self(), original_gl)
      end

      {:ok, {stdout, _}} = StringIO.close(pid)
      {:ok, %{result: "VFS Compiled into BEAM memory. Modules ready.", stdout: stdout}}
    rescue
      e -> {:error, %{result: "Compile Error: #{Exception.message(e)}", stdout: ""}}
    end
  end

  defp compile_and_verify_vfs(vfs, level_module) do
    try do
      {:ok, pid} = StringIO.open("")
      original_gl = Process.group_leader()
      Process.group_leader(self(), pid)

      try do
        Enum.each(vfs, fn {_filename, code} -> Code.eval_string(code) end)
      after
        Process.group_leader(self(), original_gl)
      end

      {:ok, {stdout, _}} = StringIO.close(pid)

      case level_module.verify([]) do
        :ok -> {:ok, %{result: "System Verification: PASSED.", stdout: stdout}}
        {:error, msg} -> {:error, %{result: "Verification Failed: #{msg}", stdout: stdout}}
      end
    rescue
      e -> {:error, %{result: "System Crash: #{Exception.message(e)}", stdout: ""}}
    end
  end

  defp safe_eval_single(code) do
    try do
      {:ok, pid} = StringIO.open("")
      original_gl = Process.group_leader()
      Process.group_leader(self(), pid)

      {result, _} =
        try do
          Code.eval_string(code)
        after
          Process.group_leader(self(), original_gl)
        end

      {:ok, {stdout, _}} = StringIO.close(pid)

      clean_result =
        case result do
          {:module, mod, _, _} -> "{:module, #{inspect(mod)}}"
          _ -> inspect(result)
        end

      {:ok, %{result: clean_result, stdout: stdout}}
    rescue
      e -> {:error, %{result: Exception.message(e), stdout: ""}}
    end
  end
end
