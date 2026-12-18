cask "keyferry" do
  version "0.2.1"
  sha256 "6affe1b9549ead37e9d6fc6af0ab86661c28778f76d129596ba03ca07404d760"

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
  zap script: {
        executable: "/bin/sh",
        args:       [
          "-c",
          'test ! -e "$0" || { "$0" --purge-policy && /bin/rm -rf /usr/local/share/op-broker-src; }',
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
       "Stage & Install / Update in Terminal…" to install the root _opbroker daemon.

    3. Point your MCP client (Claude Code, Cursor, Codex, T3 Code) to:
         /usr/local/libexec/op-broker/op-broker-mcp

    `brew uninstall --cask keyferry` removes only the app; the root daemon
    keeps running. To remove the daemon, its stored token and allow rules too:
         brew uninstall --zap --cask keyferry
    (Keyferry -> Setup & Distribution -> "Uninstall Daemon…" removes the daemon
    too; afterwards either brew uninstall command works.)
  EOS
end
