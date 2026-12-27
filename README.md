# Ordinaryx Termux Tools

**Created by Niloy Ahmed — Powered by Ordinaryx**

Ekta boro, real security-tools installer Termux er jonno. Kono fake
simulator na: prottekta tool asol jayga theke install hoy —

- **Termux pkg** (official Termux / TUR / root repos)
- **pip** (PyPI)
- **go install** (upstream Go modules)
- **git clone** (upstream GitHub repos) + launcher command

Install er pore prottekta tool `command -v` diye verify kora hoy.
Jeta fail korbe seta summary te **[FAIL]** dekhabe — kokhono fake
"installed" dekhabe na.

> ⚠️ Sudhu nijer system e, ba likhito permission ache emon system e
> test koro. Onner system e permission chara test kora illegal.

## Install (Termux e)

```bash
pkg update -y && pkg install -y git
git clone https://github.com/ahmedniloy3690-oss/zeroday-project-niloy
cd zeroday-project-niloy
bash install.sh
```

Menu theke choose koro, ba direct:

```bash
bash install.sh --all        # sob kichu (boro, onek somoy lagbe)
bash install.sh --core       # git python nmap hydra john tor ...
bash install.sh --python     # arjun wafw00f uro paramspider ...
bash install.sh --go         # nuclei httpx subfinder ffuf ...
bash install.sh --git        # sqlmap xsstrike jwt_tool nikto ...
bash install.sh --wordlists  # SecLists selected wordlists
bash install.sh --heavy      # metasploit, hashcat, cewl (experimental)
bash install.sh --check      # konta shotti install ache dekho
bash install.sh --list       # sob tool er list
bash install.sh --dry-run --all   # na chaliye ki ki hobe dekho
```

Category miliyeo chalano jay: `bash install.sh --core --python --wordlists`

## Tools

### Core (pkg)
git, python, python-pip, curl, wget, nmap (default NSE scripts shoho),
openssh, openssl-tool, proot, dnsutils (dig/nslookup), whois, traceroute,
hydra, john, tor, proxychains-ng, golang, ruby, perl, crunch, dirb

### Python (pip)
wafw00f, sublist3r, arjun, paramspider, uro,
requests, beautifulsoup4, lxml, colorama

### Go (go install)
gobuster, ffuf, amass, nuclei, httpx, katana, dalfox, assetfinder,
httprobe, waybackurls, gau, qsreplace, gf (+ patterns), subfinder

### Git clones (launcher command shoho)
commix, xsstrike, jwt_tool, sqlmap, nikto, whatweb, hash-identifier
— clone gula thake `~/ordinaryx-tools/` folder e.

### Wordlists (SecLists selected)
`~/wordlists/` folder e:
common.txt, directory-list-2.3-medium.txt, raft-large-directories.txt,
subdomains-top1million-5000.txt, 10-million-password-list-top-1000000.txt,
burp-parameter-names.txt

Puro SecLists chaile (boro, ~1 GB+):
```bash
git clone --depth 1 https://github.com/danielmiessler/SecLists ~/wordlists/SecLists-full
```

### Heavy / experimental
metasploit-framework (msfconsole/msfvenom), hashcat, cewl

## Sotyi kotha (honest limits)

- **Full install boro:** 6–10 GB free jayga rakho, Wi-Fi te chalao.
  Go tool gula phone ei compile hoy, tai `--go` te onek somoy lagte pare.
- **Metasploit** Termux e experimental: ruby/bundler version er karone
  onek phone ei `bundle install` fail kore. Fail korle installer seta
  [FAIL] dekhabe, fake msfconsole banabe na.
- **Hashcat** install holeo phone er GPU Termux theke use kora jay na,
  tai real cracking speed paba na — hash mode dekhar jonno thik ache.
- Kichu pkg tool (dirb, hydra, john, crunch, hashcat) TUR/root repo
  theke ashe; tomar device/architecture e na thakle [FAIL] dekhabe,
  baki gula install hote thakbe.
- Majhkhane bondho hole abar same command chalao — jeta install hoye
  geche seta skip kore, baki gula try kore (resumable).
- Log thake `~/.ordinaryx-termux-tools/install.log` e.

## Example use (nijer lab e)

```bash
nmap -sV 127.0.0.1
subfinder -d example.com
httpx -l hosts.txt
nuclei -u https://example.com
ffuf -u https://example.com/FUZZ -w ~/wordlists/common.txt
sqlmap -u "https://example.com/item?id=1" --batch
```

## License

MIT — dekho [LICENSE](LICENSE). Prottekta tool er nijer license
tar upstream repo te ache.
