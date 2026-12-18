# Configura la contrasena del usuario 'dev' y actualiza /etc/kcpassword para mantener el autologin.
# No guarda ninguna contrasena en disco ni en el repositorio.
param(
    [string]$Name = 'default'
)
$ErrorActionPreference = 'Stop'
$wsm = Join-Path $env:LOCALAPPDATA 'wsm\wsm.exe'
if (-not (Test-Path $wsm)) { throw "No se encontro wsm.exe en $wsm" }

$sec = Read-Host "Nueva contrasena para 'dev'" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
try {
    $newPw = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}
if ([string]::IsNullOrEmpty($newPw)) { throw "La contrasena no puede estar vacia." }

$newPwB64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($newPw))

$guestScript = @"
set -e
NEW_PW=`$(printf '%s' '$newPwB64' | base64 -d)`
OLD_PW=`$(perl -e '
open my `$f, "<:raw", "/etc/kcpassword" or die `$!;
read `$f, my `$d, 1024;
my @k = (0x7D,0x89,0x52,0x23,0xD2,0xBC,0xDD,0xEA,0xA3,0xB9,0x1F);
my `$p = "";
for my `$i (0 .. length(`$d) - 1) {
    my `$c = ord(substr(`$d, `$i, 1)) ^ `$k[`$i % 11];
    last if `$c == 0;
    `$p .= chr(`$c);
}
print `$p;
')`

dscl . -passwd /Users/dev "`$OLD_PW" "`$NEW_PW"

NEW_PW="`$NEW_PW" perl -e '
my `$pw = `$ENV{NEW_PW};
my @k = (0x7D,0x89,0x52,0x23,0xD2,0xBC,0xDD,0xEA,0xA3,0xB9,0x1F);
my @b = unpack("C*", `$pw);
push @b, 0;
while ((scalar(@b) % 12) != 0) { push @b, int(rand(256)); }
open my `$f, ">:raw", "/etc/kcpassword" or die `$!;
for my `$i (0 .. `$#b) { print `$f chr(`$b[`$i] ^ `$k[`$i % 11]); }
close `$f;
'
chown root:wheel /etc/kcpassword
chmod 600 /etc/kcpassword
echo "PASSWORD_AND_KCPASSWORD_UPDATED"
"@

$guestScript | & $wsm exec --name $Name -- "tr -d '\r' | sudo sh -s"
Write-Host "Contrasena de 'dev' y /etc/kcpassword actualizados correctamente." -ForegroundColor Green
