// Herdr's notifications as macOS banners. The main-banners layout names this
// mod as its "toast", so the app opens it for every notification: its own
// (an agent needs you, or finished while you weren't looking; updates; errors)
// and every mod's notify(). It draws the same corner note as the shipped
// toast mod and, while Herdr isn't the frontmost app, also posts a banner with
// terminal-notifier. Clicking the banner opens Herdr and runs the note's
// action (for an agent: go to it) with `herdr-app do`.
// Home Manager installs this file as mods/toast-macos/main.js and puts
// terminal-notifier's Nix store path into NOTIFIER: the app, started from the
// Dock, has no Nix PATH.

import { View, div, image } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { checking, closeOverlay, exec, home, props, run, theme } from "herdr";

const NOTIFIER = "terminal-notifier";
// The command line the app installs; a banner click runs it with no PATH.
const HERDR_APP = home() + "/.local/bin/herdr-app";
const APP_ID = "dev.herdr.app";

// $1 title, $2 message, $3 group, $4 the shell command a click runs (or "").
// Skip the banner while Herdr is in front: the corner note shows there.
const script = `
front=$(/usr/bin/lsappinfo info -only bundleid "$(/usr/bin/lsappinfo front)")
case $front in *'"${APP_ID}"'*) exit 0 ;; esac
if [ -n "$4" ]; then
  exec "$0" -title "$1" -message "$2" -group "$3" -activate ${APP_ID} -execute "$4"
fi
exec "$0" -title "$1" -message "$2" -group "$3" -activate ${APP_ID}`;

const quote = (s) => "'" + String(s).replace(/'/g, "'\\''") + "'";

function banner(p) {
  const title = p.body ? p.title ?? "Herdr" : "Herdr";
  const message = p.body || p.title || "";
  if (!message) return;
  const click = p.action?.name
    ? [HERDR_APP, "do", p.action.name, JSON.stringify(p.action.args ?? {})].map(quote).join(" ")
    : "";
  // One banner per title: a newer one with the same title replaces it.
  exec("/bin/sh", ["-c", script, NOTIFIER, title, message, "herdr:" + title, click]).catch(() => {});
}

const DOT = { error: "blocked", warning: "working", success: "done", info: "accent" };

export default class ToastMacos extends View {
  init(_props, _cx) {
    if (checking()) return;
    banner(props() ?? {});
  }

  // The shipped toast mod's render, unchanged.
  render(cx) {
    const t = theme();
    const p = props() ?? {};
    const login = /^([a-z0-9][a-z0-9_.-]{0,31}) needs login; run hc machine login \1$/.exec(p.body ?? "");
    const command = login ? `hc machine login ${login[1]}` : null;
    const text = (value) => p.fitHeight
      ? div().child(value)
      : div().truncate().child(typeof value === "string" ? value.split("\n", 1)[0] : value);
    return h_flex()
      .id("toast")
      .when(p.fitHeight, (el) => el.w_full().min_h(70).flex_none().py(12))
      .when(!p.fitHeight, (el) => el.size_full())
      .px(18)
      .gap(12)
      .items_center()
      .bg(t.popover)
      .cursor_pointer()
      .hover((s) => s.bg(t.hover))
      .on_click(() => {
        if (p.action?.name) run(p.action.name, p.action.args ?? {});
        closeOverlay(p.overlay);
      })
      .child(p.icon ? image(p.icon).w(18).h(18).flex_none() : div().size(8).rounded(4).flex_none().bg(t[DOT[p.level] ?? "accent"]))
      .child(
        v_flex()
          .flex_1()
          .overflow_hidden()
          .child(text(login ? `${login[1]} needs a login: run` : p.title ?? "").font_semibold().text_size(13).text_color(t.foreground))
          .when(!login && Boolean(p.body), (el) => el.child(text(p.body).text_size(12).text_color(t.muted)))
          .when(Boolean(login), (el) => el.child(h_flex().gap(8).items_center()
            .child(div().flex_1().min_w(0).truncate().tooltip(command).text_size(12).text_color(t.muted).child(command))
            .child(div().id("toast-login-copy").flex_none().px(6).py(3).rounded(4).bg(t.raised)
              .text_size(12).text_color(t.foreground).cursor_pointer().hover(s => s.bg(t.hover))
              .on_click((_e, cx) => { cx.stop_propagation(); cx.write_to_clipboard(command); this.copied = true; cx.notify(); })
              .child(this.copied ? "Copied" : "Copy")))),
      );
  }
}
