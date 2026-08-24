// assets/js/hooks/audio_engine.js

const AudioEngine = {
  mounted() {
    // 1. Setup Audio Objects
    // SFX uses a pool to allow overlapping sounds (rapid clicks)
    this.sfxPool = Array.from({ length: 5 }, () => new Audio());
    this.sfxIndex = 0;

    // Use a reference to the main song element in the player
    // to allow unified control, even if AudioEngine is mounted elsewhere
    this.bgm = document.getElementById("song");

    if (!this.bgm) {
      console.error("AudioEngine: Could not find <audio id='song'> element.");
      return;
    }

    // 2. Initial State from DOM container
    // We assume mute state is handled by the initial 'muted' attribute on <div>
    // based on phx-hook container, but we get updates via handleEvent below.

    // 3. Listen for Server Events pushed via push_event/3

    // Handle immediate Sound Effects
    this.handleEvent("play_sfx", ({ file }) => {
      if (this.bgm.muted) return; // Don't play SFX if muted globals

      const sfx = this.sfxPool[this.sfxIndex];
      sfx.src = file;
      sfx.play().catch(e => console.log("AudioEngine SFX error:", e));

      this.sfxIndex = (this.sfxIndex + 1) % this.sfxPool.length;
    });

    // Control background music playback based on game state
    this.handleEvent("play_bgm", () => {
      // Auto loop BGM
      this.bgm.loop = true;
      if (!this.bgm.muted) {
        this.bgm.play().catch(e => {
            // Browsers block autoplay often until interaction.
            // go_to_levels is an interaction, so this should work.
            console.log("AudioEngine BGM play blocked until interaction:", e)
        });
      }
    });

    this.handleEvent("pause_bgm", () => {
      this.bgm.pause();
    });

    // Handle global Mute change
    this.handleEvent("toggle_mute", ({ is_muted }) => {
      this.bgm.muted = is_muted;
      if (is_muted) {
        this.bgm.pause();
      } else {
        // If main menu, don't auto play BGM.
        // We know we are in MainMenu if BGM is loop=false (unset by pause_bgm)
        if(this.bgm.loop) {
          this.bgm.play().catch(e => console.log("AudioEngine unmute play error:", e));
        }
      }
    });
  }
};

export default AudioEngine;