#!/usr/bin/env python3
"""Affiche l'empreinte SHA-256 (hex minuscules) du certificat signataire d'un APK.

Lit directement le bloc de signature APK v2/v3 (format documenté par Android), sans dépendre
du format de sortie d'apksigner, qui varie selon les versions des build-tools. La validité
cryptographique de la signature reste vérifiée par `apksigner verify` (code de retour).
Usage : apk_cert_sha256.py fichier.apk
"""
import hashlib
import struct
import sys

V2_ID = 0x7109871A
V3_ID = 0xF05368C0


def signing_block(data):
    eocd = data.rfind(b"PK\x05\x06")
    if eocd < 0:
        raise ValueError("fin de répertoire central introuvable")
    cd_offset = struct.unpack_from("<I", data, eocd + 16)[0]
    if data[cd_offset - 16:cd_offset] != b"APK Sig Block 42":
        raise ValueError("bloc de signature APK absent (APK non signé en v2/v3)")
    size = struct.unpack_from("<Q", data, cd_offset - 24)[0]
    start = cd_offset - (size + 8)
    pairs = {}
    pos = start + 8
    end = cd_offset - 24
    while pos < end:
        length = struct.unpack_from("<Q", data, pos)[0]
        pid = struct.unpack_from("<I", data, pos + 8)[0]
        pairs[pid] = data[pos + 12:pos + 8 + length]
        pos += 8 + length
    return pairs


def prefixed(buf, pos):
    n = struct.unpack_from("<I", buf, pos)[0]
    return buf[pos + 4:pos + 4 + n], pos + 4 + n


def first_certificates(scheme_block):
    signers, _ = prefixed(scheme_block, 0)
    signer, _ = prefixed(signers, 0)
    signed_data, _ = prefixed(signer, 0)
    _digests, pos = prefixed(signed_data, 0)
    certs, _ = prefixed(signed_data, pos)
    out, p = [], 0
    while p < len(certs):
        cert, p = prefixed(certs, p)
        out.append(cert)
    return out


def main():
    data = open(sys.argv[1], "rb").read()
    pairs = signing_block(data)
    block = pairs.get(V3_ID) or pairs.get(V2_ID)
    if block is None:
        raise SystemExit("aucune signature v2/v3")
    print(hashlib.sha256(first_certificates(block)[0]).hexdigest())


if __name__ == "__main__":
    main()
