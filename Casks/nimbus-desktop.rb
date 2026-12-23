cask "nimbus-desktop" do
  arch arm: "arm64", intel: "x64"

  version "12.18.0"
  sha256 arm:   "73325bbb350e37b9d8722764c8fb697a1330f953a922d395a9095ae3fdbf9d55",
         intel: "68d8c43e411e950f2227f9a090af25b70be8fd25662cd2eaf5c35d98d2194fde"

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
