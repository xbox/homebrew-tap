cask "cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "osx", linux: "linux"

  version "0.6.1"
  sha256 arm:          "8c3238a5239d5244029453628a2530527029dc1fc59c8869460e67558fb7732e",
         intel:        "c4f3f885b563460eb0de70ae988a9b9d2f3574cc7aa60b681e6369656d1c4fba",
         x86_64_linux: "060564ba608c7b59edbe8ea443232d11e1cec060ac0d3b6e88f421db7b500d14"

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
