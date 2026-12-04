#!/usr/bin/env bash
set -euo pipefail
umask 022
source /etc/os-release
[[ "$ID" == ubuntu && "$VERSION_ID" == 24.04 ]] || { echo "Se requiere Ubuntu 24.04"; exit 1; }
export DEBIAN_FRONTEND=noninteractive
apt-get update -o Acquire::Retries=3
apt-get install -y --no-install-recommends attr tree file xxd binutils net-tools iproute2 iputils-ping iputils-tracepath traceroute mtr-tiny dnsutils dnsmasq-base whois wireless-tools iw curl wget htop procps psmisc less sudo python3 gawk
base=/srv/ciberfp
kit=/opt/ciberfp
install -d -m 755 "$kit" "$base"
for script in evidencias.py servicios.py red.sh comprobar.sh; do
    install -m 755 "/tmp/ciberfp-$script" "$kit/$script"
done
getent group analistas >/dev/null || groupadd analistas
for cuenta in alumno revisor custodio; do
    id "$cuenta" >/dev/null 2>&1 || useradd -m -s /bin/bash "$cuenta"
done
usermod -aG analistas alumno
echo 'revisor:Revision-Aula-24' | chpasswd
install -d -o alumno -g alumno -m 750 /home/alumno/trabajo
install -d -o root -g analistas -m 2770 "$base/intercambio"
install -d -o custodio -g custodio -m 755 "$base/archivo"
python3 "$kit/evidencias.py" "$base/evidencias"
install -o custodio -g custodio -m 600 "$base/evidencias/partes/.turno/cierre.txt" "$base/archivo/acta.txt"
reglas=$(mktemp)
trap 'rm -f "$reglas"' EXIT
cat > "$reglas" <<'RULES'
alumno ALL=(root) NOPASSWD: /bin/sh -c id -u
alumno ALL=(custodio) NOPASSWD: /usr/bin/sha256sum /srv/ciberfp/archivo/acta.txt
RULES
visudo -cf "$reglas"
install -o root -g root -m 440 "$reglas" /etc/sudoers.d/ciberfp
cat > /etc/systemd/system/ciberfp-red.service <<'UNIT'
[Unit]
Description=Enlace de aula CiberFP
Before=ciberfp-archivo.service ciberfp-dns.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/bash /opt/ciberfp/red.sh
ExecStop=/usr/sbin/ip netns del ciberfp
[Install]
WantedBy=multi-user.target
UNIT
for nombre in archivo dns puesto; do
    case "$nombre" in
      archivo) orden='/usr/sbin/ip netns exec ciberfp /usr/bin/python3 /opt/ciberfp/servicios.py 198.18.42.2 /srv/ciberfp/evidencias/partes/.turno/cierre.txt --registro' ;;
      puesto) orden='/usr/bin/python3 /opt/ciberfp/servicios.py 127.0.0.1 /srv/ciberfp/evidencias/partes/.turno/cierre.txt' ;;
      dns) orden='/usr/sbin/ip netns exec ciberfp /usr/sbin/dnsmasq --keep-in-foreground --conf-file=/dev/null --no-resolv --no-hosts --bind-interfaces --listen-address=198.18.42.2 --host-record=archivo.aula.test,198.18.42.2 --txt-record=lote.aula.test,MR-417' ;;
    esac
    cat > "/etc/systemd/system/ciberfp-$nombre.service" <<UNIT
[Unit]
Description=CiberFP $nombre
Requires=ciberfp-red.service
After=ciberfp-red.service
[Service]
ExecStart=$orden
Restart=on-failure
[Install]
WantedBy=multi-user.target
UNIT
done
systemctl daemon-reload
systemctl enable --now ciberfp-red.service
systemctl enable ciberfp-{archivo,dns,puesto}.service
systemctl restart ciberfp-{archivo,dns,puesto}.service
bash "$kit/comprobar.sh"
