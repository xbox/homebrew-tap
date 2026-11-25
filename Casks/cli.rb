cask "cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "osx", linux: "linux"

  version "0.4.2"
  sha256 arm:          "36d228668398586b0774b6ae0035a70dfcbec2bb2aee750d3d52865bf92aceaa",
         intel:        "20dfbf4d490cb25eb72845a4b4ca931fc194dd09626f332e997295e1135c2c53",
         x86_64_linux: "e0987b777e9c6f1982cf5e1d5f0388abcbddf4945870248bd1c86b9a3343effe"

  on_linux do
    depends_on arch: :x86_64
  end

  url "https://github.com/xbox/cli/releases/download/v#{version}/xbox-#{os}-#{arch}.zip"
  name "XBOX CLI"
  desc "Build, release, and operate XBOX games from your terminal"
  homepage "https://github.com/xbox/cli"

  livecheck do
    url :url
    strategy :github_latest
  end

  binary "xbox"
end
