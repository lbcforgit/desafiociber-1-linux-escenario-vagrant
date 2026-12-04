#!/usr/bin/env bash
# Comprobación reproducible dentro de la VM, como root.
set -euo pipefail
trap 'echo "Fallo en comprobación, línea $LINENO" >&2' ERR
base=/srv/ciberfp
original="$base/evidencias/partes/.turno/cierre.txt"
servidor=198.18.42.2
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
source /etc/os-release
[[ "$ID:$VERSION_ID" == ubuntu:24.04 ]]
for herramienta in whoami id groups who su sudo tree pwd ls cd chmod getfattr setfattr file strings xxd stat find grep awk ip ifconfig route arp iw iwconfig hostname ping traceroute tracepath mtr host dig nslookup netstat ss whois curl wget jobs ps pstree pgrep top htop kill killall history sha256sum sort uniq head tail less touch mkdir; do
    type "$herramienta" >/dev/null
done
for servicio in red archivo dns puesto; do systemctl is-active --quiet "ciberfp-$servicio.service"; done
curl --noproxy '*' -fsSL --retry 8 --retry-connrefused --retry-delay 1 "http://$servidor:8080/parte" -o "$tmp/parte"
cmp "$tmp/parte" "$original"
[[ $(curl --noproxy '*' -sI "http://$servidor:8080/parte" | head -1) == *302* ]]
wget --no-proxy -qO "$tmp/copia" "http://$servidor:8080/parte"
cmp "$tmp/copia" "$original"
[[ $(dig +short "@$servidor" archivo.aula.test A) == "$servidor" ]]
[[ $(dig +short "@$servidor" lote.aula.test TXT) == '"MR-417"' ]]
whois -h "$servidor" archivo.aula.test | grep -q 'Archivo Muralla'
ping -c 1 -W 2 "$servidor" >/dev/null
ip neigh show "$servidor" dev aula0 | grep -q lladdr
for puerto in 8080 8081; do ss -H -lun "sport = :$puerto" | grep -q .; done
ss -H -ltn 'sport = :8080' | grep -q .
[[ -z $(ss -H -ltn 'sport = :8081') ]]
[[ $(stat -c '%a:%G' "$base/intercambio") == 2770:analistas ]]
if runuser -u alumno -- test -r "$base/archivo/acta.txt"; then echo "Acta legible sin delegación"; exit 1; fi
[[ $(runuser -u alumno -- sudo -n /bin/sh -c 'id -u') == 0 ]]
huella=$(sha256sum "$original")
custodia=$(runuser -u alumno -- sudo -n -u custodio /usr/bin/sha256sum "$base/archivo/acta.txt")
[[ "${huella%% *}" == "${custodia%% *}" ]]
file "$base/evidencias/muestras/foto.txt" | grep -q 'PNG image data'
strings -n 6 "$base/evidencias/muestras/volcado.bin" | grep -Fxq 'LOTE=MR-417'
touch "$tmp/atributo"
setfattr -n user.equipo -v muralla "$tmp/atributo"
[[ $(getfattr --only-values -n user.equipo "$tmp/atributo" 2>/dev/null) == muralla ]]
echo 'CiberFP: entorno preparado y verificado.'
