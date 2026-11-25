cask "cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "osx", linux: "linux"

  version "0.5.1"
  sha256 arm:          "e3e7e99123a9b430757122e749eeb14346c57ceb5efb146a3cb2cb0847214031",
         intel:        "d5f925065a2e5bc76bdd7f50a485b996dbaa0617d63a64afe0a21d062f86f8af",
         x86_64_linux: "1f3d6a1ebfabadd8126a0ce14234db2d15b6c205ab37fb9438f066e87ee4a61d"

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
