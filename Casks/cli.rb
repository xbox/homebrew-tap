cask "cli" do
  arch arm: "arm64", intel: "x64"
  os macos: "osx", linux: "linux"

  version "0.8.1"
  sha256 arm:          "4dd01579e6979b36691baf619f2373da279af40f42dc63324552a396998e8438",
         intel:        "ad0e6ea80f62e05aab9ae0b6008abbce86b5f4cc049716e42caed3b4939956dd",
         x86_64_linux: "4a525e4cc7c62ec5668044986629284986563e3f1cd8d9067d12eba84d70858a"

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
