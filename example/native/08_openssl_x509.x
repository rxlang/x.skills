# 非标准库 @rxlang/openssl：密钥生成、签名验签与自签证书
import openssl

keys = openssl.key_generate("rsa", 2048)
sig = openssl.key_sign(keys["private_pem"], "hello", "sha256")
assert openssl.key_verify(keys["public_pem"], "hello", sig) == True
assert openssl.key_verify(keys["public_pem"], "tampered", sig) == False

cert = openssl.cert_self_signed("x.skills.local", 365)
info = openssl.x509_info(cert["cert_pem"])
assert info != None and "subject" in info
print("08_openssl_x509 OK")
