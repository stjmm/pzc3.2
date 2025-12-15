## Wymagania
* Srodowisko umozliwiajace uruchamianie skryptow bash, `terraform`.
* Linux z zainstalowanym `terraform`, `git`.
* Token API Hetzner Cloud.
* Klucz SSH w `~/.ssh/id_ed25519.pub`

## Infrastruktura
Skrypt tworzy:
1. Siec prywatną (10.0.0.0/16).
2. VM Bazy Danych - dostepna tylko w sieci prywatnej.
3. VM Aplikacji - dostepna publicznie na porcie 3000.
4. Wolumen 10GB podmontowany do VM aplikacji na dane repozytoriow.

## Uruchomienie
``` bash
export HCLOUD_TOKEN="..." && chmod +x deploy.sh && ./deploy.sh
```
