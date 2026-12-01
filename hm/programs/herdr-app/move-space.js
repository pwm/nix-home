// Moves the shown space one place up or down in the sidebar, within its
// machine. The app's space.move takes only a position and a key can't compute
// one, so alt-shift-up/down in keys.json open this mod as an overlay with
// mod.open; it moves the space and closes at once. A key command
// (<mod>.<command>) would need a copy that is always shown in the layout.
// Home Manager installs this file twice, as move-space-up and move-space-down;
// the down copy gets `const step = 1;`.
import { View, div } from "gpui-kit";
import { checking, closeOverlay, props, run, spaces } from "herdr";

const step = -1;

export default class MoveSpace extends View {
  init(_props, _cx) {
    if (checking()) return;
    const all = spaces();
    const index = all.findIndex((space) => space.active);
    const other = index + step;
    // Each machine keeps its own order, so stop at the edge of its group.
    if (index >= 0 && other >= 0 && other < all.length && all[other].machine === all[index].machine) {
      run("space.move", { id: all[index].id, index: other + 1 });
    }
    closeOverlay(props().overlay);
  }

  render() {
    return div();
  }
}
