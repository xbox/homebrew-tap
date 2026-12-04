cask "cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "osx", linux: "linux"

  version "0.7.1"
  sha256 arm:          "343b97f5cb40782fad7c09e96d549471d439899e8bd0c8a2fe6a386a7deef648",
         intel:        "10b5270578e7990dad152f7484fff5437f2d8d9d2c19a7054844ca4784e6c43a",
         x86_64_linux: "bcf570d33020ad6aca4846fbe35b2967171869f999f18457aba48d6857b7d10d"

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
