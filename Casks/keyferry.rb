cask "keyferry" do
  version "0.7.0"
  sha256 "95d049e37c8071bcd0b5ec2e2b64cbb5c8e566fc4abd8d53620710b854880168"

  url "https://github.com/jasval/homebrew-tap/releases/download/keyferry-v#{version}/Keyferry-#{version}-arm64.dmg"
  name "Keyferry"
  desc "Zero-exposure 1Password secret broker, MCP shim, and menu-bar visualizer"
  homepage "https://github.com/jasval/homebrew-tap"

  livecheck do
    url :url
    regex(/^keyferry-v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Keyferry.app"

  uninstall quit: "dev.jaspervaldivia.keyferry"

  # The root daemon is removed only by zap: Homebrew also runs `uninstall`
  # during `brew upgrade`, which must not tear down the daemon.
  # A missing stage is a no-op; the stage is removed only if uninstall.sh succeeds.
  # uninstall.sh runs as root, so the checks first require it to be root-owned, not
  # group/world-writable and ACL-free, at its real path, in directories up to / that
  # are root-owned, not group/world-writable and have no ACL allow entry. Otherwise
  # zap refuses, says why and leaves the stage in place. PATH is pinned first: brew
  # runs this with sudo -E and a user-owned shims directory at the front of PATH.
  zap script: {
        executable: "/bin/sh",
        args:       [
          "-c",
          <<~SH + 'test ! -e "$0" || { "$0" --purge-policy && /bin/rm -rf /usr/local/share/op-broker-src; }',
            PATH=/usr/bin:/bin:/usr/sbin:/sbin; export PATH
            test -e "$0" || test -L "$0" || exit 0
            refuse() { echo "keyferry zap: not running $0: $*" >&2; exit 1; }
            inspect() {
              test ! -L "$1" || refuse "$1 is a symlink"
              o="$(stat -f %u "$1")" && m="$(stat -f %Lp "$1")" && a="$(ls -led "$1")" || refuse "cannot inspect $1"
              test "$o" = 0 || refuse "$1 is not owned by root"
              test "$((0$m & 022))" = 0 || refuse "$1 is group/world-writable"
            }
            d="$(cd "$(dirname "$0")" && pwd -P)" || refuse "cannot resolve its directory"
            test "$d/$(basename "$0")" = "$0" || refuse "its path is not canonical ($d)"
            inspect "$0"
            test -f "$0" || refuse "it is not a regular file"
            test $(echo "$a" | wc -l) -eq 1 || refuse "it has an ACL: $a"
            p="$d"
            while :; do
              inspect "$p"
              case "$a" in *" allow "*) refuse "$p has an ACL allow entry: $a" ;; esac
              test "$p" = / && break
              p="$(dirname "$p")"
            done
          SH
          "/usr/local/share/op-broker-src/install/uninstall.sh",
        ],
        sudo:       true,
      },
      trash:  [
        "~/Library/Preferences/dev.jaspervaldivia.keyferry.plist",
        "~/Library/Saved Application State/dev.jaspervaldivia.keyferry.savedState",
      ]

  caveats <<~EOS
    Keyferry runs in the macOS menu bar (shield icon) without a Dock icon.

    1. Create a dedicated 1Password vault and scoped Service Account:
         op vault create "Agent Secrets"
         op service-account create "Agent Broker" --vault "Agent Secrets":read_items,write_items

    2. Open Keyferry from Applications -> Setup & Distribution ->
       "Install / Update Daemon…" to install the root _opbroker daemon.

    3. Point your MCP client (Claude Code, Cursor, Codex, T3 Code) to:
         /usr/local/libexec/op-broker/op-broker-mcp

    `brew uninstall --cask keyferry` removes only the app; the root daemon
    keeps running. To remove the daemon, its stored token and allow rules too:
         brew uninstall --zap --cask keyferry
    (Keyferry -> Setup & Distribution -> "Uninstall Daemon…" removes the daemon
    too; afterwards either brew uninstall command works.)
  EOS
end
