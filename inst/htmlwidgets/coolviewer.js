HTMLWidgets.widget({
  name: "coolviewer",
  type: "output",

  factory: function(el, width, height){
    var viewer;

    return {
        renderValue: function(x) { // set x is config
          console.log(x);
          // Destroy previous instance if re-rendering (e.g. Shiny reactivity)
          if (viewer) {
            viewer = null;
            el.innerHTML = "";
          }

          // Triage block — remove once fixed
          if (typeof ReactDOM === "undefined") {
            console.error("ReactDOM missing");
            return;
          }
          if (typeof ReactDOM.render !== "function") {
            console.error("ReactDOM.render missing — wrong React version?");
            return;
          }
          if (!document.contains(el)) {
            console.error("el not in DOM yet");
            return;
          }
          if (el.offsetWidth === 0) {
            console.warn("el has zero width");
          }

          hglib.viewer(
            el, x.viewconf, { bounded: true}
          ).then(hgApi=>{
            viewer = hgApi;
          });
        },

        resize: function(width, height){
          if (!viewer) return;
          console.log(viewer);
          viewer.reload();
        }
      };
  }
})
