"""Real MobileLab smoke test in an isolated project, with two cold restarts."""
import os
import re
import shutil
import socket
import subprocess
import tempfile
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    executable = shutil.which(os.getenv("MOBILELAB_BIN", "mobilelab"))
    if not executable:
        raise SystemExit("Configura MOBILELAB_BIN con el CLI de MobileLab 1.1.0.")
    executable = str(Path(executable).resolve())
    with tempfile.TemporaryDirectory(prefix="tinta-") as tmp:
        folder = Path(tmp)
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        url = f"http://127.0.0.1:{port}"
        cfg = (ROOT / "mobilelab.yaml").read_text()
        cfg, replacements = re.subn(r"(?m)^  port: \d+$", f"  port: {port}", cfg)
        cfg = re.sub(r"(?m)^  host: .+$", "  host: 127.0.0.1", cfg)
        if replacements != 1:
            raise RuntimeError("No se pudo aislar el puerto")
        (folder / "mobilelab.yaml").write_text(cfg)
        (folder / "mobilelab/seeds").mkdir(parents=True)
        for filename in ("mobilelab/data.yaml", "mobilelab/seeds/swatches.json"):
            shutil.copyfile(ROOT / filename, folder / filename)
        local = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        for phase in ("write", "restart", "deleted"):
            proc = subprocess.Popen([executable, "start", "--headless"], cwd=folder,
                                    stdout=subprocess.DEVNULL)
            try:
                deadline = time.monotonic() + 15
                while True:
                    if proc.poll() is not None or time.monotonic() > deadline:
                        raise RuntimeError("El servicio no respondió")
                    try:
                        with local.open(url + "/api/swatches", timeout=1) as res:
                            if res.status == 200:
                                break
                    except OSError:
                        time.sleep(0.1)
                subprocess.run(["dart", "tool/probe.dart", url, phase], cwd=ROOT,
                               env=dict(os.environ, no_proxy="127.0.0.1", NO_PROXY="127.0.0.1"),
                               check=True, timeout=45)
                if not (folder / "mobilelab/data.db").is_file():
                    raise RuntimeError("Falta la base SQLite")
            finally:
                proc.terminate()
                try:
                    proc.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
        print("OK · CRUD del adaptador Dart y persistencia tras dos reinicios")


if __name__ == "__main__":
    main()
