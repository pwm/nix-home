// Grows or shrinks the focused pane on every side that has a neighbour, as
// Alt+= and Alt+- do in Rodeo. The app's pane.resize moves one border and a
// mod gets no pane positions, so this runs Rodeo's rodeo-resize on the space's
// machine: it changes the split sizes in that machine's Core layout, and the
// window follows. Like move-space.js, a key opens this mod with mod.open and
// it closes at once; the started program keeps running. Home Manager installs
// it twice, as pane-grow and pane-shrink; the shrink copy gets
// `const mode = "shrink";`.
import { View, div } from "gpui-kit";
import { checking, closeOverlay, exec, focused, props, spaces } from "herdr";

const mode = "grow";

// rodeo-resize reads Rodeo's focus variables. Pass the ids as arguments, not
// in the script text.
const script =
  'HERDR_ACTIVE_WORKSPACE_ID="$1" HERDR_ACTIVE_TAB_ID="$2" HERDR_ACTIVE_PANE_ID="$3" ' +
  'exec "$HOME/.nix-profile/bin/rodeo-resize" "$4"';

export default class ResizePane extends View {
  init(_props, _cx) {
    if (checking()) return;
    const now = focused();
    const space = spaces().find((s) => s.id === now?.space);
    if (now?.pane && space) {
      // Ids of another machine's spaces carry a "machine/" prefix here, not in its Core.
      const prefix = space.machine ? space.machine + "/" : "";
      const local = (id) => (id.startsWith(prefix) ? id.slice(prefix.length) : id);
      exec("/bin/sh", ["-c", script, "sh", local(now.space), local(now.tab), local(now.pane), mode], {
        on: space.machine,
      }).catch(() => {});
    }
    closeOverlay(props().overlay);
  }

  render() {
    return div();
  }
}
