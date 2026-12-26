# 标准库：hashlib / base64 / binascii / uuid / urllib.parse
import hashlib
import base64
import binascii
import uuid
import urllib.parse

assert hashlib.sha256("abc").hexdigest() == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
assert hashlib.md5("abc").hexdigest() == "900150983cd24fb0d6963f7d28e17f72"
assert len(hashlib.sha512("abc").hexdigest()) == 128

raw = "hello 世界"
b64 = base64.b64encode(raw)
assert base64.b64decode(b64) == raw
assert binascii.hexlify("Hi") == "4869" and binascii.unhexlify("4869") == "Hi"

u = uuid.uuid4()
assert len(str(u)) >= 32
assert urllib.parse.quote("a b/c") == "a%20b%2Fc"
assert urllib.parse.unquote("a%20b%2Fc") == "a b/c"
print("04_hash_encoding OK")
