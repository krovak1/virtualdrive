#!/usr/bin/env python3
"""Sestaví .deb bez dpkg-deb (jen Python 3).  Použití: mkdeb.py <staging> <výstup.deb>

<staging> obsahuje složku DEBIAN/ (control, md5sums, postinst, ...) a strom souborů (usr/...).
"""
import io, os, sys, tarfile, time


def make_tar(root, names):
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz", format=tarfile.GNU_FORMAT) as tar:
        def norm(ti):
            ti.uid = ti.gid = 0
            ti.uname = ti.gname = "root"
            return ti
        tar.add(root, arcname=".", recursive=False, filter=norm)
        for n in names:
            tar.add(os.path.join(root, n), arcname="./" + n, recursive=False, filter=norm)
    return buf.getvalue()


def walk(root):
    out = []
    for d, dirs, files in os.walk(root):
        dirs.sort()
        rel = os.path.relpath(d, root)
        if rel != ".":
            out.append(rel)
        out += [os.path.join(rel, f) if rel != "." else f for f in sorted(files)]
    return out


def ar_member(name, data, mode="100644"):
    hdr = (name.ljust(16) + str(int(time.time())).ljust(12) + "0".ljust(6) + "0".ljust(6)
           + mode.ljust(8) + str(len(data)).ljust(10) + "`\n").encode()
    return hdr + data + (b"\n" if len(data) % 2 else b"")


def main(stage, out):
    ctl_dir = os.path.join(stage, "DEBIAN")
    ctl_files = sorted(os.listdir(ctl_dir))
    control = io.BytesIO()
    with tarfile.open(fileobj=control, mode="w:gz", format=tarfile.GNU_FORMAT) as tar:
        for n in ctl_files:
            ti = tar.gettarinfo(os.path.join(ctl_dir, n), arcname="./" + n)
            ti.uid = ti.gid = 0
            ti.uname = ti.gname = "root"
            with open(os.path.join(ctl_dir, n), "rb") as f:
                tar.addfile(ti, f)
    data_names = [n for n in walk(stage) if not (n == "DEBIAN" or n.startswith("DEBIAN/"))]
    with open(out, "wb") as f:
        f.write(b"!<arch>\n")
        f.write(ar_member("debian-binary", b"2.0\n"))
        f.write(ar_member("control.tar.gz", control.getvalue()))
        f.write(ar_member("data.tar.gz", make_tar(stage, data_names)))


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    main(sys.argv[1], sys.argv[2])
