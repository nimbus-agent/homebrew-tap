cask "nimbus-desktop" do
  arch arm: "arm64", intel: "x64"

  version "12.19.0"
  sha256 arm:   "aa4e35b2bcfa75d02a1d1e7279a2a10c1b5bfd14e362f1338b49753917e37799",
         intel: "47a2120bc542bd4487d3231751698a148268781abee92d3b834ceb37e532aee3"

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
