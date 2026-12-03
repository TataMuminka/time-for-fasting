# shellcheck shell=bash
# Shared environment for project scripts (source this file, do not run it).
#
# Paths differ between machines, so the JDK is picked from the first candidate
# that actually exists instead of a hard-coded version directory.

CNP_FLUTTER="${HOME}/opt/flutter"
CNP_ANDROID="${ANDROID_HOME:-${HOME}/opt/android-sdk}"
CNP_JDK=""

for candidate in \
  "${HOME}/opt/jdk-21.0.13+9" \
  "${HOME}/opt/jdk-21" \
  "${HOME}/opt/jdk-17"; do
  if [ -x "${candidate}/bin/java" ]; then
    CNP_JDK="${candidate}"
    break
  fi
done

if [ -z "${CNP_JDK}" ]; then
  echo "UWAGA: nie znaleziono JDK w ${HOME}/opt — używam tego z PATH." >&2
fi

export ANDROID_HOME="${CNP_ANDROID}"
export ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-${CNP_ANDROID}}"
export PATH="${CNP_FLUTTER}/bin:${CNP_JDK:+${CNP_JDK}/bin:}${CNP_ANDROID}/platform-tools:${PATH}"
