let noteElement;
function paly(base64midi) {
  let midiString = "data:audio/midi;base64," + base64midi;

  MIDIjs.player_callback = (event) => {
    let playingNotes = document.querySelectorAll("g.note.playing");
    for (let playingNote of playingNotes) {
      playingNote.classList.remove("playing");
    }

    Hightlighting.postMessage(event.time);

    // // Remove the attribute 'playing' of all notes previously playing
    // let playingNotes = document.querySelectorAll("g.note.playing");
    // for (let playingNote of playingNotes) {
    //   playingNote.classList.remove("playing");
    // }

    // // Get elements at a time in milliseconds (time from the player is in seconds)
    // let currentElements = tk.getElementsAtTime(event.time * 1000);

    // if (currentElements.page == 0) return;

    // if (currentElements.page != currentPage) {
    //   currentPage = currentElements.page;
    //   document.getElementById("notation").innerHTML =
    //     tk.renderToSVG(currentPage);
    // }
    // if (!currentElements.notes) return;

    // console.log(currentElements.notes);

    // // Get all notes playing and set the class
    // for (note of currentElements.notes) {
    //   let noteElement = document.getElementById(note);
    //   if (noteElement) noteElement.classList.add("playing");
    // }
  };
  MIDIjs.play(midiString);
}

async function run(svg) {
  document.getElementById("notation").innerHTML = svg;
}
