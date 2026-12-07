function zsh_stats() {
  history | awk '{print $2}' | sort | uniq -c | sort -rn | head
}

function uninstall_oh_my_zsh() {
  /usr/bin/env ZSH=$ZSH /bin/sh $ZSH/tools/uninstall.sh
}

function upgrade_oh_my_zsh() {
  /usr/bin/env ZSH=$ZSH /bin/sh $ZSH/tools/upgrade.sh
}

function take() {
  mkdir -p $1
  cd $1
}

function sshr() {
    storage=`echo $1 |grep -v 'mdst' |grep -v mds.nebiuscore.net |grep -P '^s\d+\w+'`
    if [ -z $storage ]
    then
        ssh -A -l root $*
    else
        ssh -A -l kanst9 $*
    fi
}

function vpndown() {
  sudo kill `cat /var/run/openvpn.pid`
}

function hwclear() {
  ssh root@$1 rm -f /home/monitor/agents/tmp/mulca_hw_errors.msg.prev 2>/dev/null
}

function deb() {
  if [ -z $1 ] 
  then
    debuild && debrelease && debclean&& debcommit -a;
  else
    debuild && debrelease -t $1 && debclean&& debcommit -a
  fi
}

j () {
  local OLDIFS=$IFS
  IFS=${1:?"Missing separator"} 
  shift
  echo "$*"
  IFS=$OLDIFS 
}


function vimr() {
    export LC_ALL=C
    n=`echo $1 | awk -F "/" '{print $NF}' | grep -P "^\d+" -o`
    echo "start `date`" >> ~/yandex_disk/Documents/code/rebrain/time-$n
    vim $1
    echo "finish `date`" >> ~/yandex_disk/Documents/code/rebrain/time-$n
}

function ipmi_max() {
    IPMIPROXY_API_URL="https://ipmiproxy.max.einebox.net/ipmiproxy/api/v1.0" IPMIPROXY_LOGIN=kanst9  IPMIPROXY_PASSWORD=tool1phee7maa6Ed yaipmi -H $1 ${@:2}
}

function ipmi_il() {
    IPMIPROXY_API_URL="https://ipmiproxy.is.einebox.net/ipmiproxy/api/v1.0" IPMIPROXY_LOGIN=kanst9  IPMIPROXY_PASSWORD=tool1phee7maa6Ed yaipmi -H $1 ${@:2}
}

mdsp() {
  ya tool mds --profile prod "$@"
}
mdspre() {
  ya tool mds --profile prestable "$@"
}
mdst() {
  ya tool mds --profile testing "$@"
}
compdef _mds mdsp
compdef _mds mdspre
compdef _mds mdst

if (( $+aliases[rebase] )); then
  unalias rebase
fi

function rebase {
  arc pull trunk || return $?
  arc rebase --onto trunk "$@" || return $?

  local rebase_root
  rebase_root=$(arc root) || return $?
  [[ -f "$rebase_root/mds/.agents/plugins/marketplace.json" ]] || return 0

  python3 - "$rebase_root/mds" <<'PY'
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

project = Path(sys.argv[1]).resolve()
failed = False
updated = 0
receipt_name = ".mds-rebase.json"


def read_json(*args):
    return json.loads(subprocess.check_output(args, cwd=project, text=True))


def run(*args):
    print("rebase: " + " ".join(args), flush=True)
    subprocess.run(args, cwd=project, check=True)


def marketplace(sources, name):
    matches = [item for item in sources if item["name"] == name]
    if len(matches) != 1:
        raise ValueError(f"Marketplace missing or duplicated: {name}")
    return matches[0]


def snapshot(root):
    files = {}
    if not root.is_dir():
        return files
    for directory, children, names in os.walk(root, followlinks=False):
        here = Path(directory)
        children[:] = [name for name in children if name not in (".git", "__pycache__")
                       and not (here / name).is_symlink()]
        for name in names:
            path = here / name
            if path.is_symlink() or name == receipt_name or name.endswith((".pyc", ".pyo")):
                continue
            files[str(path.relative_to(root))] = (
                hashlib.sha256(path.read_bytes()).hexdigest(), path.stat().st_mode & 0o111
            )
    return files


def installed_plugins(client, market):
    if client == "codex":
        return read_json("codex", "plugin", "list", "--marketplace", market, "--json")["installed"]
    return read_json("claude", "plugin", "list", "--json")


def cache_path(client, plugin):
    if client == "codex":
        base = Path(os.environ.get("CODEX_HOME", str(Path.home() / ".codex"))) / "plugins/cache"
        cache = base / plugin["marketplaceName"] / plugin["name"] / plugin["version"]
    else:
        base = Path(os.environ.get("CLAUDE_CONFIG_DIR", str(Path.home() / ".claude"))) / "plugins/cache"
        cache = Path(plugin["installPath"])
    if cache.is_symlink() or base.resolve() not in cache.resolve().parents:
        raise ValueError(f"Unexpected plugin cache location: {cache}")
    return cache


def save_receipt(cache, digest):
    fd, temporary = tempfile.mkstemp(prefix=".mds-rebase-", dir=cache)
    try:
        with os.fdopen(fd, "w") as output:
            json.dump({"catalog_entry": digest}, output)
        os.replace(temporary, cache / receipt_name)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


def refresh_claude_cache(package, cache, expected):
    # Claude's version check skips both changed files and missing caches when
    # the version is unchanged. Repair only this local package's cache payload;
    # retain generated directory symlinks and Python bytecode caches.
    cache.mkdir(parents=True, exist_ok=True)
    previous = snapshot(cache)
    for relative in previous.keys() - expected.keys():
        (cache / relative).unlink()
    for relative, digest in expected.items():
        if previous.get(relative) == digest:
            continue
        destination = cache / relative
        parent = destination.parent.resolve()
        if parent != cache.resolve() and cache.resolve() not in parent.parents:
            raise ValueError(f"Cache directory symlink escapes plugin: {destination.parent}")
        destination.parent.mkdir(parents=True, exist_ok=True)
        fd, temporary = tempfile.mkstemp(prefix=".mds-rebase-", dir=destination.parent)
        os.close(fd)
        try:
            shutil.copy2(package / relative, temporary)
            os.replace(temporary, destination)
        finally:
            if os.path.exists(temporary):
                os.unlink(temporary)


for client in ("codex", "claude"):
    if not shutil.which(client):
        continue
    try:
        catalog_path = ".agents/plugins/marketplace.json" if client == "codex" else ".claude-plugin/marketplace.json"
        catalog = json.loads((project / catalog_path).read_text())
        market = catalog["name"]
        entries = {item["name"] + "@" + market: item for item in catalog["plugins"]}
        installed = installed_plugins(client, market)
        targets = []
        for plugin in installed:
            identity = plugin["pluginId"] if client == "codex" else plugin["id"]
            if identity not in entries or not plugin["enabled"]:
                continue
            if client == "claude" and (plugin["scope"] not in ("user", "project", "local")
                    or (plugin["scope"] != "user" and Path(plugin["projectPath"]).resolve() != project)):
                continue
            entry = entries[identity]
            relative = entry["source"]["path"] if client == "codex" else entry["source"]
            package = (project / relative).resolve()
            if project not in package.parents or not package.is_dir():
                raise ValueError(f"Invalid local plugin source: {package}")
            targets.append((identity, plugin, package, entry))
        if not targets:
            continue
        if client == "codex":
            sources = read_json("codex", "plugin", "marketplace", "list", "--json")["marketplaces"]
            if Path(marketplace(sources, market)["root"]).resolve() != project:
                raise ValueError("Codex marketplace points at another checkout")
            legacy_market = False
        else:
            sources = read_json("claude", "plugin", "marketplace", "list", "--json")
            location = Path(marketplace(sources, market)["installLocation"]).resolve()
            legacy_market = location == project / ".claude/marketplace"
            if not legacy_market and location != project:
                raise ValueError("Claude marketplace points at another checkout")
        market_ready = False
    except (subprocess.CalledProcessError, OSError, ValueError, KeyError) as error:
        print(f"rebase: {client}: {error}", file=sys.stderr)
        failed = True
        continue

    for identity, plugin, package, entry in targets:
        try:
            cache = cache_path(client, plugin)
            expected = snapshot(package)
            digest = hashlib.sha256(json.dumps(entry, sort_keys=True).encode()).hexdigest()
            receipt = cache / receipt_name
            if receipt.is_symlink():
                raise ValueError(f"Unexpected receipt symlink: {receipt}")
            catalog_changed = receipt.is_file() and json.loads(receipt.read_text())["catalog_entry"] != digest
            if snapshot(cache) == expected and not catalog_changed and not legacy_market:
                if not receipt.is_file():
                    save_receipt(cache, digest)
                continue
            if client == "codex":
                run("codex", "plugin", "add", identity)
            else:
                if not market_ready:
                    if legacy_market:
                        run("claude", "plugin", "marketplace", "add", str(project))
                    else:
                        run("claude", "plugin", "marketplace", "update", market)
                    market_ready = True
                run("claude", "plugin", "update", identity, "--scope", plugin["scope"])
            fresh = [item for item in installed_plugins(client, market)
                     if (item["pluginId"] if client == "codex" else item["id"]) == identity
                     and (client == "codex" or (item["scope"] == plugin["scope"]
                          and (plugin["scope"] == "user" or Path(item["projectPath"]).resolve() == project)))]
            if len(fresh) != 1:
                raise ValueError(f"Installed plugin identity changed: {identity}")
            cache = cache_path(client, fresh[0])
            if client == "claude" and snapshot(cache) != expected:
                refresh_claude_cache(package, cache, expected)
                print(f"rebase: восстановлена локальная копия {identity}")
            if snapshot(cache) != expected:
                raise ValueError(f"Plugin cache still differs from source: {identity}")
            save_receipt(cache, digest)
            updated += 1
        except (subprocess.CalledProcessError, OSError, ValueError, KeyError) as error:
            print(f"rebase: {client}: {error}", file=sys.stderr)
            failed = True

if updated:
    print(f"rebase: обновлено плагинов: {updated}. Перезапустите Codex/Claude, чтобы применить изменения.")
elif not failed:
    print("rebase: плагины не изменились.")
if failed:
    print("rebase: Arc успешно обновлён; обновление плагинов завершилось с ошибками.", file=sys.stderr)
    sys.exit(2)
PY
}
