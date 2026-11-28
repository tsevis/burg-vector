#!/bin/zsh
set -eu
project_dir="${0:A:h}"
agent_dir='/Library/Application Support/Adobe/Adobe Desktop Common/RemoteComponents/UPI/UnifiedPluginInstallerAgent'
agent="$agent_dir/UnifiedPluginInstallerAgent.app/Contents/MacOS/UnifiedPluginInstallerAgent"
if [[ ! -x "$agent" ]]; then
  agent="$agent_dir/UnifiedPluginInstallerAgent"
fi
if [[ ! -x "$agent" ]]; then
  print -u2 'Open Creative Cloud Desktop and update it to install the Adobe plug-in installer.'
  exit 1
fi
package="$project_dir/Burg Vector.zxp"
version="$(unzip -p "$package" CSXS/manifest.xml 2>/dev/null | sed -n 's/.*ExtensionBundleVersion="\([^"]*\)".*/\1/p' | head -n 1)" || true
if [[ -z "$version" ]]; then
  print -u2 'Burg Vector.zxp is missing or damaged. Download Burg Vector again and keep it next to this installer.'
  exit 1
fi
print "Installing Burg Vector $version for Adobe Illustrator 2026 and 2027…"
# Adobe's installer exits with 0 even when it fails, so its output is checked instead,
# and the installed version is confirmed in Creative Cloud's list.
output="$("$agent" --install "$package" 2>&1)" || true
print -r -- "$output"
if ! "$agent" --list all 2>/dev/null | grep -Eq "^ *Enabled +Burg Vector +${version//./\\.} *$"; then
  print -u2 ''
  if [[ "$output" == *'status = -411'* ]]; then
    print -u2 "Adobe reports that this Illustrator is not supported by Burg Vector $version."
    print -u2 'Burg Vector needs Illustrator 2026 or 2027. If that is installed, download the latest Burg Vector from GitHub.'
  else
    print -u2 "Adobe did not install Burg Vector $version. See its message above."
    print -u2 'If Burg Vector is already installed, remove it in Creative Cloud Desktop under Manage plugins, then run this installer again.'
  fi
  exit 1
fi
ext_dir='/Library/Application Support/Adobe/CEP/extensions'
manifest='CSXS/manifest.xml'
# The first prototype could remain discoverable under the same panel ID after upgrading.
# Retire only that exact manifest, and only after the new files are in place.
old="$ext_dir/Vector Effects/$manifest"
if [[ -f "$old" && "$(shasum -a 256 "$old" | cut -d' ' -f1)" == 'ff49123d58717d3dd23ea4e7e747b52363127757f74c1b8f58c206c5778d10e2' ]]; then
  if [[ -f "$ext_dir/Burg Vector/$manifest" ]] && cmp -s "$ext_dir/Burg Vector/$manifest" <(unzip -p "$project_dir/Burg Vector.zxp" "$manifest"); then
    mv -n "$old" "$old.disabled-by-burg-vector"
    if [[ -f "$old" ]]; then
      print -u2 'The old Vector Effects panel is still enabled. Its manifest needs to be moved aside.'
      exit 1
    fi
  fi
fi
print "Burg Vector $version is installed."
print 'Restart Illustrator, then choose Window > Extensions > Burg Vector.'
