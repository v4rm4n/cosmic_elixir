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
          [ Return to Title Page ]
        </a>

      </div>
    </div>
    """
  end
end
