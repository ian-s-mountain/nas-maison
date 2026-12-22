# Les commandes du livre, à copier-coller

## Chapitre 9 — Installer omv-extras (en root)

```bash
wget -O - https://github.com/OpenMediaVault-Plugin-Developers/packages/raw/master/install | bash
```

## Chapitre 10 — Installer la sauvegarde

```bash
mkdir -p /opt/nas-maison
cd /opt/nas-maison
BASE=https://raw.githubusercontent.com/ian-s-mountain
wget $BASE/nas-maison/main/scripts/sauvegarde.sh
wget $BASE/nas-maison/main/scripts/sauvegarde.conf
chmod +x sauvegarde.sh
nano sauvegarde.conf
```

## Chapitre 15 — Installer Tailscale

```bash
curl -fsSL https://tailscale.com/install.sh | sh
tailscale up --accept-dns=false
```

## Chapitre 16 — Adresse chiffrée de Nextcloud

```bash
tailscale serve --bg 8088
```

## Annexe B — Empêcher un portable de s'endormir écran fermé

```bash
mkdir -p /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchExternalPower=ignore\n' \
  > /etc/systemd/logind.conf.d/capot.conf
reboot
```
