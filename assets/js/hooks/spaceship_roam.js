// assets/js/hooks/spaceship_roam.js

const SpaceshipRoam = {
  mounted() {
    // Start roaming immediately
    this.moveShip();
    
    // Pick a new random coordinate every 10 seconds.
    // Because the CSS transition is 20s, it will smoothly change direction mid-flight!
    this.interval = setInterval(() => this.moveShip(), 10000);
  },
  destroyed() {
    clearInterval(this.interval);
  },
  moveShip() {
    // X: between -30vw and 130vw (so it flies fully off-screen)
    const x = Math.floor(Math.random() * 160) - 30;
    
    // Y: between -30vh and 130vh
    const y = Math.floor(Math.random() * 160) - 30;
    
    // Rotation: gentle banking between -30deg and +30deg
    const rot = Math.floor(Math.random() * 60) - 30;
    
    // Scale: simulate flying closer or further away (0.6 to 1.6)
    const scale = (Math.random() * 1 + 0.6).toFixed(2);

    // Apply the inline styles. The CSS transition handles the smooth animation!
    this.el.style.transform = `translate(${x}vw, ${y}vh) rotate(${rot}deg) scale(${scale})`;
  }
};

export default SpaceshipRoam;