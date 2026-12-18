# jasval/homebrew-tap

Homebrew casks and formulae by Jasper Valdivia.

## Available Casks

### Keyferry (`keyferry`)

Zero-exposure 1Password secret broker, MCP shim, and macOS menu-bar visualizer (Apple Silicon / macOS 14+).

```sh
brew tap jasval/tap
brew trust --cask jasval/tap/keyferry
brew install --cask jasval/tap/keyferry
```

Homebrew 7+ refuses to load casks from third-party taps until you trust them, so the `brew trust` step is required. Without a separate `brew tap`:

```sh
brew trust --cask jasval/tap/keyferry && brew install --cask jasval/tap/keyferry
```

#### Post-Install Setup

1. **Create a scoped 1Password vault and Service Account:**
   ```sh
   op vault create "Agent Secrets"
   op service-account create "Agent Broker" --vault "Agent Secrets":read_items,write_items
   ```
   Save the printed `ops_...` token in your personal 1Password vault.

2. **Install the root `_opbroker` LaunchDaemon:**
   Open `Keyferry.app` from `/Applications` -> **Open Dashboard** -> **Setup & Distribution** -> **Stage & Install / Update in Terminal…**, authenticate with your macOS administrator password, and paste your `ops_...` Service Account token when prompted.

3. **Connect your MCP client** (Claude Code, Cursor, Codex, T3 Code) using the root shim:
   ```json
   {
     "mcpServers": {
       "onepassword": {
         "command": "/usr/local/libexec/op-broker/op-broker-mcp"
       }
     }
   }
   ```

#### Uninstall

```sh
sudo /usr/local/share/op-broker-src/install/uninstall.sh
brew uninstall --cask keyferry
```
