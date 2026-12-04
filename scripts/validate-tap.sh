#!/usr/bin/env bash
# Validate every cask in this tap: style, syntax, audit, checksums, and download URLs, then
# install each cask, check its version (and on macOS, its notarization and signer), and
# uninstall it. Uses a temporary xbox-validation/tap so an existing xbox/tap is never touched.
# Set SKIP_LIVECHECK_VERSION_AUDIT=1 to skip only the check that each cask is the latest release.
# Set SKIP_STYLE=1 to skip brew style.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
release_url_prefix="https://github.com/xbox/cli/releases/download/"
# Microsoft Corporation's Apple Developer Team ID.
signing_team_id="UBF8T346G9"

shopt -s nullglob
cask_files=("${repo_root}"/Casks/*.rb "${repo_root}"/Casks/*/*.rb)
shopt -u nullglob
if [[ ${#cask_files[@]} -eq 0 ]]
then
  echo "No casks to validate."
  exit 0
fi

host_os="$(uname -s)"
[[ "${host_os}" == Darwin || "${host_os}" == Linux ]] || {
  echo "Error: macOS or Linux is required." >&2
  exit 1
}
command -v brew >/dev/null || {
  echo "Error: Homebrew is required." >&2
  exit 1
}

export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_INSTALL_CLEANUP=1
# Every platform's archive shares one cache link name, so parallel downloads can collide.
export HOMEBREW_DOWNLOAD_CONCURRENCY=1
export XBOX_TELEMETRY_OPTOUT=1

tap="xbox-validation/tap"
tap_dir="$(brew --repository)/Library/Taps/xbox-validation/homebrew-tap"
[[ ! -e "${tap_dir}" ]] || {
  echo "Error: ${tap} is already tapped. Run 'brew untap ${tap}' and try again." >&2
  exit 1
}

for cask_file in "${cask_files[@]}"
do
  token="$(basename "${cask_file}" .rb)"
  if brew list --cask "${token}" >/dev/null 2>&1
  then
    echo "Error: a cask named ${token} is already installed. Uninstall it and try again." >&2
    exit 1
  fi
done

audit_args=(--cask --strict --online --os=all --arch=all)
# CI sets this on pull requests that don't change a cask, so that a new xbox/cli release doesn't
# fail them before the cask is updated.
if [[ "${SKIP_LIVECHECK_VERSION_AUDIT:-}" == 1 ]]
then
  echo "Skipping the check that each cask is the latest release."
  audit_args+=(--except=livecheck_version)
fi

installed=()
trusted=false
cleanup()
{
  local status=$?
  trap - EXIT
  for ref in "${installed[@]+"${installed[@]}"}"
  do
    brew uninstall --cask "${ref}" || status=1
  done
  # Untrust before removing the tap; deleting the directory alone leaves the trust entries behind.
  if [[ "${trusted}" == true ]]
  then
    for cask_file in "${cask_files[@]}"
    do
      brew untrust --cask "${tap}/$(basename "${cask_file}" .rb)" || status=1
    done
    brew untrust --tap "${tap}" || status=1
  fi
  if [[ -d "${tap_dir}" ]]
  then
    brew untap --force "${tap}" >/dev/null 2>&1 || rm -rf -- "${tap_dir}" || status=1
  fi
  exit "${status}"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

# Tap the committed history, then overlay the working tree's casks so local edits are checked.
mkdir -p "$(dirname "${tap_dir}")"
git --no-pager clone --quiet --shared "${repo_root}" "${tap_dir}"
rm -rf -- "${tap_dir}/Casks"
cp -R "${repo_root}/Casks" "${tap_dir}/Casks"
if brew trust --help >/dev/null 2>&1
then
  trusted=true
  brew trust --tap "${tap}"
fi
brew --version

if [[ "${SKIP_STYLE:-}" == 1 ]]
then
  echo "Skipping brew style."
else
  echo "Checking style..."
  brew style "${tap}"
fi
echo "Checking syntax on every platform..."
brew readall --os=all --arch=all "${tap}"

for cask_file in "${cask_files[@]}"
do
  token="$(basename "${cask_file}" .rb)"
  ref="${tap}/${token}"
  echo "::group::${ref}"

  echo "Auditing ${ref} on every platform..."
  brew audit "${audit_args[@]}" "${ref}"

  echo "Downloading every platform's archive and checking its hash..."
  brew fetch --cask --force --os=all --arch=all "${ref}"

  info="$(brew info --cask --json=v2 --variations "${ref}")"
  version="$(brew ruby -rjson -e 'print JSON.parse(ARGV.fetch(0)).fetch("casks").fetch(0).fetch("version")' -- "${info}")"

  echo "Checking that every download comes from xbox/cli releases..."
  brew ruby -rjson -e '
    cask = JSON.parse(ARGV.fetch(0)).fetch("casks").fetch(0)
    urls = [cask.fetch("url")] + cask.fetch("variations", {}).values.filter_map { |variation| variation["url"] }
    bad = urls.uniq.reject { |url| url.start_with?(ARGV.fetch(1)) }
    abort "Error: downloads must come from #{ARGV.fetch(1)}, found: #{bad.join(", ")}" unless bad.empty?
    puts urls.uniq
  ' -- "${info}" "${release_url_prefix}"

  # A binary artifact is [source] or [source, { "target" => name }]; the command uses the target name.
  binaries="$(brew ruby -rjson -e '
    artifacts = JSON.parse(ARGV.fetch(0)).fetch("casks").fetch(0).fetch("artifacts")
    artifacts.filter_map { |artifact| artifact["binary"] }.each do |source, options|
      puts File.basename((options.is_a?(Hash) && options["target"]) || source)
    end
  ' -- "${info}")"
  [[ -n "${binaries}" ]] || {
    echo "Error: ${ref} doesn't install a binary." >&2
    exit 1
  }

  echo "Installing ${ref} ${version}..."
  installed+=("${ref}")
  brew install --cask --require-sha "${ref}"

  while IFS= read -r binary
  do
    link="$(brew --prefix)/bin/${binary}"
    [[ -x "${link}" ]] || {
      echo "Error: ${link} wasn't installed." >&2
      exit 1
    }
    installed_version="$("${link}" --version)"
    [[ "${installed_version}" == "${version}" ]] || {
      echo "Error: expected ${binary} --version to print ${version}, got: ${installed_version}" >&2
      exit 1
    }
    echo "${binary} --version: ${installed_version}"
    if [[ "${host_os}" == Darwin ]]
    then
      codesign --verify --check-notarization --verbose=2 \
        -R "=notarized and anchor apple generic and certificate leaf[subject.OU] = \"${signing_team_id}\"" \
        "$(realpath "${link}")"
    fi
  done <<<"${binaries}"

  echo "Uninstalling ${ref}..."
  brew uninstall --cask "${ref}"
  installed=()
  [[ ! -e "$(brew --prefix)/Caskroom/${token}" ]] || {
    echo "Error: ${ref} left files in the Caskroom after uninstalling." >&2
    exit 1
  }
  echo "::endgroup::"
done

echo "All casks passed."
