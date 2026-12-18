cask "keyferry" do
  version "0.2.0"
  sha256 "59c44d9a3cd152731b53393e502170c4b1ab31b2da4dd074fcf7cde6d3eb7749"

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

  zap trash: [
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

    To uninstall the root LaunchDaemon before removing the cask:
         sudo /usr/local/share/op-broker-src/install/uninstall.sh
  EOS
end
