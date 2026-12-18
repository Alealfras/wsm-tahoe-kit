#!/usr/bin/env bash
# Cambia la contrasena de un usuario de macOS y actualiza /etc/kcpassword (autologin) via SSH.
# Uso: ./linux/set-dev-password.sh usuario@host [puerto]
set -euo pipefail

TARGET="${1:-dev@127.0.0.1}"
PORT="${2:-22}"
USER_NAME="${TARGET%@*}"

read -r -s -p "Nueva contrasena para '$USER_NAME': " NEW_PW
echo
if [ -z "$NEW_PW" ]; then
  echo "La contrasena no puede estar vacia." >&2
  exit 1
fi

NEW_PW_B64=$(printf '%s' "$NEW_PW" | base64 | tr -d '\n')

# shellcheck disable=SC2086
ssh ${SSH_OPTS:-} -p "$PORT" "$TARGET" "USER_NAME='$USER_NAME' NEW_PW_B64='$NEW_PW_B64' sudo -E sh -s" <<'EOF'
set -e
NEW_PW=$(printf '%s' "$NEW_PW_B64" | base64 -d)

if [ -f /etc/kcpassword ]; then
  OLD_PW=$(perl -e '
  open my $f, "<:raw", "/etc/kcpassword" or die $!;
  read $f, my $d, 1024;
  my @k = (0x7D,0x89,0x52,0x23,0xD2,0xBC,0xDD,0xEA,0xA3,0xB9,0x1F);
  my $p = "";
  for my $i (0 .. length($d) - 1) {
      my $c = ord(substr($d, $i, 1)) ^ $k[$i % 11];
      last if $c == 0;
      $p .= chr($c);
  }
  print $p;
  ')
  dscl . -passwd "/Users/$USER_NAME" "$OLD_PW" "$NEW_PW"
else
  dscl . -passwd "/Users/$USER_NAME" "$NEW_PW"
fi

NEW_PW="$NEW_PW" perl -e '
my $pw = $ENV{NEW_PW};
my @k = (0x7D,0x89,0x52,0x23,0xD2,0xBC,0xDD,0xEA,0xA3,0xB9,0x1F);
my @b = unpack("C*", $pw);
push @b, 0;
while ((scalar(@b) % 12) != 0) { push @b, int(rand(256)); }
open my $f, ">:raw", "/etc/kcpassword" or die $!;
for my $i (0 .. $#b) { print $f chr($b[$i] ^ $k[$i % 11]); }
close $f;
'
chown root:wheel /etc/kcpassword
chmod 600 /etc/kcpassword
echo "PASSWORD_AND_KCPASSWORD_UPDATED"
EOF
