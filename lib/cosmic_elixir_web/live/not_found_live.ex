defmodule CosmicElixirWeb.NotFoundLive do
  use CosmicElixirWeb, :live_view

  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <style>
      @import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@400;700;900&display=swap');
      .font-space { font-family: 'Orbitron', sans-serif; }
    </style>

    <!-- Same particle background! -->
    <canvas id="cosmic-canvas-404" phx-hook="CosmicBackground" phx-update="ignore" class="absolute top-0 left-0 w-full h-full"></canvas>

    <div class="absolute inset-0 z-10 flex items-center justify-center text-white pointer-events-none selection:bg-red-900">

      <!-- Translucent Error Card -->
      <div class="bg-black/1 border border-red-900/50 shadow-[0_0_10px_rgba(120,38,38,0.2)] backdrop-blur-md p-16 text-center pointer-events-auto flex flex-col items-center">

        <h1 class="text-8xl font-space font-black text-red-500 tracking-widest drop-shadow-[0_0_15px_rgba(220,38,38,0.8)] mb-2">
          404
        </h1>

        <p class="font-mono text-red-400 text-lg tracking-widest uppercase mb-12 animate-pulse">
          NOT_FOUND
        </p>

        <a href="/" class="font-space text-cyan-600 hover:text-cyan-300 transition-colors tracking-widest uppercase text-sm border-b border-transparent hover:border-cyan-300 pb-1">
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
        </a>

      </div>
    </div>
    """
  end
end
