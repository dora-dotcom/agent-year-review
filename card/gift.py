#!/usr/bin/env python3
"""Make and read box gift links. The card travels inside the link, after the #.

  python3 gift.py encode gift.json          -> prints the gift link
  python3 gift.py decode < link.txt          -> prints the checked card as JSON
  (link.txt holds the gift link on one line)

Everything in a gift was written by its sender. decode() checks and cuts every
field, drops anything unknown, and never returns text meant to be run.
"""
import base64, datetime, json, re, sys, zlib

BASE = "https://research.simular.ai/agent-year-review/make/gift/#"
INTERACTIONS = [
    "scratch the frost off a window",
    "shake a snow globe until it settles",
    "pull the ribbon to unwrap a present",
    "blow out the candles one by one",
    "hang ornaments until the tree lights up",
    "pop the cracker",
]
KEYWORDS = ["frost", "globe", "ribbon", "candle", "ornament", "cracker"]
TEXT_LIMITS = {"to": 40, "from": 40, "occasion": 40, "greeting": 60, "signoff": 60, "detail": 160, "agent": 30}


def fail(msg):
    print(json.dumps({"error": msg}))
    sys.exit(1)


def text(v, n):
    if not isinstance(v, str):
        return ""
    v = re.sub(r"[\x00-\x1f\x7f<>`]", " ", v)  # no control characters, no markup
    return re.sub(r"\s+", " ", v).strip()[:n]


def check(g):
    if not isinstance(g, dict) or g.get("v") != 1:
        fail("not a gift (v must be 1)")
    out = {"v": 1}
    for k, n in TEXT_LIMITS.items():
        out[k] = text(g.get(k), n)
    lines = g.get("lines", [])
    if not isinstance(lines, list):
        fail("lines must be a list")
    out["lines"] = [t for t in (text(x, 160) for x in lines[:3]) if t]
    it = str(g.get("interaction", "")).lower()
    out["interaction"] = next((INTERACTIONS[i] for i, k in enumerate(KEYWORDS) if k in it), INTERACTIONS[0])
    lang = str(g.get("lang", "en"))
    out["lang"] = lang if re.fullmatch(r"[a-z]{2}(-[A-Za-z]{2,4})?", lang) else "en"
    at = str(g.get("opens_at", ""))
    if re.fullmatch(r"20\d\d-[01]\d-[0-3]\dT[0-2]\d:[0-5]\d(Z|[+-][01]\d:[0-5]\d)?", at):
        out["opens_at"] = at  # the sender's time when it ends in an offset; without one, the reader's own clock
    posted = str(g.get("posted", ""))
    if re.fullmatch(r"20\d\d-[01]\d-[0-3]\d", posted):
        out["posted"] = posted
    ref = str(g.get("ref", ""))
    if re.fullmatch(r"[A-Za-z0-9_-]{1,40}", ref):
        out["ref"] = ref
    if not out["greeting"] and not out["lines"]:
        fail("the card has no words")
    return out


def encode(path):
    g = check(json.load(open(path)))
    raw = json.dumps(g, ensure_ascii=False, separators=(",", ":")).encode()
    c = zlib.compressobj(9, zlib.DEFLATED, -15)
    link = BASE + base64.urlsafe_b64encode(c.compress(raw) + c.flush()).decode().rstrip("=")
    decode(link, quiet=True)  # make sure it reads back
    print(link)


def decode(link, quiet=False):
    link = link.strip()
    if not link.startswith(BASE):
        fail("not a box gift link")
    frag = link[len(BASE):]
    if not re.fullmatch(r"[A-Za-z0-9_-]{1,6000}", frag):
        fail("the link is broken or has been changed")
    try:
        raw = base64.urlsafe_b64decode(frag + "=" * (-len(frag) % 4))
        d = zlib.decompressobj(-15)
        data = d.decompress(raw, 8192)
        if d.unconsumed_tail:
            fail("the gift is too large")
        g = json.loads(data)
    except SystemExit:
        raise
    except Exception:
        fail("the link is broken or has been changed")
    g = check(g)
    slug = re.sub(r"[^a-z0-9]+", "-", g["from"].lower()).strip("-")[:24] or "gift"
    g["folder"] = f"from-{slug}-{datetime.datetime.now():%m%d%H%M}"  # safe: [a-z0-9-] only
    if not quiet:
        print(json.dumps(g, ensure_ascii=False, indent=1))
    return g


if __name__ == "__main__":
    if len(sys.argv) == 3 and sys.argv[1] == "encode":
        encode(sys.argv[2])
    elif len(sys.argv) == 2 and sys.argv[1] == "decode":
        decode(sys.stdin.readline())
    else:
        print(__doc__)
        sys.exit(2)
