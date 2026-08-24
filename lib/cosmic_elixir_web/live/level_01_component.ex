defmodule CosmicElixirWeb.Level01Component do
  use CosmicElixirWeb, :live_component

  # mount/1 runs when this specific component loads
  def mount(socket) do
    {:ok, assign(socket, puzzle_status: :typing, logs: ["> KERNEL OFFLINE", "> AWAITING ELIXIR OVERRIDE..."])}
  end

  def render(assigns) do
    ~H"""
    <div class="w-full max-w-5xl h-[80vh] flex border border-cyan-900/50 bg-black/90 shadow-[0_0_30px_rgba(8,145,178,0.2)] font-mono text-sm pointer-events-auto">
      
      <!-- LEFT SIDE: The Code Editor -->
      <div class="w-1/2 border-r border-cyan-900/50 p-6 flex flex-col">
        <h3 class="text-cyan-500 mb-6 uppercase tracking-widest border-b border-cyan-900/50 pb-2">
          // SYS.BOOT_SEQUENCE.exs
        </h3>
        
        <div class="flex-grow space-y-4 text-gray-300 text-lg">
          <p><span class="text-pink-500">defmodule</span> <span class="text-yellow-200">Station</span> <span class="text-pink-500">do</span></p>
          
          <div class="pl-8 space-y-4">
            <p><span class="text-pink-500">def</span> <span class="text-blue-300">boot</span>(name) <span class="text-pink-500">do</span></p>
            
            <!-- The interactive "fill in the blank" part -->
            <div class="pl-8 flex items-center gap-2">
              <span class="text-green-400">"Station </span>
              <button phx-click="inject_code" phx-target={@myself} class="bg-cyan-900/30 border border-cyan-500/50 px-2 hover:bg-cyan-500/20 text-cyan-300 transition-colors">
                [ INJECT INTERPOLATION ]
              </button>
              <span class="text-green-400"> is online."</span>
            </div>

            <p><span class="text-pink-500">end</span></p>
          </div>
          
          <p><span class="text-pink-500">end</span></p>
        </div>

        <button phx-click="compile_code" phx-target={@myself} class="w-full py-4 border-2 border-cyan-700 text-cyan-500 hover:bg-cyan-900 hover:text-white transition-colors uppercase tracking-widest font-bold mt-4">
          Compile & Execute
        </button>
      </div>

      <!-- RIGHT SIDE: The Terminal Output -->
      <div class="w-1/2 p-6 bg-[#050505] flex flex-col">
        <h3 class="text-gray-500 mb-6 uppercase tracking-widest border-b border-gray-800 pb-2">
          Terminal Output
        </h3>
        
        <div class="flex-grow space-y-2 font-mono text-green-500/80">
          <%= for log <- @logs do %>
            <p class="animate-pulse"><%= log %></p>
          <% end %>
        </div>

        <button phx-click="abort" phx-target={@myself} class="text-red-900 hover:text-red-500 self-start text-xs uppercase tracking-widest transition-colors mt-4">
          [ Abort Sequence ]
        </button>
      </div>
    </div>
    """
  end

  # handle_event/3 inside a component receives the event routed via `phx-target={@myself}`
  def handle_event("inject_code", _, socket) do
    {:noreply, update(socket, :logs, fn logs -> logs ++ ["> SYNTAX INJECTED: \#{name}"] end)}
  end

  def handle_event("compile_code", _, socket) do
    {:noreply, update(socket, :logs, fn logs -> logs ++ ["> COMPILING...", "> ERROR: Syntax incomplete."] end)}
  end

  def handle_event("abort", _, socket) do
    # This sends a message back to the parent `menu_live.ex` to change the screen
    send(self(), :return_to_menu)
    {:noreply, socket}
  end
end