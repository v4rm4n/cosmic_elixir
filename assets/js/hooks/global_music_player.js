// assets/js/hooks/global_music_player.js

const GlobalMusicPlayer = {
  mounted() {
    const progress = this.el.querySelector("#progress");
    const volumeSlider = this.el.querySelector("#volume-slider"); 
    const song = this.el.querySelector("#song");
    const controlIcon = this.el.querySelector("#controlIcon");
    const playPauseButton = this.el.querySelector(".play-pause-btn");
    const nextButton = this.el.querySelector(".forward");
    const prevButton = this.el.querySelector(".backward");
    
    const titleElement = this.el.querySelector("h1"); 

    // 1. Initialize Swiper
    this.swiper = new window.Swiper(this.el.querySelector('.swiper'), {
      effect: "coverflow",
      grabCursor: true,
      centeredSlides: true,
      loop: false, 
      slidesPerView: "auto",
      spaceBetween: 40,
      coverflowEffect: { rotate: 25, stretch: 0, depth: 50, modifier: 1, slideShadows: false },
    });

    // 2. Volume control (Starts at 30%)
    song.volume = volumeSlider.value;
    volumeSlider.addEventListener("input", (e) => {
      song.volume = e.target.value;
    });

    // ==========================================
    // THE AUTOPLAY BROWSER BYPASS
    // ==========================================
    
    // Function to run on the very first user click
    const unlockAudio = () => {
      if (song.paused) {
        song.play().then(() => {
          controlIcon.classList.add("fa-pause");
          controlIcon.classList.remove("fa-play");
        }).catch(e => console.log("Audio playback failed:", e));
      }
      // Remove the listener so it only fires once
      document.removeEventListener("click", unlockAudio);
    };

    // First, attempt to play immediately (works if page was refreshed)
    const playPromise = song.play();
    if (playPromise !== undefined) {
      playPromise.then(() => {
        controlIcon.classList.add("fa-pause");
        controlIcon.classList.remove("fa-play");
      }).catch(() => {
        // If the browser blocked it, wait for the user's first click anywhere on the page!
        console.log("Browser blocked autoplay. Waiting for user to click the screen...");
        document.addEventListener("click", unlockAudio);
      });
    }
    // ==========================================

    // 3. Metadata & Progress
    song.onloadedmetadata = () => {
      progress.max = song.duration;
      progress.value = song.currentTime;
    };

    setInterval(() => {
      if (!song.paused && !song.ended) {
        progress.value = song.currentTime;
      }
    }, 500);

    progress.oninput = () => {
      song.currentTime = progress.value;
    };

    // 4. Play/Pause handling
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

    // 5. Track Wrapping Logic
    const goNext = () => {
      if (this.swiper.isEnd) {
        this.swiper.slideTo(0);
      } else {
        this.swiper.slideNext();
      }
    };

    const goPrev = () => {
      if (this.swiper.isBeginning) {
        this.swiper.slideTo(this.swiper.slides.length - 1);
      } else {
        this.swiper.slidePrev();
      }
    };

    nextButton.addEventListener("click", goNext);
    prevButton.addEventListener("click", goPrev);

    // 6. Advance automatically when a track finishes naturally
    song.loop = false;
    song.addEventListener("ended", goNext);

    // 7. Tell LiveView when Swiper moves AND update the Title text!
    this.swiper.on('slideChange', () => {
      const activeSlide = this.swiper.slides[this.swiper.activeIndex];
      const file = activeSlide.getAttribute('phx-value-file');
      
      const trackName = activeSlide.querySelector('.track-title').innerText;
      if (titleElement) titleElement.innerText = trackName;

      this.pushEvent("select_track", { file: file });
    });

    // 8. Listen to LiveView pushing new track files
    this.handleEvent("load_and_play_track", ({file}) => {
       song.src = file;
       song.play().catch(e => console.log(e));
       controlIcon.classList.add("fa-pause");
       controlIcon.classList.remove("fa-play");
    });
  }
};

export default GlobalMusicPlayer;