# cases/12_secure_notes.x — 用 @rxlang/openssl 做 AES-GCM 加密笔记存取
# 安装：xen add @rxlang/openssl
import openssl
import json

def make_key(passphrase):
    return openssl.pbkdf2(passphrase, "x.skills-fixed-salt", 1000, 32)

def seal(key, note):
    nonce = openssl.rand_bytes(12)
    ct = openssl.aes_gcm_encrypt(key, nonce, json.dumps(note))
    return {"nonce": openssl.hex_encode(nonce), "ct": openssl.hex_encode(ct)}

def unseal(key, record):
    ct = openssl.hex_decode(record["ct"])
    nonce = openssl.hex_decode(record["nonce"])
    return json.loads(openssl.aes_gcm_decrypt(key, nonce, ct).decode())

key = make_key("correct horse battery staple")
note = {"title": "secret", "body": "你好，加密笔记"}
rec = seal(key, note)
assert unseal(key, rec) == note
assert openssl.hex_encode(rec["ct"]) != json.dumps(note)

# 篡改密文会导致 AEAD 认证失败
tampered = {"nonce": rec["nonce"], "ct": rec["ct"] + "00"}
failed = False
try:
    unseal(key, tampered)
except OSError:
    failed = True
assert failed
print("12_secure_notes OK")
