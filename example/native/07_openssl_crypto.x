# 非标准库 @rxlang/openssl：hash / hmac / hkdf / pbkdf2 / AES-GCM
# 安装：xen add @rxlang/openssl
import openssl

assert openssl.hash("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
assert openssl.hash("abc", "sha512")[:4] == "ddaf"
assert openssl.hmac("data", "key", "sha256") == openssl.hmac("data", "key")

key = openssl.hkdf("ikm", "salt", "ctx", 32)
assert len(key) == 32
dk = openssl.pbkdf2("password", "salt", 1000, 32)
assert len(dk) == 32

# AES-256-GCM 加解密（密钥 32B，nonce 12B）
nonce = openssl.rand_bytes(12)
ct = openssl.aes_gcm_encrypt(key, nonce, "secret message")
assert ct.decode() != "secret message"
pt = openssl.aes_gcm_decrypt(key, nonce, ct)
assert pt.decode() == "secret message"
print("07_openssl_crypto OK")
