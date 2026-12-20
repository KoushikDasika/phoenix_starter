import "phoenix_html";
import { Socket } from "phoenix";
import { LiveSocket } from "phoenix_live_view";
import { hooks as colocatedHooks } from "phoenix-colocated/sample_app";
import { getHooks } from "live_react";
import topbar from "topbar";
import islands from "@/index";
import "../css/app.css";

const csrfToken = document
  .querySelector("meta[name='csrf-token']")
  .getAttribute("content");

const liveSocket = new LiveSocket("/live", Socket, {
  longPollFallbackMs: 2500,
  params: { _csrf_token: csrfToken },
  hooks: { ...colocatedHooks, ...getHooks(islands) },
});

topbar.config({ barColors: { 0: "#29d" }, shadowColor: "rgba(0, 0, 0, .3)" });
window.addEventListener("phx:page-loading-start", () => topbar.show(300));
window.addEventListener("phx:page-loading-stop", () => topbar.hide());

liveSocket.connect();

// For the browser console: liveSocket.enableDebug(), enableLatencySim(1000)
window.liveSocket = liveSocket;

if (import.meta.env.DEV) {
  window.addEventListener("phx:live_reload:attached", ({ detail: reloader }) => {
    reloader.enableServerLogs();

    // Hold "c" and click to open the caller in your editor, "d" for the definition.
    let key = null;
    window.addEventListener("keydown", (event) => (key = event.key));
    window.addEventListener("keyup", () => (key = null));
    window.addEventListener(
      "click",
      (event) => {
        if (key !== "c" && key !== "d") return;
        event.preventDefault();
        event.stopImmediatePropagation();
        if (key === "c") reloader.openEditorAtCaller(event.target);
        else reloader.openEditorAtDef(event.target);
      },
      true,
    );
  });
}
