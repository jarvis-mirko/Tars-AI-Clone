import os, sys, subprocess, pathlib

ROOT = pathlib.Path(__file__).resolve().parent

def has_x():
    return "DISPLAY" in os.environ and os.path.exists("/tmp/.X11-unix/X0")

if has_x():
    subprocess.run(["pkill","-x","xterm"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    # xterm optional starten – nur wenn du es wirklich brauchst:
    # subprocess.Popen(["xterm","-hold","-e", f"{sys.executable}", str(ROOT/"src/app.py")], cwd=str(ROOT))
else:
    # headless fallback
    subprocess.run([sys.executable, str(ROOT/"src/app.py")], cwd=str(ROOT))

