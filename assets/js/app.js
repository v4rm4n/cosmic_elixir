// Include phoenix_html to handle method=PUT/DELETE in forms and buttons.
import "phoenix_html"
// Establish Phoenix Socket and LiveView configuration.
import {Socket} from "phoenix"
import {LiveSocket} from "phoenix_live_view"
import {hooks as colocatedHooks} from "phoenix-colocated/cosmic_elixir"
import topbar from "../vendor/topbar"

// =========================================================================
// CUSTOM JS HOOKS FOR GAME UI
// =========================================================================
let Hooks = {}

Hooks.CosmicBackground = {
  mounted() {
    let myCanvas = this.el; 
    let myContext = myCanvas.getContext('2d');

    myCanvas.width = window.innerWidth;
    myCanvas.height = window.innerHeight;

    let w = myCanvas.width;
    let h = myCanvas.height;

    let space = '#000';
    let target = 75;
    let maxRadius = 50;
    let speed = 1;
    let up = 1;
    let down = 0.5;
    let mouse = { x: undefined, y: undefined };
    let bSize = { s: 1, b: 3 };

    let colorArray = ["#D966C6", "#4D3273", "#221E40", "#D5E5F2"];

    window.addEventListener('mousemove', event => {
      mouse.x = event.x;
      mouse.y = event.y;
    });

    window.addEventListener('resize', () => {
      myCanvas.width = window.innerWidth;
      myCanvas.height = window.innerHeight;
      w = myCanvas.width;
      h = myCanvas.height;
      init();
    });

    function coutBallFunction(w, h, sizeB, sizeS, ar) {
      let aw = w * h;
      let av = (sizeB + sizeS) / 2;
      let ac = (av ** 2) * Math.PI;
      return Math.trunc((aw / ac) / ar);
    }

    function Circle(x, y, dx, dy, radius) {
      this.x = x;
      this.y = y;
      this.dx = dx;
      this.dy = dy;
      this.radius = radius;
      this.minRadius = radius;
      this.color = colorArray[Math.floor(Math.random() * colorArray.length)];
      let myVoid = this.radius * 8;

      this.draw = () => {
        myContext.beginPath();
        myContext.arc(this.x, this.y, this.radius, 0, Math.PI * 2);
        myContext.fillStyle = this.color;
        myContext.fill();
      }

      this.update = () => {
        if (this.x + this.radius > w + myVoid || this.x - this.radius < 0 - myVoid) this.dx = -this.dx;
        if (this.y + this.radius > h + myVoid || this.y - this.radius < 0 - myVoid) this.dy = -this.dy;

        this.x += this.dx;
        this.y += this.dy;

        if ((mouse.x - this.x < target) && (mouse.x - this.x > -target) && (mouse.y - this.y < target) && (mouse.y - this.y > -target)) {
          if (this.radius < maxRadius) {
            this.radius += up;
          }
        } else if (this.radius > this.minRadius) {
          this.radius -= down;
        }
        this.draw();
      }
    }

    let circleArray = [];
    let animationId;

    function init() {
      circleArray = [];
      let coutBall = coutBallFunction(w, h, bSize.b, bSize.s, 150);
      for (let i = 0; i < coutBall; i++) {
        let radius = Math.random() * bSize.b + bSize.s,
          x = Math.random() * (w - (radius * 2)) + radius,
          y = Math.random() * (h - (radius * 2)) + radius,
          dx = (Math.random() - 0.5) * speed,
          dy = (Math.random() - 0.5) * speed;

        circleArray.push(new Circle(x, y, dx, dy, radius));
      }
    }

    const animate = () => {
      myContext.fillStyle = space;
      myContext.fillRect(0, 0, w, h);
      for (let i = 0; i < circleArray.length; i++) {
        circleArray[i].update();
      }
      animationId = requestAnimationFrame(animate);
    }

    init();
    animate();

    this.destroyed = () => {
      cancelAnimationFrame(animationId);
    };
  }
}

Hooks.AudioEngine = {
  mounted() {
    this.bgm = this.el.querySelector('#bgm');
    this.sfx = this.el.querySelector('#sfx');
    this.bgm.volume = 0.4;
    this.sfx.volume = 0.8;

    // We no longer try to play on mount because the title screen should be silent!

    this.handleEvent("play_sfx", ({ file }) => {
      this.sfx.src = file;
      this.sfx.play();
    });

    this.handleEvent("play_bgm", () => {
      if (this.el.dataset.muted !== "true") {
        this.bgm.play().catch(e => console.log(e));
      }
    });

    this.handleEvent("pause_bgm", () => {
      this.bgm.pause();
    });

    this.handleEvent("toggle_mute", ({ is_muted, play_now }) => {
      this.el.dataset.muted = is_muted;
      if (is_muted) {
        this.bgm.pause();
      } else if (play_now) {
        this.bgm.play().catch(e => console.log(e));
      }
    });
  }
}

// --- True Syntax Highlighting with Monaco ---
Hooks.MonacoEditor = {
  mounted() {
    const container = this.el;
    const hiddenInput = document.getElementById(this.el.dataset.inputId);

    if (window.require) {
      require.config({ paths: { 'vs': 'https://cdnjs.cloudflare.com/ajax/libs/monaco-editor/0.44.0/min/vs' }});
      require(['vs/editor/editor.main'], () => {
        
        // 1. Safety check: destroy any existing editor in this container
        if (this.editor) this.editor.dispose();
        container.innerHTML = ""; 

        this.editor = monaco.editor.create(container, {
          value: hiddenInput.value,
          language: 'elixir',
          theme: 'vs-dark',
          fontFamily: "'JetBrains Mono', monospace",
          fontSize: 14,
          minimap: { enabled: false },
          automaticLayout: true,
          scrollBeyondLastLine: false,
          padding: { top: 16 }
        });

        // Sync Monaco text back to the hidden input
        this.editor.onDidChangeModelContent(() => {
          hiddenInput.value = this.editor.getValue();
          // Tell LiveView the form changed so it auto-saves to the Virtual File System!
          hiddenInput.dispatchEvent(new Event('input', {bubbles: true}));
        });
      });
    }
  },
  destroyed() {
    // 2. THE FIX: When LiveView tears down the element, kill the ghost editor!
    if (this.editor) {
      this.editor.dispose();
    }
  }
}

// --- IEx Terminal Hook (Auto-scroll & Command History) ---
Hooks.IexTerminal = {
  mounted() {
    this.history = [];
    this.historyIndex = -1;
    this.container = document.getElementById("iex-output");
    this.scrollToBottom();

    this.el.addEventListener('keydown', e => {
      if (e.key === 'Enter' && this.el.value.trim() !== "") {
        this.history.unshift(this.el.value);
        this.historyIndex = -1;
      } else if (e.key === 'ArrowUp') {
        e.preventDefault();
        if (this.historyIndex < this.history.length - 1) {
          this.historyIndex++;
          this.el.value = this.history[this.historyIndex];
        }
      } else if (e.key === 'ArrowDown') {
        e.preventDefault();
        if (this.historyIndex > 0) {
          this.historyIndex--;
          this.el.value = this.history[this.historyIndex];
        } else if (this.historyIndex === 0) {
          this.historyIndex = -1;
          this.el.value = "";
        }
      }
    });
  },
  updated() {
    this.scrollToBottom();
  },
  scrollToBottom() {
    if (this.container) {
      this.container.scrollTop = this.container.scrollHeight;
    }
  }
}

Hooks.StationLog = {
  mounted() {
    this.audio = this.el.querySelector("audio");
    this.playBtn = this.el.querySelector("#log-play");
    this.seeker = this.el.querySelector("#log-seeker");
    this.volume = this.el.querySelector("#log-volume");
    this.speed = this.el.querySelector("#log-speed");
    this.timeDisplay = this.el.querySelector("#log-time");

    this.playBtn.addEventListener("click", () => {
      if (this.audio.paused) {
        this.audio.play();
        this.playBtn.innerText = "⏸";
        this.playBtn.classList.add("text-cyan-400");
      } else {
        this.audio.pause();
        this.playBtn.innerText = "▶";
        this.playBtn.classList.remove("text-cyan-400");
      }
    });

    // --- NEW: Reset everything when the audio finishes playing ---
    this.audio.addEventListener("ended", () => {
      this.playBtn.innerText = "▶";
      this.playBtn.classList.remove("text-cyan-400");
      this.audio.currentTime = 0; // Reset track to beginning
      this.seeker.value = 0;      // Reset visual seeker bar
    });
    // -------------------------------------------------------------

    this.audio.addEventListener("timeupdate", () => {
      if (!isNaN(this.audio.duration)) {
        this.seeker.value = (this.audio.currentTime / this.audio.duration) * 100;
        let mins = Math.floor(this.audio.currentTime / 60);
        let secs = Math.floor(this.audio.currentTime % 60).toString().padStart(2, '0');
        this.timeDisplay.innerText = `${mins}:${secs}`;
      }
    });

    this.seeker.addEventListener("input", (e) => {
      this.audio.currentTime = (e.target.value / 100) * this.audio.duration;
    });

    this.volume.addEventListener("input", (e) => {
      this.audio.volume = e.target.value;
    });

    this.speed.addEventListener("change", (e) => {
      this.audio.playbackRate = e.target.value;
    });
  }
}

// Add this right below your MonacoEditor and IexTerminal hooks!
Hooks.PanelResizer = {
  mounted() {
    this.isResizing = false;
    this.targetPane = document.getElementById(this.el.dataset.target);
    this.direction = this.el.dataset.direction;

    this.onMouseMove = (e) => {
      if (!this.isResizing) return;
      let dx = e.clientX - this.startX;
      
      // If we are dragging Resizer 1 (Left), we expand Explorer.
      // If we are dragging Resizer 2 (Right), we expand IEx.
      let newWidth = this.direction === "left" 
        ? this.startWidth + dx 
        : this.startWidth - dx;

      // Prevent panels from being crushed entirely
      if (newWidth < 150) newWidth = 150;
      if (newWidth > window.innerWidth * 0.6) newWidth = window.innerWidth * 0.6;

      this.targetPane.style.width = `${newWidth}px`;
      this.targetPane.style.flex = `0 0 ${newWidth}px`; // Lock the flex width
      
      // Force Monaco Editor to snap to the new layout immediately
      window.dispatchEvent(new Event('resize')); 
    };

    this.onMouseUp = () => {
      if (this.isResizing) {
        this.isResizing = false;
        document.body.style.cursor = '';
        document.body.style.userSelect = '';
        document.removeEventListener('mousemove', this.onMouseMove);
        document.removeEventListener('mouseup', this.onMouseUp);
      }
    };

    this.el.addEventListener('mousedown', (e) => {
      this.isResizing = true;
      this.startX = e.clientX;
      this.startWidth = this.targetPane.getBoundingClientRect().width;
      
      document.body.style.cursor = 'col-resize';
      document.body.style.userSelect = 'none';
      
      document.addEventListener('mousemove', this.onMouseMove);
      document.addEventListener('mouseup', this.onMouseUp);
    });
  }
}
// =========================================================================

const csrfToken = document.querySelector("meta[name='csrf-token']").getAttribute("content")

// MERGE OUR CUSTOM HOOKS WITH COLOCATED HOOKS HERE:
const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: {_csrf_token: csrfToken},
  hooks: {...colocatedHooks, ...Hooks},
})

// Show progress bar on live navigation and form submits
topbar.config({barColors: {0: "#29d"}, shadowColor: "rgba(0, 0, 0, .3)"})
window.addEventListener("phx:page-loading-start", _info => topbar.show(300))
window.addEventListener("phx:page-loading-stop", _info => topbar.hide())

// connect if there are any LiveViews on the page
liveSocket.connect()
window.liveSocket = liveSocket

if (process.env.NODE_ENV === "development") {
  window.addEventListener("phx:live_reload:attached", ({detail: reloader}) => {
    reloader.enableServerLogs()

    let keyDown
    window.addEventListener("keydown", e => keyDown = e.key)
    window.addEventListener("keyup", _e => keyDown = null)
    window.addEventListener("click", e => {
      if(keyDown === "c"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtCaller(e.target)
      } else if(keyDown === "d"){
        e.preventDefault()
        e.stopImmediatePropagation()
        reloader.openEditorAtDef(e.target)
      }
    }, true)

    window.liveReloader = reloader
  })
}