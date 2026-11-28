@echo off
rem jailed-claude Windows launcher: runs jailed-claude inside WSL2.
rem
rem Put this file in a folder on your Windows PATH (or point your IDE's
rem "command executable" at it). The current Windows directory is translated
rem by wsl.exe (C:\work\proj -> /mnt/c/work/proj) and becomes the jail's
rem working dir. Arguments are passed through unchanged.
rem
rem Optional: set JAILED_WSL_DISTRO to pick a non-default WSL distribution.
setlocal

rem cmd.exe cannot start in a UNC path (e.g. \\wsl.localhost\...): it silently
rem falls back to the Windows directory, which must never become the jail.
if /i "%CD%"=="%SystemRoot%" (
  echo !! jailed-claude: refusing to run from "%CD%". >&2
  echo !! If your project lives inside the WSL filesystem, run jailed-claude from a WSL shell. >&2
  exit /b 1
)

set "JC_DISTRO="
if defined JAILED_WSL_DISTRO set "JC_DISTRO=-d %JAILED_WSL_DISTRO%"

rem Login shell so ~/.profile is read; falls back to the default install dir
rem when jailed-claude is not on the PATH of a non-interactive shell.
wsl.exe %JC_DISTRO% -e bash -lc "command -v jailed-claude >/dev/null 2>&1 || PATH=${JAILED_CLAUDE_HOME:-$HOME/.local/share/jailed-claude}:$PATH; exec jailed-claude \"$@\"" jailed-claude %*
exit /b %ERRORLEVEL%
