defmodule CosmicElixirWeb.MenuLive do
  use CosmicElixirWeb, :live_view

  # Define common SFX paths for easy reuse
  @sfx_click "/audio/sfx/pop.mp3"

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
    levels =
      Enum.map(base_levels, fn level ->
        status = if level.id in unlocked_ids, do: :unlocked, else: :locked
        Map.put(level, :status, status)
      end)

    # 4. Scan for ambient music tracks present in priv/static
    ambient_tracks = scan_ambient_tracks()
    # Set default track to first found, or a fallback
    default_bg =
      List.first(ambient_tracks) ||
        %{file: "/audio/leberch-space-ambient-509783.mp3", name: "Default"}

    {:ok,
     assign(socket,
       screen: :main_menu,
       is_muted: false,
       show_library?: false,
       # The list for the swiper
       ambient_tracks: ambient_tracks,
       # Specifically what is loaded in <audio>
       current_bg_track: default_bg,
       levels: levels,
       page: 1,
       per_page: 3
     )}
  end

  # Helper to scan priv/static/audio/ambient
  defp scan_ambient_tracks do
    # Build path relative to the application root
    # Ensures it works in dev and mix releases
    priv_dir = :code.priv_dir(:cosmic_elixir)
    ambient_dir = Path.join([priv_dir, "static", "audio", "ambient"])

    if File.dir?(ambient_dir) do
      File.ls!(ambient_dir)
      # Filter for mp3s
      |> Enum.filter(&String.ends_with?(&1, ".mp3"))
      |> Enum.map(fn filename ->
        %{
          # The web URL path served by Plug.Static
          file: "/audio/ambient/#{filename}",
          # Human readable name based on filename
          name: filename |> Path.rootname() |> String.replace("_", " ") |> String.capitalize()
        }
      end)
    else
      # Fallback if directory doesn't exist
      []
    end
  end

  def render(assigns) do
    # Calculate pagination details
    total_pages = ceil(length(assigns.levels) / assigns.per_page)

    current_levels =
      Enum.slice(assigns.levels, (assigns.page - 1) * assigns.per_page, assigns.per_page)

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

      /* EQUALIZER CSS */
      .eq-container { display: flex; align-items: flex-end; height: 16px; gap: 2px; }
      .eq-bar { width: 3px; background: #22d3ee; border-radius: 1px; opacity: 0.35; height: 3px; }
      .playing .eq-bar { animation: sound 0ms -800ms linear infinite alternate; }
      .playing .eq-bar:nth-child(1) { animation-duration: 474ms; }
      .playing .eq-bar:nth-child(2) { animation-duration: 433ms; }
      .playing .eq-bar:nth-child(3) { animation-duration: 407ms; }
      .playing .eq-bar:nth-child(4) { animation-duration: 458ms; }
      .playing .eq-bar:nth-child(5) { animation-duration: 400ms; }
      @keyframes sound { 0% { opacity: 0.35; height: 3px; } 100% { opacity: 1; height: 16px; } }

      /* MUSIC PLAYER MODAL CSS */
      .swiper-slide { width: 250px; aspect-ratio: 1/1; border-radius: 10px; transition: transform 0.3s; cursor: pointer; position: relative;}
      .swiper-slide img { object-fit: cover; width: 100%; height: 100%; border-radius: inherit; -webkit-box-reflect: below -5px linear-gradient(transparent, transparent, rgba(0, 0, 0, 0.4)); }

      /* Overlay for track name */
      .swiper-slide .track-overlay {
        position: absolute; inset: 0;
        background: linear-gradient(to top, rgba(0,0,0,0.8), transparent);
        border-radius: inherit;
        display: flex; align-items: flex-end; padding: 1rem;
        opacity: 0; transition: opacity 0.3s;
      }
      .swiper-slide:hover .track-overlay { opacity: 1; }
      .swiper-slide .track-title { color: #22d3ee; font-family: 'Orbitron', sans-serif; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 0.1em; }

      /* Active slide styling */
      .swiper-slide-active { border: 2px solid #22d3ee; box-shadow: 0 0 15px rgba(34,211,238,0.5); }

      /* Progress & Volume Sliders */
      #progress, #volume-slider { appearance: none; -webkit-appearance: none; width: 100%; background: rgba(34,211,238,0.2); border-radius: 4px; cursor: pointer; outline: none; }
      #progress { height: 6px; }
      #volume-slider { height: 4px; } /* Slightly thinner for volume */

      #progress::-webkit-slider-thumb { appearance: none; -webkit-appearance: none; background: #22d3ee; width: 14px; aspect-ratio: 1/1; border-radius: 50%; box-shadow: 0 0 10px #22d3ee; }
      #volume-slider::-webkit-slider-thumb { appearance: none; -webkit-appearance: none; background: #22d3ee; width: 10px; aspect-ratio: 1/1; border-radius: 50%; box-shadow: 0 0 5px #22d3ee; }

      /* ==================================================== */
      /* SPACESHIP CSS ANIMATIONS                             */
      /* ==================================================== */
      @keyframes light { from { fill: #4db858; } to { fill: #b8f2c0; } }
      @keyframes rotate-leg { from { transform: rotate(0deg); } to { transform: rotate(30deg); } }
      @keyframes head-nod { from { transform: rotate(-20deg); } to { transform: rotate(10deg); } }

      .spaceship-wrapper {
        /* This transition makes the JS position-swapping perfectly smooth */
        transition: transform 20s ease-in-out;

        /* Starting position (off-screen left) */
        transform: translate(-30vw, 50vh) rotate(10deg) scale(0.8);
        width: 15vw;
        min-width: 120px;
        opacity: 0.8;
      }

      .head { transform-origin: 62px 52px 0; animation: head-nod 2s infinite alternate ease-in-out; }

      .lantern_1 circle:nth-of-type(2) { animation: light 0.2s infinite alternate ease; }
      .lantern_2 circle:nth-of-type(2) { animation: light 0.4s infinite alternate ease; }
      .lantern_3 circle:nth-of-type(2) { animation: light 0.6s infinite alternate ease; }
      .lantern_4 circle:nth-of-type(2) { animation: light 0.8s infinite alternate ease; }
      .lantern_5 circle:nth-of-type(2) { animation: light 1.0s infinite alternate ease; }
      .lantern_6 circle:nth-of-type(2) { animation: light 1.2s infinite alternate ease; }
      .lantern_7 circle:nth-of-type(2) { animation: light 1.4s infinite alternate ease; }

      .leg { fill: #65998A; transform-origin: top; }
      .leg__1 { transform-origin: 30px 80px; animation-duration: 2s; }
      .leg__1__tip { transform-origin: 20px 99px 0; animation-duration: 2.5s; }
      .leg__2 { transform-origin: 39px 87px; animation-duration: 2s; animation-delay: .5s; }
      .leg__2__tip { transform-origin: 29px 104px 0; animation-duration: 1.5s; }
      .leg__3 { transform-origin: 65px 89px 0; animation-duration: 2.4s; animation-delay: .4s; }
      .leg__3__tip { transform-origin: 71px 102px 0; animation-duration: 1.5s; }
      .leg__4 { transform-origin: 80px 80px; animation-duration: 8s; }
      .leg__4__tip { transform-origin: 85px 99px; animation-duration: 1.5s; }

      .leg--moving, .leg--moving-tip {
        animation-direction: alternate;
        animation-iteration-count: infinite;
        animation-name: rotate-leg;
        animation-timing-function: ease-in-out;
      }

      .st1{fill:#2E818E;} .st2{opacity:0.5;fill:#19474C;} .st3{fill:#FFFFFF;} .st4{fill:#1C4420;} .st5{fill:#389B47;} .st6{opacity:0.5;fill:#2E818E;} .st7{fill:#4DB858;} .st8{fill:#ADD799;} .st9{fill:#D9EBCE;}
    </style>

    <canvas
      id="cosmic-canvas"
      phx-hook="CosmicBackground"
      phx-update="ignore"
      class="absolute top-0 left-0 w-full h-full"
    ></canvas>

    <!-- ========================================================== -->
    <!-- WANDERING SPACESHIP (z-[5] to sit above canvas, behind UI) -->
    <!-- ========================================================== -->
    <div class="absolute inset-0 z-[5] pointer-events-none overflow-hidden">
      <div id="wandering-spaceship" phx-hook="SpaceshipRoam" phx-update="ignore" class="spaceship-wrapper absolute top-0 left-0 drop-shadow-[0_0_15px_rgba(34,211,238,0.3)]">
        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 109.3 116.8">
          <g id="leg-4" class="leg leg__4 leg--moving">
            <path
              class="leg"
              d="M83.7 99.6l-8.8-13c-.8-1.1-.4-2.7.7-3.4 1.2-.7 2.7-.3 3.3.9L86.4 98c.4.7.1 1.7-.6 2.1-.7.4-1.6.2-2.1-.5z"
            >
            </path>
            <path
              class="leg leg__4__tip leg--moving-tip"
              d="M82.3 107.1l1.8-8.6c.1-.7.8-1.1 1.5-.9.7.2 1.1.9.8 1.5l-2.7 8.4-2 4.7.6-5.1z"
            >
            </path>
          </g>
          <g id="leg-1" class="leg leg__1 leg--moving">
            <path
              class="leg"
              d="M23.5 99.6l8.8-13c.8-1.1.4-2.7-.7-3.4-1.2-.7-2.7-.3-3.3.9L20.8 98c-.4.7-.1 1.7.6 2.1.7.4 1.6.2 2.1-.5z"
            >
            </path>
            <path
              class="leg leg__1__tip leg--moving-tip"
              d="M24.9 107.1l-1.8-8.6c-.1-.7-.8-1.1-1.5-.9-.7.2-1.1.9-.8 1.5l2.7 8.4 2 4.7-.6-5.1z"
            >
            </path>
          </g>
          <g id="alien">
            <path
              id="body"
              class="st1"
              d="M63.6 52.4c.3-1.4.1-3.1-.1-4.4-.3-1.8-1.4-1.2-1.9-.7s.2 2 0 3.1c-.1.7-1 1.6-1.5 2.1-7.7 1.2-12.8 10.8-12.8 10.8 5.1.2 14.1 0 20.3 0-.2-5.5.6-10.1-4-10.9z"
            >
            </path>
            <g id="head" class="head">
              <path
                class="st1"
                d="M55.9 46.3l-3.1-1.7c-3.3-1.9-2.4-6.9 1.4-7.5l5.6-.9c4.1-.7 8.4.1 12.1 2.2l5.1 2.9c3.3 1.9 2.4 6.9-1.4 7.5l-3.6.6c-5.5.7-11.2-.3-16.1-3.1z"
              >
              </path>
              <circle class="st2" cx="54.9" cy="41.2" r="3.1"></circle>
              <circle class="st2" cx="75.1" cy="44.8" r="3.1"></circle>
              <circle class="st3" cx="56.3" cy="40.2" r=".9"></circle>
              <circle class="st3" cx="53.4" cy="42.1" r=".9"></circle>
              <circle class="st3" cx="76.6" cy="43.9" r=".9"></circle>
              <circle class="st3" cx="73.7" cy="45.7" r=".9"></circle>
            </g>
          </g>
          <g id="spaceship">
            <path class="st4" d="M37.8 92.6c-7-1.6-14.1-7.6-14.9-11h67S57.7 97 37.8 92.6z"></path>
            <path
              class="st5"
              d="M95.8 82.7l-17 1.2c-16.1 1.2-32.2 1.2-48.2 0l-16.8-1.2c-5.5 0-9.9-4.2-9.9-9.4s4.5-9.4 9.9-9.4h9l4.6.4c18.3 1.7 36.7 1.9 55 .6l13.5-1c5.5 0 9.9 4.2 9.9 9.4s-4.5 9.4-10 9.4z"
            >
            </path>
            <path class="st6" d="M77.4 14.1C108 9.3 88.3 56.2 89.2 63.9h-67s21.4-44.5 55.2-49.8z">
            </path>
            <path
              class="st7"
              d="M102.8 79.8l-9.8.6c-25.6 1.6-51.2 1.6-76.8 0l-9.8-.6c-3.6 0-6.5-2.9-6.5-6.5s2.9-6.5 6.5-6.5l9.8.6C41.8 69 67.4 69 93 67.4l9.8-.6c3.6 0 6.5 2.9 6.5 6.5s-2.9 6.5-6.5 6.5zM82.8 12.5s-.9 1.3-3 .3c-1.7-10.1-1.4-8.9-1.4-8.9L70.1 0l10 2.5 2.7 10z"
            >
            </path>
            <path
              class="st4"
              d="M21.9 61.2c-1.8 1.8-2.8 2.9-2.8 2.9l12.7 1c15.8 1.3 31.6 1.3 47.4 0L92.4 64c0-.3-.1-.6-.1-.9-.3-1.8-1.8-3-3.6-3l-5.9.5c-18 1.6-36.1 1.6-54-.1l-4.2-.4c-1.1.1-2 .5-2.7 1.1zM82.8 11.4c.9.4 1.7 2.1 1.8 3-1 .6-2.5.8-3.4.8-3.6 0-4.8-.8-4.8-.8s4-4.3 6.4-3z"
            >
            </path>
            <g id="lantern_1" class="lantern_1">
              <circle class="st4" cx="7.3" cy="73.5" r="3.6"></circle>
              <circle class="st8" cx="7.3" cy="73.5" r="2.9"></circle>
              <circle class="st9" cx="8" cy="72.9" r="1.8"></circle>
            </g>
            <g id="lantern_2" class="lantern_2">
              <circle class="st4" cx="23.1" cy="74.5" r="3.6"></circle>
              <circle class="st8" cx="23.1" cy="74.5" r="2.9"></circle>
              <circle class="st9" cx="23.8" cy="73.9" r="1.8"></circle>
            </g>
            <g id="lantern_3" class="lantern_3">
              <circle class="st4" cx="38.9" cy="75.5" r="3.6"></circle>
              <circle class="st8" cx="38.9" cy="75.5" r="2.9"></circle>
              <circle class="st9" cx="39.6" cy="74.9" r="1.8"></circle>
            </g>
            <g id="lantern_4" class="lantern_4">
              <circle class="st4" cx="54.7" cy="75.5" r="3.6"></circle>
              <circle class="st8" cx="54.7" cy="75.5" r="2.9"></circle>
              <circle class="st9" cx="55.4" cy="74.9" r="1.8"></circle>
            </g>
            <g id="lantern_5" class="lantern_5">
              <circle class="st4" cx="70.6" cy="75.5" r="3.6"></circle>
              <circle class="st8" cx="70.6" cy="75.5" r="2.9"></circle>
              <circle class="st9" cx="71.2" cy="74.9" r="1.8"></circle>
            </g>
            <g id="lantern_6" class="lantern_6">
              <circle class="st4" cx="86.4" cy="74.5" r="3.6"></circle>
              <circle class="st8" cx="86.4" cy="74.5" r="2.9"></circle>
              <circle class="st9" cx="87" cy="73.9" r="1.8"></circle>
            </g>
            <g id="lantern_7" class="lantern_7">
              <circle class="st4" cx="102.2" cy="73.5" r="3.6"></circle>
              <circle class="st8" cx="102.2" cy="73.5" r="2.9"></circle>
              <circle class="st9" cx="102.9" cy="72.9" r="1.8"></circle>
            </g>
            <path
              class="st6"
              d="M87.4 23.2c-1.2 0-2.2-1-2.2-2.2 0-1.2 1-2.2 2.2-2.2 1.2 0 2.2 1 2.2 2.2 0 1.2-1 2.2-2.2 2.2zM89.1 26.1c.8-.3 1.6.2 1.6 1.1 0 7.5-.6 14.3-3.3 22.2.9-9.8 1.7-14.9 1-22-.1-.6.2-1.1.7-1.3z"
            >
            </path>
          </g>
          <g id="leg-3" class="leg leg__3 leg--moving">
            <path
              class="leg"
              d="M70.8 104.2l-8.8-13c-.8-1.1-.4-2.7.7-3.4 1.2-.7 2.7-.3 3.3.9l7.5 13.8c.4.7.1 1.7-.6 2.1-.7.5-1.6.3-2.1-.4z"
            >
            </path>
            <path
              class="leg leg__3__tip leg--moving-tip"
              d="M69.4 111.7l1.8-8.6c.1-.7.8-1.1 1.5-.9.7.2 1.1.9.8 1.5l-2.7 8.4-2 4.7.6-5.1z"
            >
            </path>
          </g>
          <g id="leg-2" class="leg leg__2 leg--moving">
            <path
              class="leg"
              d="M32.2 104.2l8.8-13c.8-1.1.4-2.7-.7-3.4-1.2-.7-2.7-.3-3.3.9l-7.5 13.8c-.4.7-.1 1.7.6 2.1.7.5 1.6.3 2.1-.4z"
            >
            </path>
            <path
              class="leg leg__2__tip leg--moving-tip"
              d="M33.6 111.7l-1.8-8.6c-.1-.7-.8-1.1-1.5-.9-.7.2-1.1.9-.8 1.5l2.7 8.4 2 4.7-.6-5.1z"
            >
            </path>
          </g>
        </svg>
      </div>
    </div>

    <!-- Audio Toggle Button (Global) -->
    <button
      phx-click="toggle_mute"
      class={[
        "fixed bottom-4 right-4 z-50 rounded-full w-12 h-12 flex items-center justify-center border pointer-events-auto transition-colors bg-black/80 hover:bg-white/10 backdrop-blur-sm shadow-[0_0_15px_rgba(0,0,0,0.8)]",
        if(@is_muted, do: "border-red-900 text-red-500", else: "border-cyan-900 text-cyan-500")
      ]}
      title={if(@is_muted, do: "Unmute AUX", else: "Mute AUX")}
    >
      <%= if @is_muted do %>
        <i class="fa-solid fa-volume-xmark text-xl"></i>
      <% else %>
        <i class="fa-solid fa-volume-high text-xl"></i>
      <% end %>
    </button>

    <!-- Library Toggle Button (Equalizer Icon Only) -->
    <button
      phx-click="toggle_library"
      class="fixed bottom-20 right-4 z-50 rounded-full w-12 h-12 flex items-center justify-center border border-cyan-900 pointer-events-auto transition-colors bg-black/80 hover:bg-white/10 backdrop-blur-sm shadow-[0_0_15px_rgba(0,0,0,0.8)] text-cyan-500 group"
      title="Music Library"
    >
      <div id="audio-equalizer" class={["eq-container", if(!@is_muted, do: "playing")]}>
        <div class="eq-bar"></div><div class="eq-bar"></div><div class="eq-bar"></div>
        <div class="eq-bar"></div><div class="eq-bar"></div>
      </div>
    </button>

    <div class="absolute inset-0 z-10 flex flex-col items-center justify-center text-white pointer-events-none selection:bg-cyan-900">
      <!-- ================= MAIN MENU ================= -->
      <div
        :if={@screen == :main_menu}
        class="text-center pointer-events-auto flex flex-col items-center"
      >
        <!-- COMPOSITE COSMIC ELIXIR LOGO -->
        <div class="relative flex items-center justify-center w-64 h-64 md:w-80 md:h-80 mb-6 mx-auto hover:scale-110 transition-transform duration-700 cursor-pointer group">
          <svg
            class="absolute inset-0 w-full h-full text-white opacity-90 drop-shadow-[0_0_20px_#B88CD9] group-hover:drop-shadow-[0_0_30px_#B88CD9] rotate-[60deg] translate-x-[-35px] translate-y-[+47px] transition-all duration-500 origin-center"
            viewBox="145 347 100 100"
            fill="currentColor"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path d="M241.2,367c-3-5.1-10.8-6.8-21.8-4.7c-2.2,0.4-4.4,0.9-6.7,1.6c-1-1.4-2.4-2.5-4.1-2.9c-1.9-0.5-3.8-0.2-5.5,0.8 c-2.5,1.5-3.8,4.2-3.6,7c-4.9,2.1-9.9,4.7-14.8,7.6c-12.1,7.1-22.4,15.5-29.2,23.6c-7.2,8.7-9.6,16.3-6.6,21.4 c2.1,3.7,6.7,5.5,13.3,5.5c2.6,0,5.4-0.3,8.6-0.9c1.1-0.2,2.3-0.5,3.5-0.8c0.1,0.1,0.1,0.2,0.2,0.4c2,3.4,5.2,5.9,9.1,6.9 c1.3,0.3,2.5,0.5,3.8,0.5c2.6,0,5.2-0.7,7.5-2.1c5.9-3.5,8.5-10.4,6.8-16.7c1.3-0.7,2.6-1.5,4-2.2c12.1-7.1,22.4-15.5,29.2-23.6 C241.9,379.8,244.2,372.2,241.2,367z M205.2,365.6c0.5-0.3,1-0.4,1.5-0.4c0.2,0,0.5,0,0.8,0.1c0.8,0.2,1.4,0.7,1.8,1.4 c0.4,0.7,0.5,1.5,0.3,2.3c-0.2,0.8-0.7,1.4-1.4,1.8c-1.4,0.8-3.3,0.4-4.1-1.1C203.3,368.3,203.8,366.4,205.2,365.6z M192.5,427.3 c-2.4,1.4-5.3,1.8-8,1.1c-2.7-0.7-5-2.5-6.5-4.9c-1.4-2.5-1.8-5.3-1.1-8c0.7-2.7,2.5-5,4.9-6.5c1.7-1,3.5-1.5,5.3-1.5 c3.6,0,7.2,1.9,9.1,5.2C199.2,417.8,197.5,424.3,192.5,427.3z M203.2,408.3c-1.2,0.7-2.3,1.3-3.5,2c-2-3.3-5.2-5.6-8.9-6.6 c-3.8-1-7.8-0.5-11.3,1.6s-5.9,5.2-6.9,9.1c-0.6,2.3-0.6,4.6-0.2,6.9c-10.5,2.5-18,1.6-20.1-2c-3.9-6.6,9.2-24.3,34.3-39.1 c4.8-2.8,9.6-5.3,14.3-7.3c1.4,1.7,3.5,2.7,5.7,2.7c1.3,0,2.5-0.3,3.7-1c1.7-1,2.9-2.6,3.4-4.5c0.2-0.6,0.2-1.3,0.2-1.9 c2.1-0.6,4.2-1.1,6.2-1.5c2.9-0.6,5.5-0.8,7.8-0.8c4.8,0,8.2,1.2,9.5,3.4C241.4,375.9,228.3,393.6,203.2,408.3z" />
          </svg>
          <svg
            class="relative w-24 md:w-32 z-10 drop-shadow-[0_0_20px_rgba(184,140,217,0.7)] group-hover:drop-shadow-[0_0_35px_rgba(184,140,217,1)] transition-all duration-500"
            fill="none"
            overflow="visible"
            viewBox="0 0 195 245"
            xmlns="http://www.w3.org/2000/svg"
          >
            <g id="logo-elixir">
              <g id="symbol">
                <path
                  fill="#8847B9"
                  d="M125.504 111.281c-5.677-5.353-12.253-10.842-19.865-16.313-18.3-13.152-27.443-29.06-31.812-43.468 0 0-5.16 8.602-9.827 17.602C56.481 83.602 49.5 107.5 51 127c2.354 5.818 5.048 9.821 8.206 15.883 4.608 8.849 9.872 16.481 15.487 23.062q2.679.37 5.332.557c23.224 1.637 44.394-7.179 51.691-23.619 5.937-13.377-6.212-31.602-6.212-31.602"
                >
                </path>
                <path
                  fill="#B88CD9"
                  d="M159.896 161.988C156.513 88.578 87.14 100.885 87.14 0a152 152 0 0 0-15.563 11.124s-4.4 18.453 2.25 40.376c4.37 14.409 13.512 30.316 31.812 43.468 7.612 5.471 14.188 10.96 19.865 16.313 28.735 27.099 34.392 50.707 34.392 50.707"
                >
                </path>
                <path
                  fill="#6E2E9E"
                  d="M71.577 11.124S53.649 28.173 40.105 59.99a174 174 0 0 0-3.576 9.112S38.626 96.416 51 127c-1.5-19.5 5.481-43.398 13-57.898 4.667-9 9.826-17.602 9.826-17.602-6.648-21.923-2.25-40.376-2.25-40.376"
                >
                </path>
                <path
                  fill="var(--fill-0, #B88CD9)"
                  d="M71.577 11.124c-21.02 17.105-36.483 38.81-47.545 60.844 0 0-4.218 20.93 1.717 48.915 0 0 .663-23.734 10.78-51.781a174 174 0 0 1 3.576-9.112C53.65 28.173 71.577 11.124 71.577 11.124"
                >
                </path>
                <path
                  fill="#8847B9"
                  d="M24.032 71.968C6.572 106.745.076 142.345.001 161.988c0 0 14.733 24.636 53.497 32.921a120 120 0 0 0 15.4 2.237 132 132 0 0 1-5.031-5.074c-4.54-4.831-8.706-10.138-12.438-15.464-10.72-15.302-17.854-30.759-19.953-35.53-.463-.945-.643-1.494-.643-1.494-2.569-6.931-3.735-12.337-5.084-18.701-5.935-27.985-1.717-48.915-1.717-48.915"
                >
                </path>
                <path
                  fill="#6E2E9E"
                  d="M110.056 194.096c36.101-8.969 49.84-32.108 49.84-32.108s-5.657-23.608-34.392-50.707c0 0 12.149 18.225 6.212 31.602-7.297 16.44-28.467 25.256-51.692 23.619a80 80 0 0 1-5.331-.557c11.201 13.13 23.797 22.076 35.363 28.151"
                >
                </path>
                <path
                  fill="#B88CD9"
                  d="M160 165.169a120 120 0 0 0-.104-3.181s-13.739 23.139-49.84 32.108c20.82 10.936 38.302 12.573 38.302 12.573 7.387-12.093 11.642-26.301 11.642-41.5"
                >
                </path>
                <path
                  fill="#8847B9"
                  d="M110.056 194.096c-8.678 2.156-18.649 3.493-30.031 3.493a138 138 0 0 1-11.127-.443c29.683 28.345 60.463 30.858 60.463 30.858a80.3 80.3 0 0 0 18.997-21.335s-17.482-1.637-38.302-12.573"
                >
                </path>
                <path
                  fill="#B88CD9"
                  d="M68.898 197.146a120 120 0 0 1-15.4-2.237c.462 3.07.964 5.947 1.502 8.591 5.712 28.089 25.025 41.5 25.025 41.5 18.615 0 35.746-6.349 49.336-16.996 0 0-30.78-2.513-60.463-30.858"
                >
                </path>
                <path
                  fill="#A066CC"
                  d="M.049 165.169C.049 209.258 35.855 245 80.025 245c0 0-19.313-13.411-25.025-41.5a171 171 0 0 1-1.502-8.591C14.734 186.624.001 161.988.001 161.988a80 80 0 0 0 .048 3.181"
                >
                </path>
                <path
                  fill="#531F7A"
                  d="M80.025 197.589c11.382 0 21.353-1.337 30.031-3.493-11.566-6.075-24.162-15.021-35.363-28.151-5.615-6.581-10.879-14.213-15.487-23.062C56.048 136.821 53.354 132.818 51 127 38.626 96.416 36.529 69.102 36.529 69.102c-10.117 28.047-10.78 51.781-10.78 51.781 1.35 6.364 2.515 11.77 5.084 18.701 0 0 .218.528.643 1.494 2.099 4.771 9.233 20.228 19.953 35.53 3.732 5.326 7.898 10.633 12.438 15.464a132 132 0 0 0 5.031 5.074q.782.064 1.574.118c3.068.213 6.25.325 9.553.325"
                >
                </path>
              </g>
            </g>
          </svg>
        </div>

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
        class="text-center pointer-events-auto w-full max-w-4xl p-8 bg-black/70 border border-cyan-900/50 shadow-[0_0_30px_rgba(8,145,178,0.3)] backdrop-blur-sm flex flex-col justify-between overflow-hidden"
      >
        <h2 class="text-4xl text-cyan-500 mb-10 font-space font-bold tracking-widest drop-shadow-[0_0_10px_rgba(8,145,178,0.8)] uppercase">
          Select Level
        </h2>
        <div
          id={"grid-page-#{@page}"}
          class="grid grid-cols-1 md:grid-cols-3 gap-6 font-mono mb-10 animate-slide-in min-h-[140px]"
        >
          <%= for level <- @current_levels do %>
            <%= if level.status == :unlocked do %>
              <button
                phx-click="start_level"
                phx-value-id={level.id}
                class="border border-cyan-700 p-6 hover:bg-cyan-900/50 transition-colors group"
              >
                <div class="font-space font-bold text-2xl text-cyan-400 mb-2 group-hover:text-white tracking-wider">
                  Level {level.num}
                </div>
                <div class="text-xs text-cyan-500/70 uppercase tracking-widest">{level.name}</div>
              </button>
            <% else %>
              <button class="border border-gray-800 p-6 opacity-50 cursor-not-allowed">
                <div class="font-space font-bold text-2xl text-gray-600 mb-2 tracking-wider">
                  Level {level.num}
                </div>
                <div class="text-xs text-gray-700 uppercase tracking-widest">LOCKED</div>
              </button>
            <% end %>
          <% end %>
        </div>

        <div class="flex justify-between items-center w-full max-w-md mx-auto mb-10 font-mono text-sm tracking-widest">
          <button
            phx-click="prev_page"
            disabled={@page == 1}
            class={[
              "transition-all flex items-center gap-2",
              if(@page == 1,
                do: "opacity-30 cursor-not-allowed",
                else: "text-white hover:opacity-70 hover:-translate-x-1"
              )
            ]}
          >
            <img
              src="/images/prev.png"
              alt="Previous"
              class="w-5 h-5 brightness-0 invert"
            />
          </button>

          <span class="text-gray-500">Page {@page} / {@total_pages}</span>

          <button
            phx-click="next_page"
            disabled={@page == @total_pages}
            class={[
              "transition-all flex items-center gap-2",
              if(@page == @total_pages,
                do: "opacity-30 cursor-not-allowed",
                else: "text-white hover:opacity-70 hover:translate-x-1"
              )
            ]}
          >
            <img
              src="/images/next.png"
              alt="Next"
              class="w-5 h-5 brightness-0 invert"
            />
          </button>
        </div>

        <button
          phx-click="go_to_main"
          class="group relative self-center p-2
                text-cyan-600
                transition-all duration-300 ease-out
                hover:-translate-y-0.5
                active:translate-y-0
                active:scale-90
                focus:outline-none"
        >
          <span class="absolute inset-0 rounded-full
                  bg-cyan-400/0
                  scale-75
                  transition-all duration-300 ease-out
                  group-hover:scale-100
                  group-hover:bg-cyan-400/10
                  group-hover:shadow-[0_0_20px_rgba(34,211,238,0.25)]"></span>

          <img
            src="/images/home_flat.png"
            alt="Home"
            class="relative w-5 h-5 md:w-6 md:h-6 object-contain

                  brightness-0 saturate-100
                  [filter:invert(58%)_sepia(0%)_saturate(100%)_hue-rotate(345deg)_brightness(65%)_contrast(110%)]

                  transition-all duration-300 ease-[cubic-bezier(0.34,1.56,0.64,1)]

                  group-hover:scale-125
                  group-hover:-rotate-6
                  group-hover:-translate-y-0.5

                  group-hover:[filter:invert(75%)_sepia(90%)_saturate(1800%)_hue-rotate(150deg)_brightness(105%)_contrast(105%)]
                  group-hover:drop-shadow-[0_0_8px_rgba(34,211,238,0.8)]"
          />
        </button>
      </div>
    </div>

    <!-- ================= LEVEL GAMEPLAY COMPONENTS ================= -->
    <div
      :if={@screen == :level_000}
      class="absolute inset-0 z-20 flex items-center justify-center p-8 bg-black/60 backdrop-blur-sm"
    >
      <.live_component module={CosmicElixirWeb.Level000Component} id="level_0_tutorial" />
    </div>
    <div
      :if={@screen == :level_01}
      class="absolute inset-0 z-20 flex items-center justify-center p-8 bg-black/60 backdrop-blur-sm"
    >
      <.live_component
        module={CosmicElixirWeb.GameEngineComponent}
        id="level_1_terminal"
        level_module={CosmicElixir.Curriculum.Levels.L001_Station}
      />
    </div>

    <!-- ================= GLOBAL MUSIC PLAYER MODAL ================= -->
    <!-- Handles visibility using LiveView classes -->
    <div class={[
      "fixed inset-0 z-[100] bg-black/80 backdrop-blur-md flex flex-col items-center justify-center transition-all duration-300",
      if(@show_library?, do: "opacity-100 pointer-events-auto", else: "opacity-0 pointer-events-none")
    ]}>
      <button
        phx-click="toggle_library"
        class="absolute top-8 right-8 text-cyan-500 hover:text-white text-4xl"
      >&times;</button>
      <h2 class="text-3xl text-cyan-400 font-space font-bold uppercase tracking-widest mb-2 drop-shadow-[0_0_10px_rgba(34,211,238,0.5)]">
        Tracks
      </h2>

      <!-- The inner div handles Swiper and the Audio Player. phx-update="ignore" keeps music playing seamslessly across LV patches -->
      <div
        id="global-music-player"
        phx-hook="GlobalMusicPlayer"
        phx-update="ignore"
        class="w-full flex flex-col items-center"
      >
        <div class="w-full max-w-5xl">
          <div class="swiper py-12">
            <div class="swiper-wrapper">
              <%= for {track, index} <- Enum.with_index(@ambient_tracks) do %>
                <!--
                  We use the index as index data to tell JS which swiper slide to navigate to.
                  We use phx-click to update the server, which forces JS to update src.
                -->
                <div
                  class="swiper-slide"
                  phx-click="select_track"
                  phx-value-file={track.file}
                  data-index={index}
                >
                  <!-- Generic generated space art for covers based on name -->
                  <img
                    src={"https://api.dicebear.com/8.x/shapes/svg?seed=#{track.name}&backgroundColor=000000,0a0a0c,0891b2"}
                    alt={track.name}
                  />
                  <div class="track-overlay">
                    <span class="track-title">{track.name}</span>
                  </div>
                </div>
              <% end %>
            </div>
          </div>
        </div>

        <div class="music-player flex flex-col items-center bg-cyan-950/40 p-8 rounded-2xl border border-cyan-900/50 shadow-[0_0_30px_rgba(8,145,178,0.2)] w-96 mt-4">
          <h1 class="text-2xl font-bold text-white mb-1 text-center truncate w-full Orbitron">
            {@current_bg_track.name}
          </h1>
          <p class="text-cyan-400 text-sm mb-6 text-center truncate w-full font-code">
            Focus Ambience
          </p>

          <!-- The static container served by Endpoint -->
          <audio id="song" src={@current_bg_track.file} preload="metadata" autoplay></audio>

          <input type="range" value="0" id="progress" class="w-full mb-4" />

          <!-- NEW VOLUME SLIDER -->
          <div class="flex items-center w-full gap-3 mb-8 px-2">
            <i class="fa-solid fa-volume-down text-cyan-600 text-xs"></i>
            <input
              type="range"
              min="0"
              max="1"
              step="0.01"
              value="0.3"
              id="volume-slider"
              class="w-full"
            />
            <i class="fa-solid fa-volume-up text-cyan-500 text-xs"></i>
          </div>

          <div class="controls flex items-center justify-center gap-6">
            <button class="backward w-12 h-12 flex items-center justify-center rounded-full bg-cyan-900/30 text-cyan-400 hover:bg-cyan-500 hover:text-black transition-all border border-cyan-700/50 shadow-[0_0_15px_rgba(34,211,238,0.2)]"><i class="fa-solid fa-backward"></i></button>
            <button class="play-pause-btn w-16 h-16 flex items-center justify-center rounded-full bg-cyan-500 text-black hover:bg-cyan-400 hover:scale-105 transition-all shadow-[0_0_20px_rgba(34,211,238,0.5)]"><i
              class="fa-solid fa-play text-xl"
              id="controlIcon"
            ></i></button>
            <button class="forward w-12 h-12 flex items-center justify-center rounded-full bg-cyan-900/30 text-cyan-400 hover:bg-cyan-500 hover:text-black transition-all border border-cyan-700/50 shadow-[0_0_15px_rgba(34,211,238,0.2)]"><i class="fa-solid fa-forward"></i></button>
          </div>
        </div>
      </div>
    </div>

    <!--
      HIDDEN AUDIO ENGINE ELEMENT
      This remains in DOM and holds hook to handle global audio state pushed from server
    -->
    <div id="audio-engine" phx-hook="AudioEngine" class="hidden"></div>
    """
  end

  # --- Event Handlers (handle_event/3) ---

  def handle_event("toggle_mute", _, socket) do
    new_mute_state = !socket.assigns.is_muted
    # Send a small click sound immediate
    # Notify JS of mute change
    socket =
      socket
      |> assign(:is_muted, new_mute_state)
      |> push_event("play_sfx", %{file: @sfx_click})
      |> push_event("toggle_mute", %{is_muted: new_mute_state})

    {:noreply, socket}
  end

  def handle_event("go_to_levels", _, socket) do
    socket =
      socket
      |> assign(screen: :levels_menu, page: 1)
      |> push_event("play_sfx", %{file: @sfx_click})
      # JS hook should automatically play loaded BGM if not muted
      |> push_event("play_bgm", %{})

    {:noreply, socket}
  end

  def handle_event("go_to_main", _, socket) do
    socket =
      socket
      |> assign(:screen, :main_menu)
      |> push_event("play_sfx", %{file: @sfx_click})

    # |> push_event("pause_bgm", %{})

    {:noreply, socket}
  end

  def handle_event("toggle_library", _, socket) do
    {:noreply,
     assign(socket, show_library?: !socket.assigns.show_library?)
     |> push_event("play_sfx", %{file: @sfx_click})}
  end

  # Swiper Slide Click handler
  def handle_event("select_track", %{"file" => file}, socket) do
    # Find track details
    track = Enum.find(socket.assigns.ambient_tracks, &(&1.file == file))

    if track do
      # Small click feedback
      # Push update to JS immediately so it doesn't wait for loop
      socket =
        socket
        |> assign(current_bg_track: track)
        # |> push_event("play_sfx", %{file: @sfx_click})
        |> push_event("load_and_play_track", %{file: track.file})

      {:noreply, socket}
    else
      {:noreply, socket}
    end
  end

  def handle_event("next_page", _, socket) do
    socket =
      socket
      |> assign(:page, socket.assigns.page + 1)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  def handle_event("prev_page", _, socket) do
    socket =
      socket
      |> assign(:page, socket.assigns.page - 1)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  # Start Level 000
  def handle_event("start_level", %{"id" => "0"}, socket) do
    {:noreply, assign(socket, screen: :level_000) |> push_event("play_sfx", %{file: @sfx_click})}
  end

  # Intercepts the click on "Level 01" and opens the terminal
  def handle_event("start_level", %{"id" => "1"}, socket) do
    socket =
      socket
      |> assign(:screen, :level_01)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  # Catch-all for clicking Levels 2-9 before we build them
  def handle_event("start_level", _, socket) do
    {:noreply, socket}
  end

  # --- Info Handlers (handle_info/2) ---

  # Complete Level 000 -> Unlocks Level 1
  def handle_info({:level_complete, 0}, socket) do
    CosmicElixir.SaveState.unlock_level(1)
    save_data = CosmicElixir.SaveState.read_save()

    updated_levels =
      Enum.map(socket.assigns.levels, fn level ->
        Map.put(
          level,
          :status,
          if(level.id in save_data.unlocked_levels, do: :unlocked, else: :locked)
        )
      end)

    {:noreply, assign(socket, screen: :levels_menu, levels: updated_levels)}
  end

  # Catches the "Abort" message from the component
  def handle_info(:return_to_menu, socket) do
    socket =
      socket
      # Corrected comma separation between key and value
      |> assign(:screen, :levels_menu)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  # Catches the "SUCCESS" message from the component
  def handle_info({:level_complete, 1}, socket) do
    CosmicElixir.SaveState.unlock_level(2)
    save_data = CosmicElixir.SaveState.read_save()

    updated_levels =
      Enum.map(socket.assigns.levels, fn level ->
        status = if level.id in save_data.unlocked_levels, do: :unlocked, else: :locked
        Map.put(level, :status, status)
      end)

    socket =
      socket
      |> assign(screen: :levels_menu, levels: updated_levels)
      |> push_event("play_sfx", %{file: @sfx_click})

    {:noreply, socket}
  end

  # Catches the delayed compile message from Level 000 (Tutorial)
  def handle_info({:execute_compile_0, code}, socket) do
    send_update(CosmicElixirWeb.Level000Component, id: "level_0_tutorial", execute_compile: code)
    {:noreply, socket}
  end

  # Catches delayed compile/test messages forwarded by curriculum modules
  def handle_info({:execute_compile, code}, socket) do
    send_update(CosmicElixirWeb.GameEngineComponent,
      id: "level_1_terminal",
      execute_compile: code
    )

    {:noreply, socket}
  end

  def handle_info({:execute_test, vfs}, socket) do
    send_update(CosmicElixirWeb.GameEngineComponent, id: "level_1_terminal", execute_test: vfs)
    {:noreply, socket}
  end
end
