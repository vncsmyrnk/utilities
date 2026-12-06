{ runCommand }:

runCommand "sudo" { } ''
    mkdir -p "$out/bin"
    wrapperPath="$out/bin/sudo"

    cat > "$wrapperPath" <<'EOF'
  #!/bin/sh

  # Cross-platform runtime sudo detection
  if [ -x /run/wrappers/bin/sudo ]; then
    exec /run/wrappers/bin/sudo "$@"
  elif [ -x /usr/bin/sudo ]; then
    exec /usr/bin/sudo "$@"
  elif [ -x /bin/sudo ]; then
    exec /bin/sudo "$@"
  else
    exec sudo "$@"
  fi
  EOF

    chmod +x "$wrapperPath"
''
