# scriptyscript
Isiklik scriptide ja Docker Compose failide kogum

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/antsmartti/scriptyscript/refs/heads/main/docker.sh)"
```
*Alpine OS* (tested from 3.18 through 3.25; the installer enables the `community` repo automatically)

```bash
apk add bash curl
```

The installer uses the modern Docker Compose plugin (`docker compose`). The legacy `docker-compose` command remains available as an alias.

### M├ñrkused
- **Turvalisus on prioriteet!** Iga VPS (Virtual Private Server) peaks olema turvaline ja korralikult konfigureeritud. Soovitatav on kasutada t├╢├╢riistu nagu [akcryptoguy/vps-harden](https://github.com/akcryptoguy/vps-harden) serveri turvalisuse parandamiseks.
- **Kasutamine omal vastutusel:** 
  - Need skriptid on loodud eelk├╡ige minu isiklikuks kasutamiseks ja jagamiseks. Kuigi olen neid testinud oma vajaduste jaoks, **ei anna ma mingeid garantiisid nende t├╢├╢kindluse, ohutuse ega sobivuse kohta teistele kasutajatele.**
  - Enne kasutamist lugege kood hoolikalt l├ñbi ja veenduge, et see vastab teie vajadustele ning turvan├╡uetele.
- **Avalik skript:** Kuna see projekt on avalik, palun arvestage, et k├╡ik selles sisalduvad andmed ja paroolid peavad olema d├╝naamiliselt loodud v├╡i asendatud enne kasutamist. **├ärge lisage tundlikku teavet.**
- M├╡ned rakendused v├╡ivad vajada domeeni, et nad korralikult t├╢├╢taks (nt n8n). Odavaim ja stabiilseim lahendus minu jaoks on olnud Cloudflare kaudu 8-numbriline .xyz domeen. 

---

### Important Notes (in English)
- **Security is a priority!** Every VPS should be secure and properly configured. ItΓÇÖs highly recommended to use tools like [akcryptoguy/vps-harden](https://github.com/akcryptoguy/vps-harden) for improving server security.
- **Use at your own risk:** 
  - These scripts are designed for my personal use and sharing. While they work for my purposes, **I provide no guarantees regarding their reliability, safety, or suitability for other users.**
  - Always review the code carefully before using it and ensure it meets your requirements and security standards.
- **Public repository:** Since this project is public, remember that any sensitive information (such as passwords) should be dynamically generated or replaced before use. **Do not include sensitive data.**