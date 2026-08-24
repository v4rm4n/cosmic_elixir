defmodule CosmicElixirWeb.MenuLive do
  use CosmicElixirWeb, :live_view

  def mount(_params, _session, socket) do
    # 1. The structural definition of our levels
    base_levels = [
      %{id: 0, num: "000", name: "Pilot"},
      %{id: 1, num: "001", name: "Station Blueprint"},
      %{id: 2, num: "002", name: "System Heartbeat"},
      %{id: 3, num: "003", name: "System Failures"},
      %{id: 4, num: "004", name: "Cosmic Hazards"},
      %{id: 5, num: "005", name: "Deep Space Relay"},
      %{id: 6, num: "006", name: "Internal Network"},
      %{id: 7, num: "007", name: "Deep Space Radar"},
      %{id: 8, num: "008", name: "Command Deck"},
      %{id: 9, num: "009", name: "Black Box Recorder"}
    ]

    # 2. Read the persistent save file from the disk!
    save_data = CosmicElixir.SaveState.read_save()
    unlocked_ids = save_data.unlocked_levels

    # 3. Dynamically set the status of each level based on the save file
    levels = Enum.map(base_levels, fn level ->
      status = if level.id in unlocked_ids, do: :unlocked, else: :locked
      Map.put(level, :status, status)
    end)

    {:ok,
     assign(socket,
       screen: :main_menu,
       is_muted: false,
       bg_music: "/audio/leberch-space-ambient-509783.mp3",
       levels: levels,
       page: 1,
       per_page: 3
     )}
  end

  def render(assigns) do
    # Calculate pagination details
    total_pages = ceil(length(assigns.levels) / assigns.per_page)
    current_levels = Enum.slice(assigns.levels, (assigns.page - 1) * assigns.per_page, assigns.per_page)

    # Expose them to the template
    assigns = assign(assigns, total_pages: total_pages, current_levels: current_levels)

    ~H"""
    <!-- Import a Futuristic Sci-Fi Font & Custom Slide Animation -->
    <style>
      @import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700;900&display=swap');
      .font-space { font-family: 'Orbitron', sans-serif; }

      @keyframes slide-in-right {
        0% { opacity: 0; transform: translateX(30px); }
        100% { opacity: 1; transform: translateX(0); }
      }
      .animate-slide-in {
        animation: slide-in-right 0.3s ease-out forwards;
      }
    </style>

    <canvas id="cosmic-canvas" phx-hook="CosmicBackground" phx-update="ignore" class="absolute top-0 left-0 w-full h-full"></canvas>

    <div id="audio-engine" phx-hook="AudioEngine" data-muted={to_string(@is_muted)} class="hidden">
      <audio id="bgm" src={@bg_music} loop></audio>
      <audio id="sfx"></audio>
    </div>

    <div class="absolute inset-0 z-10 flex flex-col items-center justify-center text-white pointer-events-none selection:bg-cyan-900">

      <!-- ================= MAIN MENU ================= -->
      <div :if={@screen == :main_menu} class="text-center pointer-events-auto">
        <h1 class="text-6xl md:text-8xl text-cyan-400 mb-12 tracking-widest drop-shadow-[0_0_15px_rgba(34,211,238,0.5)] font-space font-black uppercase">
          Cosmic Elixir
        </h1>

        <button
          phx-click="go_to_levels"
          class="font-space font-bold border-2 border-cyan-500 bg-black/60 hover:bg-cyan-900/80 hover:text-cyan-300 px-12 py-4 text-3xl transition-all duration-300 tracking-widest shadow-[0_0_15px_rgba(34,211,238,0.3)] hover:scale-105 uppercase"
        >
          Enter Levels
        </button>
      </div>

      <!-- ================= LEVELS SUB-MENU ================= -->
      <div :if={@screen == :levels_menu} class="text-center pointer-events-auto w-full max-w-4xl p-8 bg-black/70 border border-cyan-900/50 shadow-[0_0_30px_rgba(8,145,178,0.3)] backdrop-blur-sm flex flex-col justify-between overflow-hidden">

        <h2 class="text-4xl text-cyan-500 mb-10 font-space font-bold tracking-widest drop-shadow-[0_0_10px_rgba(8,145,178,0.8)] uppercase">
          Select Level
        </h2>

        <!-- The Grid (Changing the ID forces the slide-in animation to replay!) -->
        <div id={"grid-page-#{@page}"} class="grid grid-cols-1 md:grid-cols-3 gap-6 font-mono mb-10 animate-slide-in min-h-[140px]">

          <%= for level <- @current_levels do %>
            <%= if level.status == :unlocked do %>
              <button phx-click="start_level" phx-value-id={level.id} class="border border-cyan-700 p-6 hover:bg-cyan-900/50 transition-colors group">
                <div class="font-space font-bold text-2xl text-cyan-400 mb-2 group-hover:text-white tracking-wider">
                  Level <%= level.num %>
                </div>
                <div class="text-xs text-cyan-500/70 uppercase tracking-widest"><%= level.name %></div>
              </button>
            <% else %>
              <button class="border border-gray-800 p-6 opacity-50 cursor-not-allowed">
                <div class="font-space font-bold text-2xl text-gray-600 mb-2 tracking-wider">
                  Level <%= level.num %>
                </div>
                <div class="text-xs text-gray-700 uppercase tracking-widest">LOCKED</div>
              </button>
            <% end %>
          <% end %>

        </div>

        <!-- Pagination Controls -->
        <div class="flex justify-between items-center w-full max-w-md mx-auto mb-10 font-mono text-sm tracking-widest">
          <button
            phx-click="prev_page"
            disabled={@page == 1}
            class={["transition-colors", if(@page == 1, do: "text-gray-700 cursor-not-allowed", else: "text-cyan-500 hover:text-cyan-300")]}
          >
            &lt; Prev
          </button>

          <span class="text-gray-500">Page <%= @page %> / <%= @total_pages %></span>

          <button
            phx-click="next_page"
            disabled={@page == @total_pages}
            class={["transition-colors", if(@page == @total_pages, do: "text-gray-700 cursor-not-allowed", else: "text-cyan-500 hover:text-cyan-300")]}
          >
            Next >
          </button>
        </div>

        <!-- Back Button -->
        <button
          phx-click="go_to_main"
          class="self-center font-space text-cyan-600 hover:text-cyan-300 transition-colors tracking-widest uppercase text-sm border-b border-transparent hover:border-cyan-300 pb-1"
        >
          [ Return to Title Page ]
        </button>
      </div>
    </div>

    <!-- ================= LEVEL 000 GAMEPLAY ================= -->
    <div :if={@screen == :level_000} class="absolute inset-0 z-20 flex items-center justify-center p-8 bg-black/60 backdrop-blur-sm">
      <.live_component module={CosmicElixirWeb.Level000Component} id="level_0_tutorial" />
    </div>

    <!-- ================= LEVEL 01 GAMEPLAY ================= -->
    <div :if={@screen == :level_01} class="absolute inset-0 z-20 flex items-center justify-center p-8 bg-black/60 backdrop-blur-sm">
      <.live_component module={CosmicElixirWeb.Level001Component} id="level_1_terminal" />
    </div>

    <!-- Audio Toggle Button (Global) -->
    <button
      phx-click="toggle_mute"
      class={[
        "fixed bottom-4 right-4 z-50 font-mono text-[10px] md:text-xs border px-3 py-2 pointer-events-auto transition-colors bg-black/80 hover:bg-white/10 backdrop-blur-sm shadow-[0_0_15px_rgba(0,0,0,0.8)]",
        if(@is_muted, do: "border-red-900 text-red-500", else: "border-cyan-900 text-cyan-500")
      ]}
    >
      <%= if @is_muted, do: "[ AUX: OFF ]", else: "[ AUX: ON ]" %>
    </button>
    """
  end

  # --- Event Handlers (handle_event/3) ---

  def handle_event("toggle_mute", _, socket) do
    new_mute_state = !socket.assigns.is_muted
    play_now = socket.assigns.screen != :main_menu

    socket =
      socket
      |> assign(:is_muted, new_mute_state)
      |> push_event("toggle_mute", %{is_muted: new_mute_state, play_now: play_now})

    {:noreply, socket}
  end

  def handle_event("go_to_levels", _, socket) do
    socket =
      socket
      |> assign(screen: :levels_menu, page: 1)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
      |> push_event("play_bgm", %{})

    {:noreply, socket}
  end

  def handle_event("go_to_main", _, socket) do
    socket =
      socket
      |> assign(:screen, :main_menu)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
      |> push_event("pause_bgm", %{})

    {:noreply, socket}
  end

  def handle_event("next_page", _, socket) do
    socket =
      socket
      |> assign(:page, socket.assigns.page + 1)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})

    {:noreply, socket}
  end

  def handle_event("prev_page", _, socket) do
    socket =
      socket
      |> assign(:page, socket.assigns.page - 1)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})

    {:noreply, socket}
  end

  # Start Level 000
  def handle_event("start_level", %{"id" => "0"}, socket) do
    {:noreply, assign(socket, screen: :level_000) |> push_event("play_sfx", %{file: "/audio/pop.mp3"})}
  end

  # Intercepts the click on "Level 01" and opens the terminal
  def handle_event("start_level", %{"id" => "1"}, socket) do
    socket =
      socket
      |> assign(:screen, :level_01)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
    {:noreply, socket}
  end

  # Catch-all for clicking Levels 2-9 before we build them
  def handle_event("start_level", _, socket), do: {:noreply, socket}


  # --- Info Handlers (handle_info/2) ---

  # Complete Level 000 -> Unlocks Level 1
  def handle_info({:level_complete, 0}, socket) do
    CosmicElixir.SaveState.unlock_level(1)
    save_data = CosmicElixir.SaveState.read_save()
    updated_levels = Enum.map(socket.assigns.levels, fn level ->
      Map.put(level, :status, if(level.id in save_data.unlocked_levels, do: :unlocked, else: :locked))
    end)
    {:noreply, assign(socket, screen: :levels_menu, levels: updated_levels)}
  end

  # Catches the "Abort" message from the component
  def handle_info(:return_to_menu, socket) do
    socket =
      socket
      |> assign(:screen, :levels_menu)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
    {:noreply, socket}
  end

  # Catches the "SUCCESS" message from the component
  def handle_info({:level_complete, 1}, socket) do
    CosmicElixir.SaveState.unlock_level(2)
    save_data = CosmicElixir.SaveState.read_save()

    updated_levels = Enum.map(socket.assigns.levels, fn level ->
      status = if level.id in save_data.unlocked_levels, do: :unlocked, else: :locked
      Map.put(level, :status, status)
    end)

    socket =
      socket
      |> assign(screen: :levels_menu, levels: updated_levels)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})

    {:noreply, socket}
  end

  # Catches the delayed compile message from Level 000 (Tutorial)
  def handle_info({:execute_compile_0, code}, socket) do
    send_update(CosmicElixirWeb.Level000Component, id: "level_0_tutorial", execute_compile: code)
    {:noreply, socket}
  end

  # Catches the delayed compile message from Level 1 and forwards it back to the component!
  def handle_info({:execute_compile, code}, socket) do
    send_update(CosmicElixirWeb.Level001Component, id: "level_1_terminal", execute_compile: code)
    {:noreply, socket}
  end
end
