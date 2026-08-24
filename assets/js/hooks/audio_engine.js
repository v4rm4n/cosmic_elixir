// assets/js/hooks/audio_engine.js
const AudioEngine = {
  mounted() {
    this.sfxPool = Array.from({ length: 5 }, () => new Audio());
    this.sfxIndex = 0;
    this.bgm = document.getElementById("song");

    if (!this.bgm) return;

    this.handleEvent("play_sfx", ({ file }) => {
      if (this.bgm.muted) return;
      const sfx = this.sfxPool[this.sfxIndex];
      sfx.src = file;
      sfx.play().catch(e => console.log("SFX error:", e));
      this.sfxIndex = (this.sfxIndex + 1) % this.sfxPool.length;
    });

    this.handleEvent("play_bgm", () => {
      // 🚨 REMOVED: this.bgm.loop = true;
      if (!this.bgm.muted) {
        this.bgm.play().catch(e => console.log(e));
      }
    });

    this.handleEvent("pause_bgm", () => {
      this.bgm.pause();
    });

    this.handleEvent("toggle_mute", ({ is_muted }) => {
      this.bgm.muted = is_muted;
      if (is_muted) {
        this.bgm.pause();
      } else if(this.bgm.paused) {
        this.bgm.play().catch(e => console.log(e));
      }
    });
  }
};

export default AudioEngine;