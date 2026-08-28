# Linux Cheatsheet — commands I actually use

My personal reference, built while practicing on Ubuntu.

## Navigation & files

| Command | What it does |
|---------|--------------|
| `pwd` | where am I? |
| `ls -lah` | list files, long format, **a**ll (incl. hidden), **h**uman sizes |
| `cd ~` / `cd -` | home / back to previous dir |
| `mkdir -p a/b/c` | create nested dirs (no error if exists) |
| `cp -r src dst` | copy (recursive for dirs) |
| `mv old new` | move / rename |
| `rm -i file` | remove (interactive — ask me!) |
| `rm -rf dir` | ⚠️ remove recursively & forcefully — triple-check before Enter |
| `ln -s target link` | symbolic link |
| `find . -name "*.log"` | find by name; add `-mtime -7` for files newer than 7 days |
| `locate file` | find via index (run `sudo updatedb` first) |

## Reading files

| Command | What it does |
|---------|--------------|
| `cat file` | print whole file |
| `less file` | scroll a big file (`/search`, `q` quit) |
| `head -n 20 file` / `tail -n 20 file` | first/last 20 lines |
| `tail -f app.log` | follow a log live — THE debugging move |
| `wc -l file` | count lines |

## Permissions

```
-rw-r--r--  1 azhar azhar  1024 Aug 28 10:00 notes.txt
 ┃┗┫┗┫
 ┃ ┃ ┗ other users:  r = read, w = write, x = execute
 ┃ ┗── group
 ┗──── owner (u)
```

| Command | What it does |
|---------|--------------|
| `chmod +x script.sh` | make a script executable |
| `chmod 644 file` | rw-r--r-- (owner rw, everyone else r) |
| `chmod 755 script.sh` | rwxr-xr-x — typical for scripts/programs |
| `chmod 600 id_rsa` | private keys MUST be this — ssh refuses otherwise |
| `chown user:group file` | change owner (needs sudo) |
| `sudo -i` / `sudo cmd` | become root / run one command as root |

## Processes & resources

| Command | What it does |
|---------|--------------|
| `ps aux` | all processes |
| `ps aux \| grep nginx` | find a process |
| `top` / `htop` | live CPU/memory view |
| `kill 1234` / `kill -9 1234` | polite / forceful terminate |
| `free -h` | memory usage |
| `df -h` | disk usage per filesystem |
| `du -sh *` \| `sort -h` | what's eating my disk, per folder |
| `uptime` | load average — 3 numbers = 1/5/15 min |

## Services (systemd)

```bash
systemctl status nginx      # is it running?
systemctl start|stop|restart nginx
systemctl enable nginx      # start on boot
journalctl -u nginx -f      # follow service logs
```

## Networking

| Command | What it does |
|---------|--------------|
| `ip a` | interfaces & IPs (modern `ifconfig`) |
| `ss -tulpn` | listening ports + owning process (modern `netstat`) |
| `ping -c 3 host` | reachability |
| `curl -I https://site.com` | headers only |
| `curl -o file url` / `wget url` | download |
| `ssh user@host` | remote shell |
| `scp file user@host:/path` | copy over ssh |
| `dig example.com` / `nslookup` | DNS lookup |

## Users, packages, archives

```bash
sudo adduser dev1 && sudo usermod -aG sudo,docker dev1   # create user + groups
sudo passwd dev1

sudo apt update && sudo apt install -y nginx             # Debian/Ubuntu
sudo dnf install -y nginx                                # Fedora/RHEL

tar -czf backup.tar.gz folder/      # create compressed archive
tar -xzf backup.tar.gz              # extract
tar -tzf backup.tar.gz              # list contents without extracting

history | grep ssh                 # my previous commands
!!                                 # run previous command (sudo !! classic)
```

## Pipes & redirection — where Linux clicks

```bash
command > file        # stdout to file (overwrite)
command >> file       # stdout to file (append)
command 2> err.log    # stderr to file
command > out.log 2>&1   # both stdout+stderr to one file
command1 | command2   # pipe stdout of 1 into stdin of 2

# Real examples:
ps aux | sort -nrk 3 | head -5      # top 5 CPU-hungry processes
grep -i error /var/log/syslog       # case-insensitive search in a log
grep -c "ERROR" app.log             # count error lines
cat access.log | awk '{print $1}' | sort | uniq -c | sort -rn | head   # top IPs
cat /etc/passwd | cut -d: -f1       # usernames only
du -sh /var/* 2>/dev/null | sort -h # folder sizes, ignore permission noise
echo "backup done $(date)" >> job.log
```

## The golden trio for text

- **grep** — filter lines: `grep -rn "TODO" .` (recursive, show line numbers)
- **awk** — columns: `awk '{print $2}'` prints field 2 of each line
- **sed** — edit streams: `sed 's/foo/bar/g' file`, `sed -i 's/old/new/' file`
