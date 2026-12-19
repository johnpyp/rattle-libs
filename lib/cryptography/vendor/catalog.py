"""The SHA-256 target stays independent of these optional algorithm groups."""

GROUPS = {
    "common": ["ct_eq", "zeroize_avx", "mcdt_enter"],
    "sha2": [
        "sha224_init",
        "sha224_finalize_avx2",
        "sha224_digest_avx2",
        "sha512_224_init",
        "sha512_224_finalize_avx2",
        "sha512_224_digest_avx2",
        "sha512_256_init",
        "sha512_256_finalize_avx2",
        "sha512_256_digest_avx2",
        "sha384_init",
        "sha512_init",
        "sha512_update_avx2",
        "sha384_finalize_avx2",
        "sha384_digest_avx2",
        "sha512_finalize_avx2",
        "sha512_digest_avx2",
        "hkdf_key",
        "hkdf_extract",
        "hkdf_expand",
    ],
    "aead": [
        "aes_gcm_init",
        "aes_gcm_init_aesni",
        "aes_gcm_prepare",
        "aes_gcm_prepare_pclmul_avx",
        "aes_gcm_seal_contiguous_prepared",
        "aes_gcm_seal_contiguous_prepared_aesni_pclmul_avx",
        "aes_gcm_open_prepared",
        "aes_gcm_open_prepared_aesni_pclmul_avx",
        "aes_expand_key",
        "aes_expand_key_aesni",
        "aes_ccm_seal",
        "aes_ccm_open",
        "aes_ccm_seal_aesni",
        "aes_ccm_open_aesni",
        "aes_gcm_siv_seal_avx2",
        "aes_gcm_siv_open_avx2",
        "aes_gcm_siv_seal_aesni_pclmul_avx",
        "aes_gcm_siv_open_aesni_pclmul_avx",
        "chacha20_poly1305_seal_avx2",
        "chacha20_poly1305_open_avx2",
    ],
    "curve25519": [
        "x25519_base",
        "x25519_base_adx",
        "x25519_exchange",
        "x25519_exchange_adx",
        "ed25519_verify_avx2",
        "ed25519_key_pair_avx2",
        "ed25519_sign_expanded_avx2",
    ],
    "curve448": [
        "x448_base",
        "x448_exchange",
        "ed448_public_key",
        "ed448_sign_cached",
        "ed448_verify",
    ],
    "ecdsa": [
        name
        for curve, variant in (("p256", ""), ("p384", "_avx2"), ("p521", "_avx2"))
        for name in (
            f"ecdsa_{curve}_verify{variant}",
            f"ecdsa_{curve}_sign{variant}",
            f"ecdh_{curve}{variant}",
            f"ec_{curve}_public_key{variant}",
            f"ec_{curve}_validate_public_key",
            f"ec_{curve}_compress_public_key",
            f"ec_{curve}_decompress_public_key",
        )
    ],
    "rsa": [
        "rsa_public_precompute",
        "rsa_check_key",
        "rsa_private_precompute",
        "rsa_pkcs1_verify_precomputed",
        "rsa_pkcs1_sign_precomputed",
        "rsa_pss_verify_precomputed",
        "rsa_pss_sign_precomputed",
        "VG_MD_HASH_SHA256_AVX2",
        "VG_MD_HASH_SHA384_AVX2",
        "VG_MD_HASH_SHA512_AVX2",
    ],
    "hashes": [
        "blake2b_init",
        "blake2b_update_avx2",
        "blake2b_finalize_avx2",
        "blake2s_init",
        "blake2s_update_avx",
        "blake2s_finalize_avx",
        "shake128_update",
        "shake128_finalize",
        "shake128_squeeze",
        "shake256_finalize",
        "shake256_squeeze",
    ],
    "password": ["argon2_blake2b_avx2_g_avx2", "scrypt_avx2"],
    "mldsa": [
        f"mldsa{bits}_{name}"
        for bits in (44, 65, 87)
        for name in ("keygen_avx2", "pk_tr", "sign_message_avx2", "verify_message_cached_avx2")
    ],
    "mlkem": [
        "mlkem768_check_ek_avx2",
        "mlkem768_encaps_avx2",
        "mlkem768_keygen_matrix_avx2",
        "mlkem768_decaps_matrix_avx2",
        "mlkem1024_check_ek_avx2",
        "mlkem1024_encaps_avx2",
        "mlkem1024_keygen_matrix_avx2",
        "mlkem1024_decaps_matrix_avx2",
    ],
}

for bits in (224, 256, 384, 512):
    GROUPS["hashes"].extend([f"sha3_{bits}_update", f"sha3_{bits}_finalize"])
for variant in ("sha256_shani", "sha256_avx2", "sha384_avx2", "sha512_avx2"):
    algorithm, cpu = variant.split("_")
    GROUPS["sha2"].extend(
        [
            f"hmac_{algorithm}_init_{cpu}",
            f"hmac_{algorithm}_finalize_{cpu}",
            f"VG_HMAC_{variant.upper()}",
        ]
    )
    GROUPS["password"].append("pbkdf2_hmac_" + variant)
