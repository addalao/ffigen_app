const initePromis = new Promise((r, j) => {
  document.addEventListener("DOMContentLoaded", (event) => {
    verovio.module.onRuntimeInitialized = () => {
      let tk = new verovio.toolkit();
      r(tk);
    };
  });
});

let currentPage = 1;

function paly(tk) {
  let base64midi = tk.renderToMIDI();

  let midiString = "data:audio/midi;base64," + base64midi;
  MIDIjs.player_callback = (event) => {
    // Remove the attribute 'playing' of all notes previously playing
    let playingNotes = document.querySelectorAll("g.note.playing");
    for (let playingNote of playingNotes) {
      playingNote.classList.remove("playing");
    }

    // Get elements at a time in milliseconds (time from the player is in seconds)
    let currentElements = tk.getElementsAtTime(event.time * 1000);

    if (currentElements.page == 0) return;

    if (currentElements.page != currentPage) {
      currentPage = currentElements.page;
      document.getElementById("notation").innerHTML =
        tk.renderToSVG(currentPage);
    }
    if (!currentElements.notes) return;

    // Get all notes playing and set the class
    for (note of currentElements.notes) {
      let noteElement = document.getElementById(note);
      if (noteElement) noteElement.classList.add("playing");
    }
  };
  const rs = MIDIjs.play(midiString);
  console.log(rs);
}

async function run() {
  const tk = await initePromis;
  const fileRs = await fetch("./Schubert_Lindenbaum.mei");
  //   const fileRs = await fetch("./test.musicxml");
  const textRs = await fileRs.text();
  const svg = tk.renderData(textRs, {
    scale: 30,
    // landscape: true,
    // adjustPageWidth: true,
  });

  document.getElementById("notation").innerHTML = svg;
  document.getElementById("palyingBtn").addEventListener("click", () => {
    paly(tk);
  });
}
run();
