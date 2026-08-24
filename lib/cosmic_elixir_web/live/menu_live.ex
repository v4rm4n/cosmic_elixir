defmodule CosmicElixirWeb.MenuLive do
  use CosmicElixirWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok,
     assign(socket,
       screen: :main_menu,
       # <--- Starts muted by default now!
       is_muted: false,
       bg_music: "/audio/leberch-space-ambient-509783.mp3"
     )}
  end

  def render(assigns) do
    ~H"""
    <!-- Import a Futuristic Sci-Fi Font -->
    <style>
      @import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700;900&display=swap');
      .font-space { font-family: 'Orbitron', sans-serif; }
    </style>
    <!-- The Interactive Canvas Background -->
    <canvas
      id="cosmic-canvas"
      phx-hook="CosmicBackground"
      phx-update="ignore"
      class="absolute top-0 left-0 w-full h-full"
    ></canvas>
    <!-- The Advanced Audio Engine -->
    <div id="audio-engine" phx-hook="AudioEngine" data-muted={to_string(@is_muted)} class="hidden">
      <audio id="bgm" src={@bg_music} loop></audio> <audio id="sfx"></audio>
    </div>
    <!-- The UI Overlay -->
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
      <div
        :if={@screen == :levels_menu}
        class="text-center pointer-events-auto w-full max-w-4xl p-8 bg-black/70 border border-cyan-900/50 shadow-[0_0_30px_rgba(8,145,178,0.3)] backdrop-blur-sm flex flex-col justify-between"
      >
        <h2 class="text-4xl text-cyan-500 mb-10 font-space font-bold tracking-widest drop-shadow-[0_0_10px_rgba(8,145,178,0.8)] uppercase">
          Select Level
        </h2>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 font-mono mb-12">
          <button class="border border-cyan-700 p-6 hover:bg-cyan-900/50 transition-colors group">
            <div class="font-space font-bold text-2xl text-cyan-400 mb-2 group-hover:text-white tracking-wider">
              Level 01
            </div>

            <div class="text-xs text-cyan-500/70 uppercase tracking-widest">Station Blueprint</div>
          </button>

          <button class="border border-gray-800 p-6 opacity-50 cursor-not-allowed">
            <div class="font-space font-bold text-2xl text-gray-600 mb-2 tracking-wider">
              Level 02
            </div>

            <div class="text-xs text-gray-700 uppercase tracking-widest">LOCKED</div>
          </button>

          <button class="border border-gray-800 p-6 opacity-50 cursor-not-allowed">
            <div class="font-space font-bold text-2xl text-gray-600 mb-2 tracking-wider">
              Level 03
            </div>

            <div class="text-xs text-gray-700 uppercase tracking-widest">LOCKED</div>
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
    <!-- Audio Toggle Button (Fixed Bottom Right) -->
    <button
      phx-click="toggle_mute"
      class={[
        "absolute bottom-6 right-6 z-20 font-mono text-xs border px-4 py-2 pointer-events-auto transition-colors bg-black/50 hover:bg-white/10",
        if(@is_muted, do: "border-red-900 text-red-500", else: "border-cyan-900 text-cyan-500")
      ]}
    >
      {if @is_muted, do: "[ AUDIO: OFF ]", else: "[ AUDIO: ON ]"}
    </button>
    """
  end

  # --- Event Handlers ---

  def handle_event("toggle_mute", _, socket) do
    new_mute_state = !socket.assigns.is_muted

    # Only play immediately upon unmuting if we are NOT on the main menu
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
      |> assign(:screen, :levels_menu)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
      # <--- Tells JS to start the music!
      |> push_event("play_bgm", %{})

    {:noreply, socket}
  end

  def handle_event("go_to_main", _, socket) do
    socket =
      socket
      |> assign(:screen, :main_menu)
      |> push_event("play_sfx", %{file: "/audio/andressamd-pop-click-576326.mp3"})
      # <--- Tells JS to pause the music!
      |> push_event("pause_bgm", %{})

    {:noreply, socket}
  end
end
