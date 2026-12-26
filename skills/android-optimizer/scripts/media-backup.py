#!/usr/bin/env python3
"""Copia midia do Android para o PC com retomada e verificacao por tamanho.

Uso:
  python media-backup.py --serial SERIAL --dest PASTA [--dirs DCIM Pictures ...] [--verify-only]
  python media-backup.py --serial SERIAL --dest PASTA --delete-verified

Comportamento:
  - Lista os arquivos no aparelho (caminho + tamanho) e compara com o destino.
  - Copia pasta por pasta so o que falta ou esta incompleto; se o USB cair, rode de novo.
  - Nunca apaga nada sozinho. --delete-verified remove do aparelho SOMENTE os arquivos
    cujo tamanho no destino e identico, e so deve ser usado depois da confirmacao da pessoa.
  - Usa /storage/emulated/0 (o atalho /sdcard faz o find retornar 0 arquivos).
Requer: adb no PATH ou em %LOCALAPPDATA%/Android/Sdk/platform-tools.
"""
import argparse, collections, os, shutil, subprocess, sys

ROOT = "/storage/emulated/0"
DEFAULT_DIRS = ["DCIM", "Pictures", "Movies", "Music", "Podcasts", "Download",
                "Ringtones", "Notifications", "Alarms", "Recordings"]


def find_adb():
    found = shutil.which("adb")
    if found:
        return found
    local = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Android", "Sdk",
                         "platform-tools", "adb.exe")
    return local if os.path.exists(local) else sys.exit("adb nao encontrado")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--serial", required=True)
    ap.add_argument("--dest", required=True)
    ap.add_argument("--dirs", nargs="*", default=DEFAULT_DIRS,
                    help="pastas relativas a /storage/emulated/0 (ex.: Android/media)")
    ap.add_argument("--verify-only", action="store_true")
    ap.add_argument("--delete-verified", action="store_true")
    a = ap.parse_args()
    adb_bin = find_adb()

    def adb(*args):
        return subprocess.run([adb_bin, "-s", a.serial, *args], capture_output=True,
                              text=True, encoding="utf-8", errors="replace")

    def lpath(rp):
        return os.path.join(a.dest, *rp[len(ROOT) + 1:].split("/"))

    files = {}
    for d in a.dirs:
        r = adb("shell", f"find '{ROOT}/{d}' -type f -print0 2>/dev/null | xargs -0 -r stat -c '%s|%n'")
        if "Argument list too long" in r.stderr or r.returncode not in (0, 1):
            sys.exit(f"Falha ao listar {d}: {r.stderr.strip()[:300]}")
        for line in r.stdout.splitlines():
            if "|" in line:
                size, path = line.split("|", 1)
                files[path.strip()] = int(size)
    if not files:
        sys.exit("Nenhum arquivo listado: aparelho desconectado ou nao autorizado?")
    print(f"aparelho: {len(files)} arquivos, {sum(files.values())/1e9:.1f} GB")

    def pending():
        return [p for p, s in files.items()
                if not os.path.isfile(lpath(p)) or os.path.getsize(lpath(p)) != s]

    bad = pending()
    print(f"faltando ou incompletos: {len(bad)}")

    if bad and not (a.verify_only or a.delete_verified):
        bydir = collections.defaultdict(list)
        for p in bad:
            bydir[p.rsplit("/", 1)[0]].append(p)
        for i, (d, ps) in enumerate(sorted(bydir.items()), 1):
            ld = os.path.dirname(lpath(d + "/x"))
            os.makedirs(ld, exist_ok=True)
            if len(ps) > 20:
                adb("pull", "-a", d + "/.", ld)
            else:
                for p in ps:
                    adb("pull", "-a", p, lpath(p))
            print(f"[{i}/{len(bydir)}] {d} ({len(ps)})", flush=True)
        bad = pending()
        print(f"apos a copia, faltando: {len(bad)}")

    if bad:
        out = os.path.join(a.dest, "_faltando.txt")
        with open(out, "w", encoding="utf-8") as f:
            f.write("\n".join(bad))
        print(f"INCOMPLETO. Lista em {out}. Rode de novo para retomar.")
        if a.delete_verified:
            print("Nada sera apagado enquanto houver arquivos nao verificados.")
        sys.exit(1)

    print("VERIFICADO: todos os arquivos tem tamanho identico no destino.")
    if a.delete_verified:
        paths = list(files)
        for i in range(0, len(paths), 100):
            chunk = paths[i:i + 100]
            adb("shell", "rm -f " + " ".join("'" + p.replace("'", "'\\''") + "'" for p in chunk))
        left = sum(1 for d in a.dirs
                   for _ in adb("shell", f"find '{ROOT}/{d}' -type f 2>/dev/null").stdout.splitlines())
        print(f"Apagados do aparelho. Arquivos restantes nessas pastas: {left}")


if __name__ == "__main__":
    main()
