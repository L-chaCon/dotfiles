// navigator: vim-tmux-navigator for Herdr.
// Ctrl-h/j/k/l (keys.json: navigator.left/down/up/right): when the focused pane runs nvim,
// the key goes to nvim, which moves between its windows and, at its edge, runs
// `herdr-app do pane.go` (home/.config/nvim/lua/herdr.lua). Anywhere else: pane.go here.
// It sits in a 0px block of layouts/mine.json ("navigator") because key commands only
// reach mod copies that are shown.
// navigator.prefix: Ctrl-B for the program, from the prefix mod (Ctrl-B Ctrl-B, or Ctrl-B over
// a tmux client). A tmux client is put in its prefix table directly (switch-client -T prefix).
//
// Keys go to nvim over its RPC socket (nvim_input: handled exactly like a typed key), not
// with `hc keys`: herdr-core treats hc input as an agent's and holds it while the person has
// an unfinished draft in that terminal (60 s draft_wait, ~3 s quiet pause), so Ctrl-h after
// typing in nvim stalled for seconds. Other programs still get `hc keys` (and that hold).
import { View, div } from "gpui-kit";
import { focused, panes, terminals, hc, exec, home, run, nextCommand, checking } from "herdr";

const KEY = { left: "h", down: "j", up: "k", right: "l" };

const runsNvim = (terminal) => panes().find((p) => p.terminal === terminal)?.program?.key === "nvim";

// herdr.lua listens here (nvim's default stdpath("state")); only the outermost nvim does.
const nvimSock = (terminal) => `${home()}/.local/state/nvim/herdr/${terminal.split("/").pop()}.sock`;

// The -L/-S socket options from the tmux client's own command line.
function tmuxSocket(argv) {
  const out = [];
  for (let i = 1; i < argv.length; i++) {
    if ((argv[i] === "-L" || argv[i] === "-S") && argv[i + 1]) out.push(argv[i], argv[++i]);
    else if (/^-[LS]./.test(argv[i])) out.push(argv[i]);
  }
  return out;
}

async function tmuxPrefix(terminal) {
  if (terminal.includes("/")) return false; // a tmux on another machine: its server isn't here
  const t = terminals().find((x) => x.address === terminal);
  const fg = t?.foreground;
  if (!fg?.pid || !/^tmux/i.test(fg.name ?? "")) return false;
  const sock = tmuxSocket(fg.argv ?? []);
  const r = await exec("tmux", [...sock, "list-clients", "-F", "#{client_pid} #{client_tty}"], { timeout: 2000 }).catch(() => null);
  const tty = r?.code === 0 && r.stdout.split("\n").map((l) => l.split(" ")).find(([pid]) => Number(pid) === fg.pid)?.[1];
  if (!tty) return false;
  const s = await exec("tmux", [...sock, "switch-client", "-c", tty, "-T", "prefix"], { timeout: 2000 }).catch(() => null);
  return s?.code === 0;
}

async function press(terminal, key) {
  if (key === "b" && (await tmuxPrefix(terminal))) return;
  if (runsNvim(terminal) && !terminal.includes("/")) {
    const r = await exec("nvim", ["--server", nvimSock(terminal), "--remote-expr", `nvim_input('<C-${key}>')`], { timeout: 2000 }).catch(() => null);
    if (r?.code === 0) return;
  }
  await hc(["keys", terminal, `ctrl+${key}`]).catch(() => {});
}

export default class Navigator extends View {
  init(_props, cx) {
    if (checking()) return;
    cx.spawn(async () => {
      for (;;) {
        const cmd = await nextCommand();
        const terminal = focused()?.terminal;
        if (cmd === "prefix") {
          if (terminal) press(terminal, "b");
          continue;
        }
        if (!KEY[cmd]) continue;
        if (terminal && runsNvim(terminal)) await press(terminal, KEY[cmd]);
        else run("pane.go", { direction: cmd });
      }
    });
  }

  render() {
    return div();
  }
}
