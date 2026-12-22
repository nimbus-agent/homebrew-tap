cask "nimbus-desktop" do
  arch arm: "arm64", intel: "x64"

  version "12.13.0"
  sha256 arm:   "28a97e4a902890c609e3a2a99718cc4729b64928ea5a169b258951bee46f01fa",
         intel: "46d1ef70ead41ca1834be1370eb5f72ab944f4993ad419895623d266bb92937b"

  url "https://github.com/nimbus-agent/Nimbus/releases/download/v#{version}/nimbus-desktop-macos-#{arch}.dmg",
      verified: "github.com/nimbus-agent/Nimbus/"
  name "Nimbus"
  desc "Local-first AI agent: desktop app with the Nimbus gateway and CLI"
  homepage "https://nimbus-agent.dev/"

  # The app updates itself in /Applications; `brew upgrade --greedy` also moves it.
  auto_updates true
  depends_on macos: ">= :ventura"

  # The app includes the CLI. Homebrew documents `conflicts_with formula:` as not working.
  preflight do
    if File.exist?("#{HOMEBREW_PREFIX}/opt/nimbus")
      raise ::Cask::CaskError,
            "The nimbus formula is installed. Run `brew uninstall nimbus` first: the app includes the nimbus CLI."
    end
  end

  app "Nimbus.app"

  uninstall quit: "dev.nimbus.desktop"

  # The app links ~/.local/bin/nimbus and nimbus-gateway into itself on first launch. Remove a
  # link only when it points into a Nimbus.app; leave anything else alone.
  uninstall_postflight do
    ["nimbus", "nimbus-gateway"].each do |name|
      link = File.expand_path("~/.local/bin/#{name}")
      next unless File.symlink?(link)
      next unless File.readlink(link).include?("/Nimbus.app/Contents/MacOS/")

      File.delete(link)
    end
  end

  # Never the data directory (~/Library/Application Support/Nimbus).
  zap trash: [
    "~/Library/Caches/dev.nimbus.desktop",
    "~/Library/Logs/dev.nimbus.desktop",
  ]

  caveats <<~EOS
    This build of the Nimbus app is not signed by Apple, so macOS blocks its first launch.
    Open it once from Finder with Control-click > Open, or clear the quarantine flag:
      xattr -dr com.apple.quarantine /Applications/Nimbus.app
    Details: https://nimbus-agent.dev/user-guide/install/#desktop-app-experimental
  EOS
end
