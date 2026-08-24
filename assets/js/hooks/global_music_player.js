// assets/js/hooks/global_music_player.js

const GlobalMusicPlayer = {
  mounted() {
    const progress = this.el.querySelector("#progress");
    const song = this.el.querySelector("#song");
    const controlIcon = this.el.querySelector("#controlIcon");
    const playPauseButton = this.el.querySelector(".play-pause-btn");
    const nextButton = this.el.querySelector(".forward");
    const prevButton = this.el.querySelector(".backward");

    // Initialize Swiper using the global variable from the browser
    // This is the variable created by the <script> tag in root.html.heex
    this.swiper = new window.Swiper(this.el.querySelector('.swiper'), {
      effect: "coverflow",
      grabCursor: true,
      centeredSlides: true,
      loop: false, // Easier to manage LV integration
      slidesPerView: "auto",
      spaceBetween: 40,
      coverflowEffect: { rotate: 25, stretch: 0, depth: 50, modifier: 1, slideShadows: false },
    });

    // ... (All other code from Turn 7, Step 2 remains the same) ...

    // Swiper slideClick handled by Server
    this.swiper.on('click', (swiper) => {
       // inform server of click immediately
       this.el.querySelector(".swiper-slide-active").click();
    });

    // Setup initial audio metadata logic
    song.onloadedmetadata = () => {
      progress.max = song.duration;
      progress.value = song.currentTime;
    };

    // Keep progress bar in sync
    if (song.play) {
      setInterval(() => {
        progress.value = song.currentTime;
      }, 500);
    }

    progress.oninput = () => {
      song.currentTime = progress.value;
    };

    // Play/Pause handling
    const playPause = () => {
      if (song.paused) {
        song.play().catch(e => console.log(e));
        controlIcon.classList.add("fa-pause");
        controlIcon.classList.remove("fa-play");
      } else {
        song.pause();
        controlIcon.classList.add("fa-play");
        controlIcon.classList.remove("fa-pause");
      }
    };

    playPauseButton.addEventListener("click", playPause);

    // Auto-advance on ended
    song.addEventListener("ended", () => {
       nextButton.click();
    });

    // Swiper navigation sync
    this.handleEvent("load_and_play_track", ({file}) => {
       song.src = file;
       song.play().catch(e => console.log(e));
       controlIcon.classList.add("fa-pause");
       controlIcon.classList.remove("fa-play");
    });

    // Hook up vanilla buttons to swiper + play logic
    nextButton.addEventListener("click", () => {
       this.swiper.slideNext();
       // LV updates current_bg_track, which updates src. Wait for patche, then auto play.
       setTimeout(() => playPauseButton.click(), 400);
    });

    prevButton.addEventListener("click", () => {
       this.swiper.slidePrev();
       setTimeout(() => playPauseButton.click(), 400);
    });

  }
};

export default GlobalMusicPlayer;