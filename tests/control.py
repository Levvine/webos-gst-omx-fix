"""Exercise the actual shell controller with file-backed mount doubles."""
from pathlib import Path
import hashlib, subprocess, tempfile

root = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as tmp:
    d = Path(tmp)
    target = d / 'target'
    plugin = d / 'libgstomx.so'
    info = d / 'mountinfo'
    info.touch()
    target.write_bytes(b'stock')
    plugin.write_bytes(b'fixed')
    (d / 'target.conf').write_text('STOCK=' + hashlib.sha256(b'stock').hexdigest()
        + '\nFIXED=' + hashlib.sha256(b'fixed').hexdigest() + '\n')
    script = (root / 'system/control.sh').read_text()
    for old, new in [('/var/lib/webos-gst-omx-fix', d),
                     ('/usr/lib/gstreamer-1.0/libgstomx.so', target),
                     ('/proc/self/mountinfo', info), ('/run/webos-gst-omx-fix.lock', d / 'lock')]:
        script = script.replace(old, str(new))
    doubles = """
id() { echo 0; }
mount() {
    mv "$target" "$base/stock"
    ln "$plugin" "$target"
    echo "1 2 3 4 $target" > "$base/mountinfo"
}
umount() {
    mv "$base/stock" "$target"
    : > "$base/mountinfo"
}
"""
    script = script.replace('case "${1:-}"', doubles + 'case "${1:-}"')
    def check(action, expected, ok=True):
        result = subprocess.run(['sh', '-c', script, 'test', action], capture_output=True, text=True)
        assert (result.returncode == 0) == ok and expected in result.stdout + result.stderr, result

    check('status', 'ready')
    check('enable', 'active')
    check('enable', 'active')
    check('disable', 'ready')
    check('disable', 'ready')
    info.write_text(f'1 2 3 4 {target}\n')
    check('disable', 'conflict', False)
    check('enable', 'conflict', False)
    info.write_text('')
    plugin.write_bytes(b'corrupt')
    check('enable', 'invalid', False)
    target.write_bytes(b'new firmware')
    check('enable', 'unsupported', False)
    print('Controller checks passed')
