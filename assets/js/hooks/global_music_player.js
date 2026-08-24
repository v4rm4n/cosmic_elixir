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
    
    // NEW: Grab the h1 element so we can update the title manually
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

    // 2. Volume control
    song.volume = volumeSlider.value;
    volumeSlider.addEventListener("input", (e) => {
      song.volume = e.target.value;
    });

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
      
      // NEW: Grab the name from the slide overlay and update the DOM directly
      const trackName = activeSlide.querySelector('.track-title').innerText;
      if (titleElement) titleElement.innerText = trackName;

      // Push to LiveView to update the backend state and audio source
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