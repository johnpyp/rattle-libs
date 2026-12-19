# Generated from verified-garbage-asm-x86_64-0.1.1 by vendor/import_groups.py. See vendor/LICENSE.
.intel_syntax noprefix
.text

# src/mldsa44.rs  vg_mldsa44_keygen_avx2
.p2align 6
.globl vg_mldsa44_keygen_avx2
.hidden vg_mldsa44_keygen_avx2
.type vg_mldsa44_keygen_avx2, @function
vg_mldsa44_keygen_avx2:
.base64 "SI1kJKg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot4_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_row_pack_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJFA="
call rattle_vg_mldsa__vg_mldsa44_keygen_shared
.base64 "SI1kJFjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jWQkiMX+f0QkWMX+f0QkOMX+f0QkGPMPf0QkCEyJHCRIjWQkeEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa44_keygen_avx2, . - vg_mldsa44_keygen_avx2

# src/mldsa44.rs  vg_mldsa44_pk_tr
.p2align 6
.globl vg_mldsa44_pk_tr
.hidden vg_mldsa44_pk_tr
.type vg_mldsa44_pk_tr, @function
vg_mldsa44_pk_tr:
.base64 "SImaSAMAAEiJqlADAABMiaJYAwAATImqYAMAAEyJsmgDAABMibpwAwAASInTSYn8SYn1Qb8BAAAAMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4"
.base64 "SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJ"
.base64 "g8AAAABIid9Ig8cAvogAAAAx0kyJ4UiDwQBBuCAFAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfSIPHAL6IAAAAulgAAAC5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfSIPHAL6IAAAAMdJMielIg8EAQbhAAAAASYnZSYHByAAAAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAZg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP"
.base64 "79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJOjzD39EJAhMiRwkSI1kJBhIjWQkCDHAMckx0jH2Mf9FMcBFMclFMdLD"
.size vg_mldsa44_pk_tr, . - vg_mldsa44_pk_tr

# src/mldsa44.rs  vg_mldsa44_sign_message_avx2
.p2align 6
.globl vg_mldsa44_sign_message_avx2
.hidden vg_mldsa44_sign_message_avx2
.type vg_mldsa44_sign_message_avx2, @function
vg_mldsa44_sign_message_avx2:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItUJAhMi1wkELgAAAAAV1ZSUUFQQVJBUUFTUESIRCQBSIt8JAhIgccAMAEAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwAwAQC+iAAAALoAAAAASItMJEBIg8FAQbhAAAAATItMJAhJgcHIMAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByDABAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwcgwAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHIMAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAABIicK5HwAAAEyLRCQISYHAyDABAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6AAAAAEiLTCQISIHBSDMBAEG4QAAAAEyLTCQISYHByDABAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkgzAQBIi1QkEEiLTCQYTItEJAhBuQAAAAA="
call rattle_vg_mldsa__vg_mldsa44_sign_with_cache_avx2
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "xfnvwMXx78nF6e/SxeHv28XZ7+TF0e/txcnv9sXB7//EQTnvwMRBMe/JxEEp79LEQSHv28RBGe/kxEER7+3EQQnv9sRBAe//RTHbSI1kJPhMiRwkSI2kJPj+"
.base64 "///F/n+EJOgAAADF/n+EJMgAAADF/n+EJKgAAADF/n+EJIgAAADF/n9EJGjF/n9EJEjF/n9EJCjF/n9EJAhMiRwkSI2kJAgBAABIjWQkCInAMckx0jH2Mf9F"
.base64 "McBFMclFMdLD"
.size vg_mldsa44_sign_message_avx2, . - vg_mldsa44_sign_message_avx2

# src/mldsa44.rs  vg_mldsa44_verify_message_cached_avx2
.p2align 6
.globl vg_mldsa44_verify_message_cached_avx2
.hidden vg_mldsa44_verify_message_cached_avx2
.type vg_mldsa44_verify_message_cached_avx2, @function
vg_mldsa44_verify_message_cached_avx2:
.base64 "SI1kJIhIi4QkgAAAAEiJBCRIi4QkiAAAAEiJRCQI"
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot5_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJGg="
call rattle_vg_mldsa__vg_mldsa44_verify_message_cached_shared
.base64 "SI1kJHjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jaQkmP7//8X+f4QkSAEAAMX+f4QkKAEAAMX+f4QkCAEAAMX+f4Qk6AAAAMX+f4QkyAAAAMX+f4QkqAAAAMX+f4QkiAAAAMX+f0QkaMX+f0QkSMX+f0QkKMX+"
.base64 "f0QkCEyJHCRIjaQkaAEAAEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa44_verify_message_cached_avx2, . - vg_mldsa44_verify_message_cached_avx2

# src/mldsa65.rs  vg_mldsa65_keygen_avx2
.p2align 6
.globl vg_mldsa65_keygen_avx2
.hidden vg_mldsa65_keygen_avx2
.type vg_mldsa65_keygen_avx2, @function
vg_mldsa65_keygen_avx2:
.base64 "SI1kJKg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot5_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_row_pack_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJFA="
call rattle_vg_mldsa__vg_mldsa65_keygen_shared
.base64 "SI1kJFjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jWQkiMX+f0QkWMX+f0QkOMX+f0QkGPMPf0QkCEyJHCRIjWQkeEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa65_keygen_avx2, . - vg_mldsa65_keygen_avx2

# src/mldsa65.rs  vg_mldsa65_pk_tr
.p2align 6
.globl vg_mldsa65_pk_tr
.hidden vg_mldsa65_pk_tr
.type vg_mldsa65_pk_tr, @function
vg_mldsa65_pk_tr:
.base64 "SImaSAMAAEiJqlADAABMiaJYAwAATImqYAMAAEyJsmgDAABMibpwAwAASInTSYn8SYn1Qb8BAAAAMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4"
.base64 "SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJ"
.base64 "g8AAAABIid9Ig8cAvogAAAAx0kyJ4UiDwQBBuKAHAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfSIPHAL6IAAAAujAAAAC5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfSIPHAL6IAAAAMdJMielIg8EAQbhAAAAASYnZSYHByAAAAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAZg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP"
.base64 "79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJOjzD39EJAhMiRwkSI1kJBhIjWQkCDHAMckx0jH2Mf9FMcBFMclFMdLD"
.size vg_mldsa65_pk_tr, . - vg_mldsa65_pk_tr

# src/mldsa65.rs  vg_mldsa65_sign_message_avx2
.p2align 6
.globl vg_mldsa65_sign_message_avx2
.hidden vg_mldsa65_sign_message_avx2
.type vg_mldsa65_sign_message_avx2, @function
vg_mldsa65_sign_message_avx2:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItUJAhMi1wkELgAAAAAV1ZSUUFQQVJBUUFTUESIRCQBSIt8JAhIgccAlAEAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwCUAQC+iAAAALoAAAAASItMJEBIg8FAQbhAAAAATItMJAhJgcHIlAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByJQBAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwciUAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHIlAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAABIicK5HwAAAEyLRCQISYHAyJQBAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6AAAAAEiLTCQISIHBSJcBAEG4QAAAAEyLTCQISYHByJQBAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkiXAQBIi1QkEEiLTCQYTItEJAhBuQAAAAA="
call rattle_vg_mldsa__vg_mldsa65_sign_with_cache_avx2
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "xfnvwMXx78nF6e/SxeHv28XZ7+TF0e/txcnv9sXB7//EQTnvwMRBMe/JxEEp79LEQSHv28RBGe/kxEER7+3EQQnv9sRBAe//RTHbSI1kJPhMiRwkSI2kJPj+"
.base64 "///F/n+EJOgAAADF/n+EJMgAAADF/n+EJKgAAADF/n+EJIgAAADF/n9EJGjF/n9EJEjF/n9EJCjF/n9EJAhMiRwkSI2kJAgBAABIjWQkCInAMckx0jH2Mf9F"
.base64 "McBFMclFMdLD"
.size vg_mldsa65_sign_message_avx2, . - vg_mldsa65_sign_message_avx2

# src/mldsa65.rs  vg_mldsa65_verify_message_cached_avx2
.p2align 6
.globl vg_mldsa65_verify_message_cached_avx2
.hidden vg_mldsa65_verify_message_cached_avx2
.type vg_mldsa65_verify_message_cached_avx2, @function
vg_mldsa65_verify_message_cached_avx2:
.base64 "SI1kJIhIi4QkgAAAAEiJBCRIi4QkiAAAAEiJRCQI"
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot6_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJGg="
call rattle_vg_mldsa__vg_mldsa65_verify_message_cached_shared
.base64 "SI1kJHjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jaQkmP7//8X+f4QkSAEAAMX+f4QkKAEAAMX+f4QkCAEAAMX+f4Qk6AAAAMX+f4QkyAAAAMX+f4QkqAAAAMX+f4QkiAAAAMX+f0QkaMX+f0QkSMX+f0QkKMX+"
.base64 "f0QkCEyJHCRIjaQkaAEAAEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa65_verify_message_cached_avx2, . - vg_mldsa65_verify_message_cached_avx2

# src/mldsa87.rs  vg_mldsa87_keygen_avx2
.p2align 6
.globl vg_mldsa87_keygen_avx2
.hidden vg_mldsa87_keygen_avx2
.type vg_mldsa87_keygen_avx2, @function
vg_mldsa87_keygen_avx2:
.base64 "SI1kJKg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot7_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_row_pack_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJFA="
call rattle_vg_mldsa__vg_mldsa87_keygen_shared
.base64 "SI1kJFjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jWQkiMX+f0QkWMX+f0QkOMX+f0QkGPMPf0QkCEyJHCRIjWQkeEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa87_keygen_avx2, . - vg_mldsa87_keygen_avx2

# src/mldsa87.rs  vg_mldsa87_pk_tr
.p2align 6
.globl vg_mldsa87_pk_tr
.hidden vg_mldsa87_pk_tr
.type vg_mldsa87_pk_tr, @function
vg_mldsa87_pk_tr:
.base64 "SImaSAMAAEiJqlADAABMiaJYAwAATImqYAMAAEyJsmgDAABMibpwAwAASInTSYn8SYn1Qb8BAAAAMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4"
.base64 "SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJ"
.base64 "g8AAAABIid9Ig8cAvogAAAAx0kyJ4UiDwQBBuCAKAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfSIPHAL6IAAAAuggAAAC5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfSIPHAL6IAAAAMdJMielIg8EAQbhAAAAASYnZSYHByAAAAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAZg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP"
.base64 "79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJOjzD39EJAhMiRwkSI1kJBhIjWQkCDHAMckx0jH2Mf9FMcBFMclFMdLD"
.size vg_mldsa87_pk_tr, . - vg_mldsa87_pk_tr

# src/mldsa87.rs  vg_mldsa87_sign_message_avx2
.p2align 6
.globl vg_mldsa87_sign_message_avx2
.hidden vg_mldsa87_sign_message_avx2
.type vg_mldsa87_sign_message_avx2, @function
vg_mldsa87_sign_message_avx2:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItUJAhMi1wkELgAAAAAV1ZSUUFQQVJBUUFTUESIRCQBSIt8JAhIgccANAIAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwA0AgC+iAAAALoAAAAASItMJEBIg8FAQbhAAAAATItMJAhJgcHINAIA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByDQCAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwcg0AgA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHINAIA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAABIicK5HwAAAEyLRCQISYHAyDQCAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6AAAAAEiLTCQISIHBSDcCAEG4QAAAAEyLTCQISYHByDQCAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkg3AgBIi1QkEEiLTCQYTItEJAhBuQAAAAA="
call rattle_vg_mldsa__vg_mldsa87_sign_with_cache_avx2
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "xfnvwMXx78nF6e/SxeHv28XZ7+TF0e/txcnv9sXB7//EQTnvwMRBMe/JxEEp79LEQSHv28RBGe/kxEER7+3EQQnv9sRBAe//RTHbSI1kJPhMiRwkSI2kJPj+"
.base64 "///F/n+EJOgAAADF/n+EJMgAAADF/n+EJKgAAADF/n+EJIgAAADF/n9EJGjF/n9EJEjF/n9EJCjF/n9EJAhMiRwkSI2kJAgBAABIjWQkCInAMckx0jH2Mf9F"
.base64 "McBFMclFMdLD"
.size vg_mldsa87_sign_message_avx2, . - vg_mldsa87_sign_message_avx2

# src/mldsa87.rs  vg_mldsa87_verify_message_cached_avx2
.p2align 6
.globl vg_mldsa87_verify_message_cached_avx2
.hidden vg_mldsa87_verify_message_cached_avx2
.type vg_mldsa87_verify_message_cached_avx2, @function
vg_mldsa87_verify_message_cached_avx2:
.base64 "SI1kJIhIi4QkgAAAAEiJBCRIi4QkiAAAAEiJRCQI"
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot8_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SIlEJGg="
call rattle_vg_mldsa__vg_mldsa87_verify_message_cached_shared
.base64 "SI1kJHjF+e/AxfHvycXp79LF4e/bxdnv5MXR7+3Fye/2xcHv/8RBOe/AxEEx78nEQSnv0sRBIe/bxEEZ7+TEQRHv7cRBCe/2xEEB7/9FMdtIjWQk+EyJHCRI"
.base64 "jaQkmP7//8X+f4QkSAEAAMX+f4QkKAEAAMX+f4QkCAEAAMX+f4Qk6AAAAMX+f4QkyAAAAMX+f4QkqAAAAMX+f4QkiAAAAMX+f0QkaMX+f0QkSMX+f0QkKMX+"
.base64 "f0QkCEyJHCRIjaQkaAEAAEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_mldsa87_verify_message_cached_avx2, . - vg_mldsa87_verify_message_cached_avx2

# src/internal/vg_mldsa_ntt_avx2.rs  vg_mldsa_ntt_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_ntt_avx2, @function
rattle_vg_mldsa__vg_mldsa_ntt_avx2:
lea r9, [rip + rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2]
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2uAngfgTEYflu2MRCfVjbSIn6QbgIAAAAuAEAAAA="
20:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8AIuRAAAAA="
21:
.base64 "xf5vAsX+b4oAAgAAxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9+tnF/f7Bxf5/AsX+f5oAAgAASIPCIEiD"
.base64 "6QE="
jne 21b
.base64 "SIHCAAIAAEiD6AE="
jne 20b
.base64 "SIn6QbgQAAAAuAIAAAA="
22:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8AIuQgAAAA="
23:
.base64 "xf5vAsX+b4oAAQAAxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9+tnF/f7Bxf5/AsX+f5oAAQAASIPCIEiD"
.base64 "6QE="
jne 23b
.base64 "SIHCAAEAAEiD6AE="
jne 22b
.base64 "SIn6QbggAAAAuAQAAAA="
24:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8AIuQQAAAA="
25:
.base64 "xf5vAsX+b4qAAAAAxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9+tnF/f7Bxf5/AsX+f5qAAAAASIPCIEiD"
.base64 "6QE="
jne 25b
.base64 "SIHCgAAAAEiD6AE="
jne 24b
.base64 "SIn6QbhAAAAAuAgAAAA="
26:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8AIuQIAAAA="
27:
.base64 "xf5vAsX+b0pAxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9+tnF/f7Bxf5/AsX+f1pASIPCIEiD6QE="
jne 27b
.base64 "SIPCQEiD6AE="
jne 26b
.base64 "SIn6QbiAAAAAuBAAAAA="
28:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8AIuQEAAAA="
29:
.base64 "xf5vAsX+b0ogxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9+tnF/f7Bxf5/AsX+f1ogSIPCIEiD6QE="
jne 29b
.base64 "SIPCIEiD6AE="
jne 28b
.base64 "SIn6QbgAAQAAuRAAAAA="
210:
.base64 "xf5vIsX+b2ogxAF+bywBxEF9b+VJg8AgxONdRsUgxONdRs0xxf1w4fXEwnUozcTCXSjkxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMX9"
.base64 "+tnF/f7BxON9RuMgxON9Rusxxf5/IsX+f2ogSIPCQEiD6QE="
jne 210b
.base64 "SIn6QbgAAwAAuRAAAAA="
211:
.base64 "xf5vAsX+b0ogxAF+bywBxEF9b+VJg8Agxf1v0MX9bMHF7W3Rxf1vysX9cOH1xMJ1KM3Ewl0o5MTCdSjWxMJtKNfF9dTKxfVz0SDEwl0o1sTCbSjXxd3U4sX1"
.base64 "68zF/frZxf3+wcX9b8jF/WzDxfVty8X+fwLF/n9KIEiDwkBIg+kB"
jne 211b
.base64 "SIn6QbgABQAAuRAAAAA="
212:
.base64 "xf5vAsX+b1IgxAF+bywBxEF9cOX1SYPAIMX9cMDYxf1w0tjF/W/Ixf1swsX1bcrF/XDh9cTCdSjNxMJdKOTEwnUo1sTCbSjXxfXUysX1c9EgxMJdKNbEwm0o"
.base64 "18Xd1OLF9evMxf362cX9/sHFpf7AxfVy0BfF7XLxF8X9+sLFhfXJxf36wcTBffrPxOJ9O8HFpf7bxfVy0xfF7XLxF8Xl+trFhfXJxeX62cTBZfrPxOJlO9nF"
.base64 "/W/Ixf1iw8X1asvF/n8Cxf5/SiBIg8JASIPpAQ=="
jne 212b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_ntt_avx2, . - rattle_vg_mldsa__vg_mldsa_ntt_avx2

# src/internal/vg_mldsa_dot4_avx2.rs  vg_mldsa_dot4_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_dot4_avx2, @function
rattle_vg_mldsa__vg_mldsa_dot4_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2SYn4SYnyuSAAAAA="
20:
.base64 "xMF+bwLF/m8Kxf1w8PXF/XDZ9cXN9PPF/fTBxf1v6MTBfm+CAAQAAMX+b4oABAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAIAADF/m+KAAgA"
.base64 "AMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IADAAAxf5vigAMAADF/XDQ9cX9cNn1xe3008X99MHF1dToxc3U8sWN9NXFhfTSxdXU6sXVc9UgxY30"
.base64 "1sWF9NLFzdTyxdXr7sTBVfrXxOJVO+rEwX5/KEmDwCBJg8IgSIPCIEiD6QE="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_dot4_avx2, . - rattle_vg_mldsa__vg_mldsa_dot4_avx2

# src/internal/vg_mldsa_row_pack_avx2.rs  vg_mldsa_row_pack_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_row_pack_avx2, @function
rattle_vg_mldsa__vg_mldsa_row_pack_avx2:
.base64 "SYnJuAHgfwDEYflu+MRCfVj/uP8PAADEYflu8MRCfVj2uP8fAADEYflu4MRCfVjkuAEAAATEYflu2MRCfVjbuAEAACDEYflu0MRCfVjSuAwAAADEYfluyMRC"
.base64 "fVjJxME1c9EguAYAAADEYfluwMRCfVjAxME9c9AguAIAAADE4flu+MTifVj/xcVz1yDE4z0C/8zF3e/kuRAAAAA="
20:
.base64 "xf5vB8X9/gbF/m9PIMX1/k4gxMF9+tfE4n07wsTBdfrXxOJ1O8rFjf7AxY3+ycTBfd/sxMF139TF1Wvqxa317cX9ctANxfVy0Q3F/WvBxaX1wEmJ0MTj/QDA"
.base64 "2MTCfUfBxML9RcHE430CzDPF9XPZA8TjfQLEzMX968HEwXp/AMTjfTnBAcXxc/kGxflz2ATF+evBxMF6f0AETYnIxOP9AMXYxMJ9R8DE4v1Fx8TjfQLMM8X1"
.base64 "c9kCxON9AsTMxf3rwcTBen8AxON9OcEBxfFz+QPF+XPYCsX568HEwXp/QApIg8dASIPGQEiDwhRJg8EaSIPpAQ=="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_row_pack_avx2, . - rattle_vg_mldsa__vg_mldsa_row_pack_avx2

# src/internal/vg_mldsa_rej_ntt_poly8_avx2.rs  vg_mldsa_rej_ntt_poly8_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2, @function
rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2:
.base64 "SImagCMAAEyJoogjAABMiaqQIwAATImymCMAAEiJ00mJ/EmJ9UG+AQAAAEyJ50iDxwBIid5Ig8YASInaSIHCQBoAAA=="
call rattle_vg_mldsa__vg_shake128_34x4_avx2
.base64 "TInnSIHHiAAAAEiJ3kiBxiANAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_shake128_34x4_avx2
.base64 "SInfSIPHAEyJ7kiDxgA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 20f
jmp 21f
20:
.base64 "TInnSIPHAEyJ7kiDxgBIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
21:
.base64 "QSHGSInfSIHHSAMAAEyJ7kiBxgAEAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 22f
jmp 23f
22:
.base64 "TInnSIPHIkyJ7kiBxgAEAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
23:
.base64 "QSHGSInfSIHHkAYAAEyJ7kiBxgAIAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 24f
jmp 25f
24:
.base64 "TInnSIPHREyJ7kiBxgAIAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
25:
.base64 "QSHGSInfSIHH2AkAAEyJ7kiBxgAMAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 26f
jmp 27f
26:
.base64 "TInnSIPHZkyJ7kiBxgAMAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
27:
.base64 "QSHGSInfSIHHIA0AAEyJ7kiBxgAQAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 28f
jmp 29f
28:
.base64 "TInnSIHHiAAAAEyJ7kiBxgAQAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
29:
.base64 "QSHGSInfSIHHaBAAAEyJ7kiBxgAUAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 210f
jmp 211f
210:
.base64 "TInnSIHHqgAAAEyJ7kiBxgAUAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
211:
.base64 "QSHGSInfSIHHsBMAAEyJ7kiBxgAYAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 212f
jmp 213f
212:
.base64 "TInnSIHHzAAAAEyJ7kiBxgAYAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
213:
.base64 "QSHGSInfSIHH+BYAAEyJ7kiBxgAcAAA="
call rattle_vg_mldsa__vg_mldsa_rej_ntt_parse
.base64 "g/gA"
je 214f
jmp 215f
214:
.base64 "TInnSIHH7gAAAEyJ7kiBxgAcAABIidpIgcJAGgAA"
call rattle_vg_mldsa__vg_mldsa_rej_ntt_poly
215:
.base64 "QSHGTInwSInaSIuagCMAAEyLoogjAABMi6qQIwAATIuymCMAAMM="
.size rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2, . - rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2

# src/internal/vg_shake128_34x4_avx2.rs  vg_shake128_34x4_avx2
.p2align 6
.type rattle_vg_mldsa__vg_shake128_34x4_avx2, @function
rattle_vg_mldsa__vg_shake128_34x4_avx2:
.base64 "SYn7SYnwSInXSInWSIHGIAMAAEiJ0UiBwUAJAABIx8ABAAAAxOH5bsDE4n1ZwMX+f4dABgAASMfAgoAAAMTh+W7AxOJ9WcDF/n+HYAYAAEi4ioAAAAAAAIDE"
.base64 "4fluwMTifVnAxf5/h4AGAABIuACAAIAAAACAxOH5bsDE4n1ZwMX+f4egBgAASMfAi4AAAMTh+W7AxOJ9WcDF/n+HwAYAAEi4AQAAgAAAAADE4fluwMTifVnA"
.base64 "xf5/h+AGAABIuIGAAIAAAACAxOH5bsDE4n1ZwMX+f4cABwAASLgJgAAAAAAAgMTh+W7AxOJ9WcDF/n+HIAcAAEjHwIoAAADE4fluwMTifVnAxf5/h0AHAABI"
.base64 "x8CIAAAAxOH5bsDE4n1ZwMX+f4dgBwAASLgJgACAAAAAAMTh+W7AxOJ9WcDF/n+HgAcAAEi4CgAAgAAAAADE4fluwMTifVnAxf5/h6AHAABIuIuAAIAAAAAA"
.base64 "xOH5bsDE4n1ZwMX+f4fABwAASLiLAAAAAAAAgMTh+W7AxOJ9WcDF/n+H4AcAAEi4iYAAAAAAAIDE4fluwMTifVnAxf5/hwAIAABIuAOAAAAAAACAxOH5bsDE"
.base64 "4n1ZwMX+f4cgCAAASLgCgAAAAAAAgMTh+W7AxOJ9WcDF/n+HQAgAAEi4gAAAAAAAAIDE4fluwMTifVnAxf5/h2AIAABIx8AKgAAAxOH5bsDE4n1ZwMX+f4eA"
.base64 "CAAASLgKAACAAAAAgMTh+W7AxOJ9WcDF/n+HoAgAAEi4gYAAgAAAAIDE4fluwMTifVnAxf5/h8AIAABIuICAAAAAAACAxOH5bsDE4n1ZwMX+f4fgCAAASLgB"
.base64 "AACAAAAAAMTh+W7AxOJ9WcDF/n+HAAkAAEi4CIAAgAAAAIDE4fluwMTifVnAxf5/hyAJAADF/e/Axf5/B8X+f0cgxf5/R0DF/n9HYMX+f4eAAAAAxf5/h6AA"
.base64 "AADF/n+HwAAAAMX+f4fgAAAAxf5/hwABAADF/n+HIAEAAMX+f4dAAQAAxf5/h2ABAADF/n+HgAEAAMX+f4egAQAAxf5/h8ABAADF/n+H4AEAAMX+f4cAAgAA"
.base64 "xf5/hyACAADF/n+HQAIAAMX+f4dgAgAAxf5/h4ACAADF/n+HoAIAAMX+f4fAAgAAxf5/h+ACAADF/n+HAAMAAEi6AAAAAAAAAIBJiwNIiQdJi0MISIlHIEmL"
.base64 "QxBIiUdASYtDGEiJR2BBD7dDIA0AAB8ASImHgAAAAEiJl4ACAABJi0MiSIlHCEmLQypIiUcoSYtDMkiJR0hJi0M6SIlHaEEPt0NCDQAAHwBIiYeIAAAASImX"
.base64 "iAIAAEmLQ0RIiUcQSYtDTEiJRzBJi0NUSIlHUEmLQ1xIiUdwQQ+3Q2QNAAAfAEiJh5AAAABIiZeQAgAASYtDZkiJRxhJi0NuSIlHOEmLQ3ZIiUdYSYtDfkiJ"
.base64 "R3hBD7eDhgAAAA0AAB8ASImHmAAAAEiJl5gCAABBugUAAAA="
20:
.base64 "SIn6SIHCQAYAAMV+bx/FJe+foAAAAMUl759AAQAAxSXvn+ABAADFJe+fgAIAAMV+b2cgxR3vp8AAAADFHe+nYAEAAMUd76cAAgAAxR3vp6ACAADFfm9vQMUV"
.base64 "76/gAAAAxRXvr4ABAADFFe+vIAIAAMUV76/AAgAAxX5vd2DFDe+3AAEAAMUN77egAQAAxQ3vt0ACAADFDe+34AIAAMV+b7+AAAAAxQXvvyABAADFBe+/wAEA"
.base64 "AMUF779gAgAAxQXvvwADAAA="
21:
.base64 "xMEtc/QBxMFVc9Q/xa3r7cWF7+3EwS1z9QHEwU1z1T/Frev2xaXv9sTBLXP2AcTBRXPWP8Wt6//Fne//xMEtc/cBxME9c9c/xEE968LEQT3vxcTBLXPzAcTB"
.base64 "NXPTP8RBNevKxEE1787F/m8Hxf3vxcX+b4/AAAAAxfXvzsWtc/EsxfVz0RTFrevJxf5vl4ABAADF7e/Xxa1z8ivF7XPSFcWt69LF/m+fQAIAAMW979vFrXPz"
.base64 "FcXlc9Mrxa3r28X+b6cAAwAAxbXv5MWtc/QOxd1z1DLFrevkxXXf2sUl79jFJe8axX5/HsVt3+PFHe/hxX5/ZiDFZd/sxRXv6sV+f25AxV3f8MUN7/PFfn92"
.base64 "YMV93/nFBe/8xX5/voAAAADF/m9HYMW978DFrXPwHMX9c9Akxa3rwMX+b48gAQAAxbXvycWtc/EUxfVz0SzFrevJxf5vl0ABAADF7e/Vxa1z8gPF7XPSPcWt"
.base64 "69LF/m+fAAIAAMXl797FrXPzLcXlc9MTxa3r28X+b6fAAgAAxd3v58Wtc/Q9xd1z1APFrevkxXXf0sUt79DFfn+WoAAAAMRBJe/axW3f08Ut79HFfn+WwAAA"
.base64 "AMRBHe/ixWXf1MUt79LFfn+W4AAAAMRBFe/qxV3f0MUt79PFfn+WAAEAAMRBDe/yxX3f0cUt79TFfn+WIAEAAMRBBe/6xf5vRyDF/e/Gxa1z8AHF/XPQP8Wt"
.base64 "68DF/m+P4AAAAMX178/FrXPxBsX1c9E6xa3rycX+b5egAQAAxb3v0sWtc/IZxe1z0ifFrevSxf5vn2ACAADFte/bxa1z8wjF5XPTOMWt69vF/m+ngAIAAMXd"
.base64 "7+XFrXP0EsXdc9Quxa3r5MV139LFLe/QxX5/lkABAADEQSXv2sVt39PFLe/RxX5/lmABAADEQR3v4sVl39TFLe/SxX5/loABAADEQRXv6sVd39DFLe/TxX5/"
.base64 "lqABAADEQQ3v8sV939HFLe/UxX5/lsABAADEQQXv+sX+b4eAAAAAxbXvwMWtc/Abxf1z0CXFrevAxf5vj6AAAADF9e/Nxa1z8STF9XPRHMWt68nF/m+XYAEA"
.base64 "AMXt79bFrXPyCsXtc9I2xa3r0sX+b58gAgAAxeXv38Wtc/MPxeVz0zHFrevbxf5vp+ACAADFve/kxa1z9DjF3XPUCMWt6+TFdd/SxS3v0MV+f5bgAQAAxEEl"
.base64 "79rFbd/TxS3v0cV+f5YAAgAAxEEd7+LFZd/UxS3v0sV+f5YgAgAAxEEV7+rFXd/QxS3v08V+f5ZAAgAAxEEN7/LFfd/RxS3v1MV+f5ZgAgAAxEEF7/rF/m9H"
.base64 "QMX978fFrXPwPsX9c9ACxa3rwMX+b48AAQAAxb3vycWtc/E3xfVz0QnFrevJxf5vl8ABAADFte/Sxa1z8ifF7XPSGcWt69LF/m+f4AEAAMXl793FrXPzKcXl"
.base64 "c9MXxa3r28X+b6egAgAAxd3v5sWtc/QCxd1z1D7FrevkxXXf0sUt79DFfn+WgAIAAMRBJe/axW3f08Ut79HFfn+WoAIAAMRBHe/ixWXf1MUt79LFfn+WwAIA"
.base64 "AMRBFe/qxV3f0MUt79PFfn+W4AIAAMRBDe/yxX3f0cUt79TFfn+WAAMAAMRBBe/6SIn4SIn3SInGSIPCIEg5ysTBLXP0AcTBVXPUP8Wt6+3Fhe/txMEtc/UB"
.base64 "xMFNc9U/xa3r9sWl7/bEwS1z9gHEwUVz1j/Frev/xZ3v/8TBLXP3AcTBPXPXP8RBPevCxEE978XEwS1z8wHEwTVz0z/EQTXrysRBNe/Oxf5vB8X978XF/m+P"
.base64 "wAAAAMX1787FrXPxLMX1c9EUxa3rycX+b5eAAQAAxe3v18Wtc/Irxe1z0hXFrevSxf5vn0ACAADFve/bxa1z8xXF5XPTK8Wt69vF/m+nAAMAAMW17+TFrXP0"
.base64 "DsXdc9Qyxa3r5MV139rFJe/YxSXvGsV+fx7Fbd/jxR3v4cV+f2YgxWXf7MUV7+rFfn9uQMVd3/DFDe/zxX5/dmDFfd/5xQXv/MV+f76AAAAAxf5vR2DFve/A"
.base64 "xa1z8BzF/XPQJMWt68DF/m+PIAEAAMW178nFrXPxFMX1c9Esxa3rycX+b5dAAQAAxe3v1cWtc/IDxe1z0j3FrevSxf5vnwACAADF5e/exa1z8y3F5XPTE8Wt"
.base64 "69vF/m+nwAIAAMXd7+fFrXP0PcXdc9QDxa3r5MV139LFLe/QxX5/lqAAAADEQSXv2sVt39PFLe/RxX5/lsAAAADEQR3v4sVl39TFLe/SxX5/luAAAADEQRXv"
.base64 "6sVd39DFLe/TxX5/lgABAADEQQ3v8sV939HFLe/UxX5/liABAADEQQXv+sX+b0cgxf3vxsWtc/ABxf1z0D/FrevAxf5vj+AAAADF9e/Pxa1z8QbF9XPROsWt"
.base64 "68nF/m+XoAEAAMW979LFrXPyGcXtc9Inxa3r0sX+b59gAgAAxbXv28Wtc/MIxeVz0zjFrevbxf5vp4ACAADF3e/lxa1z9BLF3XPULsWt6+TFdd/SxS3v0MV+"
.base64 "f5ZAAQAAxEEl79rFbd/TxS3v0cV+f5ZgAQAAxEEd7+LFZd/UxS3v0sV+f5aAAQAAxEEV7+rFXd/QxS3v08V+f5agAQAAxEEN7/LFfd/RxS3v1MV+f5bAAQAA"
.base64 "xEEF7/rF/m+HgAAAAMW178DFrXPwG8X9c9Alxa3rwMX+b4+gAAAAxfXvzcWtc/EkxfVz0RzFrevJxf5vl2ABAADF7e/Wxa1z8grF7XPSNsWt69LF/m+fIAIA"
.base64 "AMXl79/FrXPzD8Xlc9Mxxa3r28X+b6fgAgAAxb3v5MWtc/Q4xd1z1AjFrevkxXXf0sUt79DFfn+W4AEAAMRBJe/axW3f08Ut79HFfn+WAAIAAMRBHe/ixWXf"
.base64 "1MUt79LFfn+WIAIAAMRBFe/qxV3f0MUt79PFfn+WQAIAAMRBDe/yxX3f0cUt79TFfn+WYAIAAMRBBe/6xf5vR0DF/e/Hxa1z8D7F/XPQAsWt68DF/m+PAAEA"
.base64 "AMW978nFrXPxN8X1c9EJxa3rycX+b5fAAQAAxbXv0sWtc/Inxe1z0hnFrevSxf5vn+ABAADF5e/dxa1z8ynF5XPTF8Wt69vF/m+noAIAAMXd7+bFrXP0AsXd"
.base64 "c9Q+xa3r5MV139LFLe/QxX5/loACAADEQSXv2sVt39PFLe/RxX5/lqACAADEQR3v4sVl39TFLe/SxX5/lsACAADEQRXv6sVd39DFLe/TxX5/luACAADEQQ3v"
.base64 "8sV939HFLe/UxX5/lgADAADEQQXv+kiJ+EiJ90iJxkiDwiBIOco="
jne 21b
.base64 "SIsHSYkASItHIEmJQAhIi0dASYlAEEiLR2BJiUAYSIuHgAAAAEmJQCBIi4egAAAASYlAKEiLh8AAAABJiUAwSIuH4AAAAEmJQDhIi4cAAQAASYlAQEiLhyAB"
.base64 "AABJiUBISIuHQAEAAEmJQFBIi4dgAQAASYlAWEiLh4ABAABJiUBgSIuHoAEAAEmJQGhIi4fAAQAASYlAcEiLh+ABAABJiUB4SIuHAAIAAEmJgIAAAABIi4cg"
.base64 "AgAASYmAiAAAAEiLh0ACAABJiYCQAAAASIuHYAIAAEmJgJgAAABIi4eAAgAASYmAoAAAAEiLRwhJiYBIAwAASItHKEmJgFADAABIi0dISYmAWAMAAEiLR2hJ"
.base64 "iYBgAwAASIuHiAAAAEmJgGgDAABIi4eoAAAASYmAcAMAAEiLh8gAAABJiYB4AwAASIuH6AAAAEmJgIADAABIi4cIAQAASYmAiAMAAEiLhygBAABJiYCQAwAA"
.base64 "SIuHSAEAAEmJgJgDAABIi4doAQAASYmAoAMAAEiLh4gBAABJiYCoAwAASIuHqAEAAEmJgLADAABIi4fIAQAASYmAuAMAAEiLh+gBAABJiYDAAwAASIuHCAIA"
.base64 "AEmJgMgDAABIi4coAgAASYmA0AMAAEiLh0gCAABJiYDYAwAASIuHaAIAAEmJgOADAABIi4eIAgAASYmA6AMAAEiLRxBJiYCQBgAASItHMEmJgJgGAABIi0dQ"
.base64 "SYmAoAYAAEiLR3BJiYCoBgAASIuHkAAAAEmJgLAGAABIi4ewAAAASYmAuAYAAEiLh9AAAABJiYDABgAASIuH8AAAAEmJgMgGAABIi4cQAQAASYmA0AYAAEiL"
.base64 "hzABAABJiYDYBgAASIuHUAEAAEmJgOAGAABIi4dwAQAASYmA6AYAAEiLh5ABAABJiYDwBgAASIuHsAEAAEmJgPgGAABIi4fQAQAASYmAAAcAAEiLh/ABAABJ"
.base64 "iYAIBwAASIuHEAIAAEmJgBAHAABIi4cwAgAASYmAGAcAAEiLh1ACAABJiYAgBwAASIuHcAIAAEmJgCgHAABIi4eQAgAASYmAMAcAAEiLRxhJiYDYCQAASItH"
.base64 "OEmJgOAJAABIi0dYSYmA6AkAAEiLR3hJiYDwCQAASIuHmAAAAEmJgPgJAABIi4e4AAAASYmAAAoAAEiLh9gAAABJiYAICgAASIuH+AAAAEmJgBAKAABIi4cY"
.base64 "AQAASYmAGAoAAEiLhzgBAABJiYAgCgAASIuHWAEAAEmJgCgKAABIi4d4AQAASYmAMAoAAEiLh5gBAABJiYA4CgAASIuHuAEAAEmJgEAKAABIi4fYAQAASYmA"
.base64 "SAoAAEiLh/gBAABJiYBQCgAASIuHGAIAAEmJgFgKAABIi4c4AgAASYmAYAoAAEiLh1gCAABJiYBoCgAASIuHeAIAAEmJgHAKAABIi4eYAgAASYmAeAoAAEmB"
.base64 "wKgAAABJg+oB"
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_shake128_34x4_avx2, . - rattle_vg_mldsa__vg_shake128_34x4_avx2

# src/internal/vg_mldsa_rej_ntt_parse.rs  vg_mldsa_rej_ntt_parse
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_rej_ntt_parse, @function
rattle_vg_mldsa__vg_mldsa_rej_ntt_parse:
.base64 "SYnpSIn1SIn+vwAAAABBuiAAAAA="
lea r11, [rip + rattle_vg_mldsa__VG_MLDSA_PARSE_TBL]
.base64 "xMF+bxPEwX5vWyDEwX5vY0A="
20:
.base64 "xf5vBsTj/QDAlMTifQDCxf3bw8X9+szF/dfBJYiIiIg9iIiIiA=="
je 21f
.base64 "uQgAAAA="
23:
.base64 "D7YGD7ZWAUQPtkYCQYPgf0HByBDByhhBAdBBAcBIgf8AAQAA"
jb 24f
jmp 25f
24:
.base64 "QYH4AeB/AA=="
jb 26f
jmp 27f
26:
.base64 "RIlEvQBIg8cB"
27:
25:
.base64 "SIPGA0iD6QE="
jne 23b
jmp 22f
21:
.base64 "xf5/RL0ASIPHCEiDxhg="
22:
.base64 "SYPqAQ=="
jne 20b
.base64 "SIH/AAEAAA=="
je 28f
.base64 "uRgAAAA="
29:
.base64 "D7YGD7ZWAUQPtkYCQYPgf0HByBDByhhBAdBBAcBIgf8AAQAA"
jb 210f
jmp 211f
210:
.base64 "QYH4AeB/AA=="
jb 212f
jmp 213f
212:
.base64 "RIlEvQBIg8cB"
213:
211:
.base64 "SIPGA0iD6QE="
jne 29b
28:
.base64 "SIn4SMHoCEyJzcX4d8M="
.size rattle_vg_mldsa__vg_mldsa_rej_ntt_parse, . - rattle_vg_mldsa__vg_mldsa_rej_ntt_parse

# src/internal/vg_mldsa_rej_ntt_poly.rs  vg_mldsa_rej_ntt_poly
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_rej_ntt_poly, @function
rattle_vg_mldsa__vg_mldsa_rej_ntt_poly:
.base64 "SIma6AcAAEiJqvAHAABMiaL4BwAASInTSIn1SIn5QbgiAAAAMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BI"
.base64 "iUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid++qAAAADHSSYnZSYHB"
.base64 "yAAAAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfvqgAAABIicK5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfvqgAAAAx0kiJ2UiBwUgDAABBuAwDAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SYnESIneSIHGSAMAAL8AAAAAuQQBAAA="
20:
.base64 "D7YGD7ZWAUQPtkYCQYPgf0HByBDByhhBAdBBAcBIgf8AAQAA"
jb 21f
jmp 22f
21:
.base64 "QYH4AeB/AA=="
jb 23f
jmp 24f
23:
.base64 "RIlEvQBIg8cB"
24:
22:
.base64 "SIPGA0iD6QE="
jne 20b
.base64 "SIH/AAEAAA=="
je 25f
.base64 "SIm74AcAAEiJ376oAAAATIniSInZSIHBVAYAAEG45AAAAEmJ2UmBwcgAAAA="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIu74AcAAEiJ3kiBxlQGAAC5TAAAAEG8AAAAAA=="
27:
.base64 "D7YGD7ZWAUQPtkYCQYPgf0HByBDByhhBAdBBAcBIgf8AAQAA"
jb 28f
jmp 29f
28:
.base64 "QYH4AeB/AA=="
jb 210f
jmp 211f
210:
.base64 "RIlEvQBIg8cB"
211:
29:
.base64 "SIPGA0iD6QE="
jne 27b
.base64 "SIn4SMHoCEiLq/AHAABMi6P4BwAASIub6AcAAA=="
jmp 26f
25:
.base64 "SIn4SMHoCEiLq/AHAABMi6P4BwAASIub6AcAAA=="
26:
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_rej_ntt_poly, . - rattle_vg_mldsa__vg_mldsa_rej_ntt_poly

# src/internal/vg_keccak_absorb_scratch.rs  vg_keccak_absorb_scratch
.p2align 6
.type rattle_vg_mldsa__vg_keccak_absorb_scratch, @function
rattle_vg_mldsa__vg_keccak_absorb_scratch:
.base64 "SYmZAAIAAEmJqQgCAABNiaEQAgAATYmpGAIAAE2JsSACAABNibkoAgAASIn7SIn1SYnUSYnNTYnGTYnPTYX2"
je 20f
21:
.base64 "TYniQbsHAAAATSHaTYnzSYPrCEnB6z9NCdpNhdI="
je 22f
.base64 "QQ+2RQBCD7YMI0gxyEKIBCNJg8UBSYPEAUmD7gFJOew="
jmp 23f
22:
.base64 "SYtFAEozBCNKiQQjSYPFCEmDxAhJg+4ISTns"
23:
je 24f
jmp 25f
24:
.base64 "RTHkSInfTIn+"
call rattle_vg_mldsa__vg_keccak_f1600
.base64 "SIn7SYn3"
25:
.base64 "TYX2"
jne 21b
20:
.base64 "TIngSYufAAIAAEmLrwgCAABNi6cQAgAATYuvGAIAAE2LtyACAABNi78oAgAAww=="
.size rattle_vg_mldsa__vg_keccak_absorb_scratch, . - rattle_vg_mldsa__vg_keccak_absorb_scratch

# src/internal/vg_keccak_f1600.rs  vg_keccak_f1600
.p2align 6
.type rattle_vg_mldsa__vg_keccak_f1600, @function
rattle_vg_mldsa__vg_keccak_f1600:
.base64 "SImeiAEAAEiJrpABAABMiaaYAQAATImuoAEAAEyJtqgBAABMib6wAQAASMfAAQAAAEiJhsgAAABIx8CCgAAASImG0AAAAEi4ioAAAAAAAIBIiYbYAAAASLgA"
.base64 "gACAAAAAgEiJhuAAAABIx8CLgAAASImG6AAAAEi4AQAAgAAAAABIiYbwAAAASLiBgACAAAAAgEiJhvgAAABIuAmAAAAAAACASImGAAEAAEjHwIoAAABIiYYI"
.base64 "AQAASMfAiAAAAEiJhhABAABIuAmAAIAAAAAASImGGAEAAEi4CgAAgAAAAABIiYYgAQAASLiLgACAAAAAAEiJhigBAABIuIsAAAAAAACASImGMAEAAEi4iYAA"
.base64 "AAAAAIBIiYY4AQAASLgDgAAAAAAAgEiJhkABAABIuAKAAAAAAACASImGSAEAAEi4gAAAAAAAAIBIiYZQAQAASMfACoAAAEiJhlgBAABIuAoAAIAAAACASImG"
.base64 "YAEAAEi4gYAAgAAAAIBIiYZoAQAASLiAgAAAAAAAgEiJhnABAABIuAEAAIAAAAAASImGeAEAAEi4CIAAgAAAAIBIiYaAAQAAScfHQP///0iLRwhIg/D/SIlH"
.base64 "CEiLRxBIg/D/SIlHEEiLR0BIg/D/SIlHQEiLR2BIg/D/SIlHYEiLh4gAAABIg/D/SImHiAAAAEiLh6AAAABIg/D/SImHoAAAAEiLn6gAAABIi4+wAAAASIuX"
.base64 "uAAAAEiLr8AAAAA="
20:
.base64 "TIsHTItPMEyLV2BMi5+QAAAASDNPEEgzVxhMMcBIM18ISDNPOEgzRyhJiexIM28gTDHRSDNHUEgzV0BMMctIM29ISDOPiAAAAEgzR3hIM1doSDNfWEgzb3BJ"
.base64 "ic1Iwck/SDHBTDHaSMHIP0gx0Egzn4AAAABIwco/SDHaSDOvmAAAAEjByz9IMetIwc0/TDHtSTHJSTHSScHJFEkx60kxxEnByhVJMdhNic1JwcsrTQnRTTHB"
.base64 "ScHMMk4zjD6IAQAATYnmTSHcTIkOTTHUSYPy/0yJZhBNCdpMi6ewAAAATTHqTIlWCE0hxUyLT0hNMfVMi1dQTIluIE0JxkyLRxhNMd5Mi5+AAAAATIl2GEkx"
.base64 "6Ekx1EnByCRJMctJMcFJwcwDScHLE0kx2knBySxNicVNCeBJwco9TTHYTIlGQE2Jzk0h6UyLRwhNMeFJg/T/TIlOSE0J3EyLTzhNMdRMiWY4TSHTTIunoAAA"
.base64 "AE0x80yJXjBNCdZMi1doTTHuTIufmAAAAEyJdihJMepJMcNJwconSTHRScHLOEkx3EnByTpJMchJwcwuTYnVTSHaScHIP0mD8/9NMcpMiVZYTYnmTSHcTItX"
.base64 "WE0x7EyJZmBNCc1Mi6e4AAAATTHFTIluUE0hwU0x8UyJTnBNCcZMi08oTTHeTIufiAAAAEyJdmhMi0cgSTHKSTHTScHKNkkx2UnByzFJMexJwckcSTHAScHM"
.base64 "CE2J1U0J2knByCVJg/P/TTHKTImWgAAAAE2J5k0J3E0x7EyJpogAAABNIc1NMcVMiW54TQnBTTHxTImOmAAAAE0h8E0x2EyJhpAAAABIM1cQSDNvQEjBygJI"
.base64 "M4+oAAAASMHNCUgzR3BIwck+SDNfeEjByBlIwcsXSYnVSCHqSIP1/0gxykiJlsAAAABJicZIIehMMehIiYagAAAASQnNSTHdTImuuAAAAEgh2Uwx8UiJjrAA"
.base64 "AABMCfNIMetIiZ6oAAAASInVTInqTIsGTItOMEyLVmBMi56QAAAASDNOEEgzVhhMMcBIM14ISDNOOEgzRihJiexIM24gTDHRSDNGUEgzVkBMMctIM25ISDOO"
.base64 "iAAAAEgzRnhIM1ZoSDNeWEgzbnBJic1Iwck/SDHBTDHaSMHIP0gx0EgznoAAAABIwco/SDHaSDOumAAAAEjByz9IMetIwc0/TDHtSTHJSTHSScHJFEkx60kx"
.base64 "xEnByhVJMdhNic1JwcsrTQnRTTHBScHMMk4zjD6QAQAATYnmTSHcTIkPTTHUSYPy/0yJZxBNCdpMi6awAAAATTHqTIlXCE0hxUyLTkhNMfVMi1ZQTIlvIE0J"
.base64 "xkyLRhhNMd5Mi56AAAAATIl3GEkx6Ekx1EnByCRJMctJMcFJwcwDScHLE0kx2knBySxNicVNCeBJwco9TTHYTIlHQE2Jzk0h6UyLRghNMeFJg/T/TIlPSE0J"
.base64 "3EyLTjhNMdRMiWc4TSHTTIumoAAAAE0x80yJXzBNCdZMi1ZoTTHuTIuemAAAAEyJdyhJMepJMcNJwconSTHRScHLOEkx3EnByTpJMchJwcwuTYnVTSHaScHI"
.base64 "P0mD8/9NMcpMiVdYTYnmTSHcTItWWE0x7EyJZ2BNCc1Mi6a4AAAATTHFTIlvUE0hwU0x8UyJT3BNCcZMi04oTTHeTIueiAAAAEyJd2hMi0YgSTHKSTHTScHK"
.base64 "Nkkx2UnByzFJMexJwckcSTHAScHMCE2J1U0J2knByCVJg/P/TTHKTImXgAAAAE2J5k0J3E0x7EyJp4gAAABNIc1NMcVMiW94TQnBTTHxTImPmAAAAE0h8E0x"
.base64 "2EyJh5AAAABIM1YQSDNuQEjBygJIM46oAAAASMHNCUgzRnBIwck+SDNeeEjByBlIwcsXSYnVSCHqSIP1/0gxykiJl8AAAABJicZIIehMMehIiYegAAAASQnN"
.base64 "STHdTImvuAAAAEgh2Uwx8UiJj7AAAABMCfNIMetIiZ+oAAAASInVTInqSYPHEA=="
jne 20b
.base64 "SItHCEiD8P9IiUcISItHEEiD8P9IiUcQSItHQEiD8P9IiUdASItHYEiD8P9IiUdgSIuHiAAAAEiD8P9IiYeIAAAASIuHoAAAAEiD8P9IiYegAAAASIueiAEA"
.base64 "AEiLrpABAABMi6aYAQAATIuuoAEAAEyLtqgBAABMi76wAQAAww=="
.size rattle_vg_mldsa__vg_keccak_f1600, . - rattle_vg_mldsa__vg_keccak_f1600

# src/internal/vg_keccak_pad_scratch.rs  vg_keccak_pad_scratch
.p2align 6
.type rattle_vg_mldsa__vg_keccak_pad_scratch, @function
rattle_vg_mldsa__vg_keccak_pad_scratch:
.base64 "D7YEF0gxyIgEFw+2RDf/SDWAAAAAiEQ3/0yJxg=="
call rattle_vg_mldsa__vg_keccak_f1600
.base64 "ww=="
.size rattle_vg_mldsa__vg_keccak_pad_scratch, . - rattle_vg_mldsa__vg_keccak_pad_scratch

# src/internal/vg_keccak_squeeze_scratch.rs  vg_keccak_squeeze_scratch
.p2align 6
.type rattle_vg_mldsa__vg_keccak_squeeze_scratch, @function
rattle_vg_mldsa__vg_keccak_squeeze_scratch:
.base64 "SYmZAAIAAEmJqQgCAABNiaEQAgAATYmpGAIAAE2JsSACAABNibkoAgAASIn7SIn1SYnUSYnNTYnGTYnPTYX2"
je 20f
21:
.base64 "STns"
je 22f
jmp 23f
22:
.base64 "RTHkSInfTIn+"
call rattle_vg_mldsa__vg_keccak_f1600
.base64 "SIn7SYn3"
23:
.base64 "TYniQbsHAAAATSHaTYnzSYPrCEnB6z9NCdpNhdI="
je 24f
.base64 "Qg+2BCNBiEUASYPFAUmDxAFJg+4B"
jmp 25f
24:
.base64 "SosEI0mJRQBJg8UISYPECEmD7gg="
25:
jne 21b
20:
.base64 "TIngSYufAAIAAEmLrwgCAABNi6cQAgAATYuvGAIAAE2LtyACAABNi78oAgAAww=="
.size rattle_vg_mldsa__vg_keccak_squeeze_scratch, . - rattle_vg_mldsa__vg_keccak_squeeze_scratch

# src/internal/vg_mldsa_bounded_streams4_avx2.rs  vg_mldsa_bounded_streams4_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2, @function
rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2:
.base64 "SYnSSYHCACAAAEmJ00jHwAEAAADE4fluwMTifVnAxMF+f4JABgAASMfAgoAAAMTh+W7AxOJ9WcDEwX5/gmAGAABIuIqAAAAAAACAxOH5bsDE4n1ZwMTBfn+C"
.base64 "gAYAAEi4AIAAgAAAAIDE4fluwMTifVnAxMF+f4KgBgAASMfAi4AAAMTh+W7AxOJ9WcDEwX5/gsAGAABIuAEAAIAAAAAAxOH5bsDE4n1ZwMTBfn+C4AYAAEi4"
.base64 "gYAAgAAAAIDE4fluwMTifVnAxMF+f4IABwAASLgJgAAAAAAAgMTh+W7AxOJ9WcDEwX5/giAHAABIx8CKAAAAxOH5bsDE4n1ZwMTBfn+CQAcAAEjHwIgAAADE"
.base64 "4fluwMTifVnAxMF+f4JgBwAASLgJgACAAAAAAMTh+W7AxOJ9WcDEwX5/goAHAABIuAoAAIAAAAAAxOH5bsDE4n1ZwMTBfn+CoAcAAEi4i4AAgAAAAADE4flu"
.base64 "wMTifVnAxMF+f4LABwAASLiLAAAAAAAAgMTh+W7AxOJ9WcDEwX5/guAHAABIuImAAAAAAACAxOH5bsDE4n1ZwMTBfn+CAAgAAEi4A4AAAAAAAIDE4fluwMTi"
.base64 "fVnAxMF+f4IgCAAASLgCgAAAAAAAgMTh+W7AxOJ9WcDEwX5/gkAIAABIuIAAAAAAAACAxOH5bsDE4n1ZwMTBfn+CYAgAAEjHwAqAAADE4fluwMTifVnAxMF+"
.base64 "f4KACAAASLgKAACAAAAAgMTh+W7AxOJ9WcDEwX5/gqAIAABIuIGAAIAAAACAxOH5bsDE4n1ZwMTBfn+CwAgAAEi4gIAAAAAAAIDE4fluwMTifVnAxMF+f4Lg"
.base64 "CAAASLgBAACAAAAAAMTh+W7AxOJ9WcDEwX5/ggAJAABIuAiAAIAAAACAxOH5bsDE4n1ZwMTBfn+CIAkAAEiLB8Th+W7AxOJ9WcDEwX5/AkiLRwjE4fluwMTi"
.base64 "fVnAxMF+f0IgSItHEMTh+W7AxOJ9WcDEwX5/QkBIi0cYxOH5bsDE4n1ZwMTBfn9CYEiLRyDE4fluwMTifVnAxMF+f4KAAAAASItHKMTh+W7AxOJ9WcDEwX5/"
.base64 "gqAAAABIi0cwxOH5bsDE4n1ZwMTBfn+CwAAAAEiLRzjE4fluwMTifVnAxMF+f4LgAAAAifAFAAAfAEmJggABAACJ8AUBAB8ASYmCCAEAAInwBQIAHwBJiYIQ"
.base64 "AQAAifAFAwAfAEmJghgBAADF/e/AxMF+f4IgAQAAxMF+f4JAAQAAxMF+f4JgAQAAxMF+f4KAAQAAxMF+f4KgAQAAxMF+f4LAAQAAxMF+f4LgAQAAxMF+f4Ig"
.base64 "AgAAxMF+f4JAAgAAxMF+f4JgAgAAxMF+f4KAAgAAxMF+f4KgAgAAxMF+f4LAAgAAxMF+f4LgAgAAxMF+f4IAAwAASLgAAAAAAAAAgMTh+W7AxOJ9WcDEwX5/"
.base64 "ggACAABNidhJgcBIAwAAQbkCAAAA"
20:
.base64 "TInXTInWSIHGIAMAAEyJ0kiBwkAGAABMidFIgcFACQAAxX5vH8Ul75+gAAAAxSXvn0ABAADFJe+f4AEAAMUl75+AAgAAxX5vZyDFHe+nwAAAAMUd76dgAQAA"
.base64 "xR3vpwACAADFHe+noAIAAMV+b29AxRXvr+AAAADFFe+vgAEAAMUV768gAgAAxRXvr8ACAADFfm93YMUN77cAAQAAxQ3vt6ABAADFDe+3QAIAAMUN77fgAgAA"
.base64 "xX5vv4AAAADFBe+/IAEAAMUF77/AAQAAxQXvv2ACAADFBe+/AAMAAA=="
21:
.base64 "xMEtc/QBxMFVc9Q/xa3r7cWF7+3EwS1z9QHEwU1z1T/Frev2xaXv9sTBLXP2AcTBRXPWP8Wt6//Fne//xMEtc/cBxME9c9c/xEE968LEQT3vxcTBLXPzAcTB"
.base64 "NXPTP8RBNevKxEE1787F/m8Hxf3vxcX+b4/AAAAAxfXvzsWtc/EsxfVz0RTFrevJxf5vl4ABAADF7e/Xxa1z8ivF7XPSFcWt69LF/m+fQAIAAMW979vFrXPz"
.base64 "FcXlc9Mrxa3r28X+b6cAAwAAxbXv5MWtc/QOxd1z1DLFrevkxXXf2sUl79jFJe8axX5/HsVt3+PFHe/hxX5/ZiDFZd/sxRXv6sV+f25AxV3f8MUN7/PFfn92"
.base64 "YMV93/nFBe/8xX5/voAAAADF/m9HYMW978DFrXPwHMX9c9Akxa3rwMX+b48gAQAAxbXvycWtc/EUxfVz0SzFrevJxf5vl0ABAADF7e/Vxa1z8gPF7XPSPcWt"
.base64 "69LF/m+fAAIAAMXl797FrXPzLcXlc9MTxa3r28X+b6fAAgAAxd3v58Wtc/Q9xd1z1APFrevkxXXf0sUt79DFfn+WoAAAAMRBJe/axW3f08Ut79HFfn+WwAAA"
.base64 "AMRBHe/ixWXf1MUt79LFfn+W4AAAAMRBFe/qxV3f0MUt79PFfn+WAAEAAMRBDe/yxX3f0cUt79TFfn+WIAEAAMRBBe/6xf5vRyDF/e/Gxa1z8AHF/XPQP8Wt"
.base64 "68DF/m+P4AAAAMX178/FrXPxBsX1c9E6xa3rycX+b5egAQAAxb3v0sWtc/IZxe1z0ifFrevSxf5vn2ACAADFte/bxa1z8wjF5XPTOMWt69vF/m+ngAIAAMXd"
.base64 "7+XFrXP0EsXdc9Quxa3r5MV139LFLe/QxX5/lkABAADEQSXv2sVt39PFLe/RxX5/lmABAADEQR3v4sVl39TFLe/SxX5/loABAADEQRXv6sVd39DFLe/TxX5/"
.base64 "lqABAADEQQ3v8sV939HFLe/UxX5/lsABAADEQQXv+sX+b4eAAAAAxbXvwMWtc/Abxf1z0CXFrevAxf5vj6AAAADF9e/Nxa1z8STF9XPRHMWt68nF/m+XYAEA"
.base64 "AMXt79bFrXPyCsXtc9I2xa3r0sX+b58gAgAAxeXv38Wtc/MPxeVz0zHFrevbxf5vp+ACAADFve/kxa1z9DjF3XPUCMWt6+TFdd/SxS3v0MV+f5bgAQAAxEEl"
.base64 "79rFbd/TxS3v0cV+f5YAAgAAxEEd7+LFZd/UxS3v0sV+f5YgAgAAxEEV7+rFXd/QxS3v08V+f5ZAAgAAxEEN7/LFfd/RxS3v1MV+f5ZgAgAAxEEF7/rF/m9H"
.base64 "QMX978fFrXPwPsX9c9ACxa3rwMX+b48AAQAAxb3vycWtc/E3xfVz0QnFrevJxf5vl8ABAADFte/Sxa1z8ifF7XPSGcWt69LF/m+f4AEAAMXl793FrXPzKcXl"
.base64 "c9MXxa3r28X+b6egAgAAxd3v5sWtc/QCxd1z1D7FrevkxXXf0sUt79DFfn+WgAIAAMRBJe/axW3f08Ut79HFfn+WoAIAAMRBHe/ixWXf1MUt79LFfn+WwAIA"
.base64 "AMRBFe/qxV3f0MUt79PFfn+W4AIAAMRBDe/yxX3f0cUt79TFfn+WAAMAAMRBBe/6SIn4SIn3SInGSIPCIEg5ysTBLXP0AcTBVXPUP8Wt6+3Fhe/txMEtc/UB"
.base64 "xMFNc9U/xa3r9sWl7/bEwS1z9gHEwUVz1j/Frev/xZ3v/8TBLXP3AcTBPXPXP8RBPevCxEE978XEwS1z8wHEwTVz0z/EQTXrysRBNe/Oxf5vB8X978XF/m+P"
.base64 "wAAAAMX1787FrXPxLMX1c9EUxa3rycX+b5eAAQAAxe3v18Wtc/Irxe1z0hXFrevSxf5vn0ACAADFve/bxa1z8xXF5XPTK8Wt69vF/m+nAAMAAMW17+TFrXP0"
.base64 "DsXdc9Qyxa3r5MV139rFJe/YxSXvGsV+fx7Fbd/jxR3v4cV+f2YgxWXf7MUV7+rFfn9uQMVd3/DFDe/zxX5/dmDFfd/5xQXv/MV+f76AAAAAxf5vR2DFve/A"
.base64 "xa1z8BzF/XPQJMWt68DF/m+PIAEAAMW178nFrXPxFMX1c9Esxa3rycX+b5dAAQAAxe3v1cWtc/IDxe1z0j3FrevSxf5vnwACAADF5e/exa1z8y3F5XPTE8Wt"
.base64 "69vF/m+nwAIAAMXd7+fFrXP0PcXdc9QDxa3r5MV139LFLe/QxX5/lqAAAADEQSXv2sVt39PFLe/RxX5/lsAAAADEQR3v4sVl39TFLe/SxX5/luAAAADEQRXv"
.base64 "6sVd39DFLe/TxX5/lgABAADEQQ3v8sV939HFLe/UxX5/liABAADEQQXv+sX+b0cgxf3vxsWtc/ABxf1z0D/FrevAxf5vj+AAAADF9e/Pxa1z8QbF9XPROsWt"
.base64 "68nF/m+XoAEAAMW979LFrXPyGcXtc9Inxa3r0sX+b59gAgAAxbXv28Wtc/MIxeVz0zjFrevbxf5vp4ACAADF3e/lxa1z9BLF3XPULsWt6+TFdd/SxS3v0MV+"
.base64 "f5ZAAQAAxEEl79rFbd/TxS3v0cV+f5ZgAQAAxEEd7+LFZd/UxS3v0sV+f5aAAQAAxEEV7+rFXd/QxS3v08V+f5agAQAAxEEN7/LFfd/RxS3v1MV+f5bAAQAA"
.base64 "xEEF7/rF/m+HgAAAAMW178DFrXPwG8X9c9Alxa3rwMX+b4+gAAAAxfXvzcWtc/EkxfVz0RzFrevJxf5vl2ABAADF7e/Wxa1z8grF7XPSNsWt69LF/m+fIAIA"
.base64 "AMXl79/FrXPzD8Xlc9Mxxa3r28X+b6fgAgAAxb3v5MWtc/Q4xd1z1AjFrevkxXXf0sUt79DFfn+W4AEAAMRBJe/axW3f08Ut79HFfn+WAAIAAMRBHe/ixWXf"
.base64 "1MUt79LFfn+WIAIAAMRBFe/qxV3f0MUt79PFfn+WQAIAAMRBDe/yxX3f0cUt79TFfn+WYAIAAMRBBe/6xf5vR0DF/e/Hxa1z8D7F/XPQAsWt68DF/m+PAAEA"
.base64 "AMW978nFrXPxN8X1c9EJxa3rycX+b5fAAQAAxbXv0sWtc/Inxe1z0hnFrevSxf5vn+ABAADF5e/dxa1z8ynF5XPTF8Wt69vF/m+noAIAAMXd7+bFrXP0AsXd"
.base64 "c9Q+xa3r5MV139LFLe/QxX5/loACAADEQSXv2sVt39PFLe/RxX5/lqACAADEQR3v4sVl39TFLe/SxX5/lsACAADEQRXv6sVd39DFLe/TxX5/luACAADEQQ3v"
.base64 "8sV939HFLe/UxX5/lgADAADEQQXv+kiJ+EiJ90iJxkiDwiBIOco="
jne 21b
.base64 "TInXTInGuREAAAA="
22:
.base64 "SIsHSIkGSItHCEiJhgAIAABIi0cQSImGABAAAEiLRxhIiYYAGAAASIPHIEiDxghIg+kB"
jne 22b
.base64 "SYHAiAAAAEmD6QE="
jne 20b
.base64 "TInXTIneuRkAAAA="
23:
.base64 "SIsHSIkGSItHCEiJhgAIAABIi0cQSImGABAAAEiLRxhIiYYAGAAASIPHIEiDxghIg+kB"
jne 23b
.base64 "xfh3uAEAAADD"
.size rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2, . - rattle_vg_mldsa__vg_mldsa_bounded_streams4_avx2

# src/internal/vg_mldsa_montgomery_inv_ntt_avx2.rs  vg_mldsa_montgomery_inv_ntt_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2, @function
rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2:
lea r9, [rip + rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2]
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2uPqjAADEYflu2MRCfVjbSIn6QbjgBgAAuRAAAAA="
20:
.base64 "xf5vAsX+b1IgxAF+bywBxEP9AO0bxEF9cO2xxEF9cOX1SYPA4MX9cMDYxf1w0tjF/W/Ixf1swsX1bcrF9frYxf3+wcX9cOP1xMJlKN3Ewl0o5MTCZSjWxMJt"
.base64 "KNfF5dTaxeVz0yDEwl0o1sTCbSjXxd3U4sXl69zF/W/Ixf1iw8X1asvF/n8Cxf5/SiBIg8JASIPpAQ=="
jne 20b
.base64 "SIn6QbjgBAAAuRAAAAA="
21:
.base64 "xf5vAsX+b0ogxAF+bywBxEP9AO0bxEF9b+VJg8Dgxf1v0MX9bMHF7W3Rxf1vysX1+tjF/f7Bxf1w4/XEwmUo3cTCXSjkxMJlKNbEwm0o18Xl1NrF5XPTIMTC"
.base64 "XSjWxMJtKNfF3dTixeXr3MX9b8jF/WzDxfVty8X+fwLF/n9KIEiDwkBIg+kB"
jne 21b
.base64 "SIn6QbjgAgAAuRAAAAA="
22:
.base64 "xf5vIsX+b2ogxAF+bywBxEP9AO0bxEF9b+VJg8DgxONdRsUgxONdRs0xxfX62MX9/sHF/XDj9cTCZSjdxMJdKOTEwmUo1sTCbSjXxeXU2sXlc9MgxMJdKNbE"
.base64 "wm0o18Xd1OLF5evcxON9RuMgxON9Rusxxf5/IsX+f2ogSIPCQEiD6QE="
jne 22b
.base64 "SIn6Qbj4AAAAuBAAAAA="
23:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8D4uQEAAAA="
24:
.base64 "xf5vAsX+b0ogxfX62MX9/sHF/XDj9cTCZSjdxMJdKOTEwmUo1sTCbSjXxeXU2sXlc9MgxMJdKNbEwm0o18Xd1OLF5evcxf5/AsX+f1ogSIPCIEiD6QE="
jne 24b
.base64 "SIPCIEiD6AE="
jne 23b
.base64 "SIn6Qbh4AAAAuAgAAAA="
25:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8D4uQIAAAA="
26:
.base64 "xf5vAsX+b0pAxfX62MX9/sHF/XDj9cTCZSjdxMJdKOTEwmUo1sTCbSjXxeXU2sXlc9MgxMJdKNbEwm0o18Xd1OLF5evcxf5/AsX+f1pASIPCIEiD6QE="
jne 26b
.base64 "SIPCQEiD6AE="
jne 25b
.base64 "SIn6Qbg4AAAAuAQAAAA="
27:
.base64 "xAF+bywBxEP9AO0AxEF9b+VJg8D4uQQAAAA="
28:
.base64 "xf5vAsX+b4qAAAAAxfX62MX9/sHF/XDj9cTCZSjdxMJdKOTEwmUo1sTCbSjXxeXU2sXlc9MgxMJdKNbEwm0o18Xd1OLF5evcxf5/AsX+f5qAAAAASIPCIEiD"
.base64 "6QE="
jne 28b
.base64 "SIHCgAAAAEiD6AE="
jne 27b
.base64 "SIn6uAT1dwDE4flu+MTifVj/uAMRWADEYfluwMRCfVjAuOA1QwDEYfluyMRCfVjJuQgAAAA="
29:
.base64 "xf5vAsX+b4oAAQAAxf5vqgACAADF/m+yAAMAAMX1+tjF/f7Bxf1w4/XE4mUo38TiXSjnxMJlKNbEwm0o18Xl1NrF5XPTIMTCXSjWxMJtKNfF3dTixeXr3MXN"
.base64 "+s3F1f7uxf1w4fXEwnUoyMTCXSjgxMJ1KNbEwm0o18X11MrF9XPRIMTCXSjWxMJtKNfF3dTixfXrzMXV+vDF/f7Fxf1w5vXEwk0o8cTCXSjhxMJNKNbEwm0o"
.base64 "18XN1PLFzXPWIMTCXSjWxMJtKNfF3dTixc3r9MX1+uvF5f7Zxf1w5fXEwlUo6cTCXSjhxMJVKNbEwm0o18XV1OrF1XPVIMTCXSjWxMJtKNfF3dTixdXr7MX9"
.base64 "cOD1xMJ9KMPEwl0o48TCfSjWxMJtKNfF/dTCxf1z0CDEwl0o1sTCbSjXxd3U4sX968TFhf7QxOJ9O8LF/XDj9cTCZSjbxMJdKOPEwmUo1sTCbSjXxeXU2sXl"
.base64 "c9MgxMJdKNbEwm0o18Xd1OLF5evcxYX+08TiZTvaxYX+1sTiTTvyxYX+1cTiVTvqxf5/AsX+f5oAAQAAxf5/sgACAADF/n+qAAMAAEiDwiBIg+kB"
jne 29b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2, . - rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2

# src/internal/vg_mldsa_bit_pack_avx2.rs  vg_mldsa_bit_pack_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_bit_pack_avx2, @function
rattle_vg_mldsa__vg_mldsa_bit_pack_avx2:
.base64 "idJJiciB+gAAAgA="
je 20f
.base64 "gfoAAAgA"
je 22f
.base64 "gfoAEAAA"
je 24f
.base64 "g/oE"
je 26f
.base64 "uB0AAADE4flu0MTifVjSxe1z0iDF3e/kuAIAAADE4flu6MTifVjtuAHgfwDE4flu8MTifVj2uSAAAAA="
28:
.base64 "xf5vB8XV+sDF9XLgH8X1287F/f7BxOJ9R8LE4v1FwsX9bcjF9XPxBsX968FmSQ9+wsTjfTnAAWZID37ASMHgDEkBwmZFiRBJweoQRYhQAkiDxyBJg8ADSIPp"
.base64 "AQ=="
jne 28b
jmp 27f
26:
.base64 "uBwAAADE4flu0MTifVjSxe1z0iDF3e/kuAQAAADE4flu6MTifVjtuAHgfwDE4flu8MTifVj2uSAAAAA="
29:
.base64 "xf5vB8XV+sDF9XLgH8X1287F/f7BxOJ9R8LE4v1FwsX9bcjF9XPxCMX968FmSQ9+wsTjfTnAAWZID37ASMHgEEkBwkWJEEiDxyBJg8AESIPpAQ=="
jne 29b
27:
jmp 25f
24:
.base64 "uBMAAADE4flu0MTifVjSxe1z0iDF3e/kuAAQAADE4flu6MTifVjtuAHgfwDE4flu8MTifVj2uSAAAAA="
210:
.base64 "xf5vB8XV+sDF9XLgH8X1287F/f7BxOJ9R8LE4v1FwsX9bcjF9XPxGsX968FmSQ9+wsTjfTnAAWZID37ASYnDScHjNE0B2k2JEEjB6AxBiUAISMHoIEGIQAxI"
.base64 "g8cgSYPADUiD6QE="
jne 210b
25:
jmp 23f
22:
.base64 "uAwAAADE4flu0MTifVjSxe1z0iDF3e/kuAAACADE4flu6MTifVjtuAHgfwDE4flu8MTifVj2uSAAAAA="
211:
.base64 "xf5vB8XV+sDF9XLgH8X1287F/f7BxOJ9R8LE4v1FwsTjfQLMM8X1c9kDxON9AsTMxf3rwcTBen8AxON9OcEBxfFz+QbF+XPYBMX568HEwXp/QARIg8cgSYPA"
.base64 "FEiD6QE="
jne 211b
23:
jmp 21f
20:
.base64 "uA4AAADE4flu0MTifVjSxe1z0iC4CgAAAMTh+W7YxOJ9WNvF5XPTIMTjbQLbzMXd7+S4AAACAMTh+W7oxOJ9WO24AeB/AMTh+W7wxOJ9WPa5IAAAAA=="
212:
.base64 "xf5vB8XV+sDF9XLgH8X1287F/f7BxOJ9R8LE4v1Fw8TjfQLMM8X1c9kExON9AsTMxf3rwcTBen8AxON9OcEBxfFz+QfF+XPYAsX568HEwXp/QAJIg8cgSYPA"
.base64 "EkiD6QE="
jne 212b
21:
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_bit_pack_avx2, . - rattle_vg_mldsa__vg_mldsa_bit_pack_avx2

# src/internal/vg_mldsa_rej_bounded_poly_avx2.rs  vg_mldsa_rej_bounded_poly_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2, @function
rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2:
.base64 "g/4C"
je 20f
.base64 "QYP4AEiJmegHAABIianwBwAATImh+AcAAEiJy0iJ1UiJ+UG4QgAAAA=="
je 22f
.base64 "QbyIAAAA"
jmp 23f
22:
.base64 "McBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOY"
.base64 "AAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid++iAAAADHSSYnZSYHByAAAAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfvogAAABIicK5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfvogAAAAx0kiJ2UiBwUgDAABBuBABAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SYnE"
23:
.base64 "SIneSIHGSAMAAEmJ2UmBwWgFAAC5EAEAADH/"
lea r11, [rip + rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL]
.base64 "xEF+bwPEQX5vSyDEQX5vU0A="
lea r11, [rip + rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL]
24:
.base64 "xOJ9WgbEwn0AwMX1cdAExON9DsGqxbXbwMWtZcjF9WPJxf3XwYnCgeL/AAAAwegYAdIBwMTBfm8U08TBfm8cw8TjbTjTAcTifQDCxMF6fwR5SQO8k2AQAADE"
.base64 "4305wAHEwXp/BHlJA7yDYBAAAEiDxghIg+kISIH/AAEAAEgZwEghyA=="
jne 24b
.base64 "xfh3SIH/AAEAAA=="
jb 25f
jmp 26f
25:
.base64 "SIm74AcAAEiJ376IAAAATIniSInZSIHBWAQAAEG4EAEAAEmJ2UmBwcgAAAA="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIneSIHGWAQAAEmJ2UmBwWgFAAC5EAEAAEiLu+AHAAA="
27:
.base64 "D7YGicKD4g/B6ARmQYkUeYP6CUiD1wBmQYkEeYP4CUiD1wBIg8YBSIPpAUiB/wABAABIGcBIIcg="
jne 27b
26:
.base64 "uAQABABmSA9u4GYPcOQAuAHgAeBmSA9u6GYPcO0AuH8AfwBmSA9u8GYPcPYASIneSIHGaAUAAEiJ6rkgAAAA"
28:
.base64 "8w9vBmYPb8xmD/nIZg9v0WYPceIPZg9v2mYP291mD/3LZg/b1mYPb8FmD2HCZg9pyvMPfwLzD39KEEiDxhBIg8IgSIPpAQ=="
jne 28b
.base64 "SIn4SMHoCEiLq/AHAABMi6P4BwAASIub6AcAAA=="
jmp 21f
20:
.base64 "QYP4AEiJmegHAABIianwBwAATImh+AcAAEiJy0iJ1UiJ+UG4QgAAAA=="
je 29f
.base64 "QbyIAAAA"
jmp 210f
29:
.base64 "McBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOY"
.base64 "AAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid++iAAAADHSSYnZSYHByAAAAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfvogAAABIicK5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SInfvogAAAAx0kiJ2UiBwUgDAABBuBABAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SYnE"
210:
.base64 "SIneSIHGSAMAAEmJ2UmBwWgFAAC5EAEAADH/"
lea r11, [rip + rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL]
.base64 "xEF+bwPEQX5vSyDEQX5vUyA="
lea r11, [rip + rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL]
211:
.base64 "xOJ9WgbEwn0AwMX1cdAExON9DsGqxbXbwMWtZcjF9WPJxf3XwYnCgeL/AAAAwegYAdIBwMTBfm8U08TBfm8cw8TjbTjTAcTifQDCxMF6fwR5SQO8k2AQAADE"
.base64 "4305wAHEwXp/BHlJA7yDYBAAAEiDxghIg+kISIH/AAEAAEgZwEghyA=="
jne 211b
.base64 "xfh3SIH/AAEAAA=="
jb 212f
jmp 213f
212:
.base64 "SIm74AcAAEiJ376IAAAATIniSInZSIHBWAQAAEG4EAEAAEmJ2UmBwcgAAAA="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIneSIHGWAQAAEmJ2UmBwWgFAAC5EAEAAEiLu+AHAAA="
214:
.base64 "D7YGicKD4g/B6ARmQYkUeYP6D0iD1wBmQYkEeYP4D0iD1wBIg8YBSIPpAUiB/wABAABIGcBIIcg="
jne 214b
213:
.base64 "uAIAAgBmSA9u4GYPcOQAuAHgAeBmSA9u6GYPcO0AuH8AfwBmSA9u8GYPcPYAuAkACQBmSA9u+GYPcP8AuAoACgBmTA9uwGZFD3DAALgEAAQAZkwPbshmRQ9w"
.base64 "yQC4BQAFAGZMD27QZkUPcNIASIneSIHGaAUAAEiJ6rkgAAAA"
215:
.base64 "8w9vBmYPb8hmD2XPZkEP28hmD/nBZg9vyGZBD2XJZkEP28pmD/nBZg9vzGYP+chmD2/RZg9x4g9mD2/aZg/b3WYP/ctmD9vWZg9vwWYPYcJmD2nK8w9/AvMP"
.base64 "f0oQSIPGEEiDwiBIg+kB"
jne 215b
.base64 "SIn4SMHoCEiLq/AHAABMi6P4BwAASIub6AcAAA=="
21:
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2, . - rattle_vg_mldsa__vg_mldsa_rej_bounded_poly_avx2

# src/internal/vg_mldsa44_keygen_shared.rs  vg_mldsa44_keygen_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa44_keygen_shared, @function
rattle_vg_mldsa__vg_mldsa44_keygen_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAAuAQAAACIg4ADAAC4BAAAAIiDgQMAADHASIkDSIlD"
.base64 "CEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJg4gAAABIiYOQAAAASImDmAAAAEiJg6AA"
.base64 "AABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJIielIg8EAQbggAAAASYnZSYHByAAAAP9UJEhIid9Ig8cAvogAAAC6IAAAAEiJ"
.base64 "2UiBwYADAABBuAIAAABJidlJgcHIAAAA/1QkSEiJ30iDxwC+iAAAALoiAAAAuR8AAABJidhJgcDIAAAA/1QkUEiJ30iDxwC+iAAAADHSSInZSIHBAAQAAEG4"
.base64 "gAAAAEmJ2UmBwcgAAAD/VCRYSInfSIHHwAQAAEiJ3kiBxiAEAAC5CAAAAA=="
20:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 20b
.base64 "McCIgwEFAABIid9IgceABQAASIneSIHGAAQAALkEAAAA"
21:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 21b
.base64 "SInfSIHHogUAAEiJ3kiBxgAEAAC5BAAAAA=="
22:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 22b
.base64 "SInfSIHHxAUAAEiJ3kiBxgAEAAC5BAAAAA=="
23:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 23b
.base64 "SInfSIHH5gUAAEiJ3kiBxgAEAAC5BAAAAA=="
24:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 24b
.base64 "SInfSIHHCAYAAEiJ3kiBxgAEAAC5BAAAAA=="
25:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 25b
.base64 "SInfSIHHKgYAAEiJ3kiBxgAEAAC5BAAAAA=="
26:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 26b
.base64 "SInfSIHHTAYAAEiJ3kiBxgAEAAC5BAAAAA=="
27:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 27b
.base64 "SInfSIHHbgYAAEiJ3kiBxgAEAAC5BAAAAA=="
28:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 28b
.base64 "McCIg6AFAAAxwIiDoQUAALgBAAAAiIPCBQAAMcCIg8MFAAC4AgAAAIiD5AUAADHAiIPlBQAAuAMAAACIgwYGAAAxwIiDBwYAADHAiIMoBgAAuAEAAACIgykG"
.base64 "AAC4AQAAAIiDSgYAALgBAAAAiINLBgAAuAIAAACIg2wGAAC4AQAAAIiDbQYAALgDAAAAiIOOBgAAuAEAAACIg48GAABIid9IgceABQAASIneSIHGABAAAEiJ"
.base64 "2kiBwgB8AAD/VCQghcA="
je 29f
jmp 210f
29:
.base64 "QSHHSInfSIHHABAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
210:
.base64 "McCIg6AFAAC4AgAAAIiDoQUAALgBAAAAiIPCBQAAuAIAAACIg8MFAAC4AgAAAIiD5AUAALgCAAAAiIPlBQAAuAMAAACIgwYGAAC4AgAAAIiDBwYAADHAiIMo"
.base64 "BgAAuAMAAACIgykGAAC4AQAAAIiDSgYAALgDAAAAiINLBgAAuAIAAACIg2wGAAC4AwAAAIiDbQYAALgDAAAAiIOOBgAAuAMAAACIg48GAABIid9IgceABQAA"
.base64 "SIneSIHGADAAAEiJ2kiBwgB8AAD/VCQghcA="
je 211f
jmp 212f
211:
.base64 "QSHHSInfSIHHADAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
212:
.base64 "SInfSIHHwAQAAL4AAAAASInaSIHCAHwAAP9UJChBicYxwIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgBQAABIidlIgcEAfAAARYnw/1QkQEEhx0iJ30iB"
.base64 "xwBQAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAEAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAVAAASInZSIHBAIQAAEWJ8P9UJEBBIcdIid9IgccAVAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAIAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAWAAASInZSIHBAIwAAEWJ8P9UJEBBIcdIid9IgccAWAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAMAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAXAAASInZSIHBAJQAAEWJ8P9UJEBBIcdIid9IgccAXAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4EAAAASInaSIHCAHwAAP9UJChBica4BAAAAIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgBgAABIidlIgcEAfAAARYnw/1QkQEEhx0iJ"
.base64 "30iBxwBgAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAUAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAZAAASInZSIHBAIQAAEWJ8P9UJEBBIcdIid9IgccAZAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAYAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAaAAASInZSIHBAIwAAEWJ8P9UJEBBIcdIid9IgccAaAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAcAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAbAAASInZSIHBAJQAAEWJ8P9UJEBBIcdIid9IgccAbAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "TInnSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
213:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 213b
.base64 "TInvSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
214:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 214b
.base64 "TInvSIPHIEiJ3kiBxmAEAAC5BAAAAA=="
215:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 215b
.base64 "SInfSIHHAFAAAL4CAAAAugIAAABMielIgcGAAAAAQbhgAAAA/1QkOEiJ30iBxwBUAAC+AgAAALoCAAAATInpSIHB4AAAAEG4YAAAAP9UJDhIid9IgccAWAAA"
.base64 "vgIAAAC6AgAAAEyJ6UiBwUABAABBuGAAAAD/VCQ4SInfSIHHAFwAAL4CAAAAugIAAABMielIgcGgAQAAQbhgAAAA/1QkOEiJ30iBxwBgAAC+AgAAALoCAAAA"
.base64 "TInpSIHBAAIAAEG4YAAAAP9UJDhIid9IgccAZAAAvgIAAAC6AgAAAEyJ6UiBwWACAABBuGAAAAD/VCQ4SInfSIHHAGgAAL4CAAAAugIAAABMielIgcHAAgAA"
.base64 "QbhgAAAA/1QkOEiJ30iBxwBsAAC+AgAAALoCAAAATInpSIHBIAMAAEG4YAAAAP9UJDhIid9IgccAUAAASIneSIHGAAgAAP9UJAhIid9IgccAVAAASIneSIHG"
.base64 "AAgAAP9UJAhIid9IgccAWAAASIneSIHGAAgAAP9UJAhIid9IgccAXAAASIneSIHGAAgAAP9UJAhIid9IgccAcAAASIneSIHGABAAAEiJ2kiBwgBQAAD/VCQQ"
.base64 "SInfSIHHAHAAAEiJ3kiBxgAIAAD/VCQwSInfSIHHAHAAAEiJ3kiBxgBgAABMieJIg8IgTInpSIHBgAMAAP9UJBhIid9IgccAcAAASIneSIHGACAAAEiJ2kiB"
.base64 "wgBQAAD/VCQQSInfSIHHAHAAAEiJ3kiBxgAIAAD/VCQwSInfSIHHAHAAAEiJ3kiBxgBkAABMieJIgcJgAQAATInpSIHBIAUAAP9UJBhIid9IgccAcAAASIne"
.base64 "SIHGADAAAEiJ2kiBwgBQAAD/VCQQSInfSIHHAHAAAEiJ3kiBxgAIAAD/VCQwSInfSIHHAHAAAEiJ3kiBxgBoAABMieJIgcKgAgAATInpSIHBwAYAAP9UJBhI"
.base64 "id9IgccAcAAASIneSIHGAEAAAEiJ2kiBwgBQAAD/VCQQSInfSIHHAHAAAEiJ3kiBxgAIAAD/VCQwSInfSIHHAHAAAEiJ3kiBxgBsAABMieJIgcLgAwAATInp"
.base64 "SIHBYAgAAP9UJBgxwEiJA0iJQwhIiUMQSIlDGEiJQyBIiUMoSIlDMEiJQzhIiUNASIlDSEiJQ1BIiUNYSIlDYEiJQ2hIiUNwSIlDeEiJg4AAAABIiYOIAAAA"
.base64 "SImDkAAAAEiJg5gAAABIiYOgAAAASImDqAAAAEiJg7AAAABIiYO4AAAASImDwAAAAEiJ30iDxwC+iAAAADHSTInhSIPBAEG4IAUAAEmJ2UmBwcgAAAD/VCRI"
.base64 "SInfSIPHAL6IAAAAulgAAAC5HwAAAEmJ2EmBwMgAAAD/VCRQSInfSIPHAL6IAAAAMdJMielIg8FAQbhAAAAASYnZSYHByAAAAP9UJFhEifhMi7twAwAATIuz"
.base64 "aAMAAEyLq2ADAABMi6NYAwAASIurUAMAAEiLm0gDAADD"
.size rattle_vg_mldsa__vg_mldsa44_keygen_shared, . - rattle_vg_mldsa__vg_mldsa44_keygen_shared

# src/internal/vg_mldsa_mask.rs  vg_mldsa_mask
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_mask, @function
rattle_vg_mldsa__vg_mldsa_mask:
.base64 "MdIpwmZID27CZg9wwAA="
20:
.base64 "8w9vD2YP28jzD38PSIPHEEiD6QE="
jne 20b
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_mask, . - rattle_vg_mldsa__vg_mldsa_mask

# src/internal/vg_mldsa44_sign_with_cache_avx2.rs  vg_mldsa44_sign_with_cache_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa44_sign_with_cache_avx2, @function
rattle_vg_mldsa__vg_mldsa44_sign_with_cache_avx2:
.base64 "SI2kJGj///8="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot4_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_high_pack_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_low_bits_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_make_hint_avx2]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_windows_avx2]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJGg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJHA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJHg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SImEJIAAAAA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SImEJIgAAAA="
call rattle_vg_mldsa__vg_mldsa44_sign_with_cache_body
.base64 "SI2kJJgAAADD"
.size rattle_vg_mldsa__vg_mldsa44_sign_with_cache_avx2, . - rattle_vg_mldsa__vg_mldsa44_sign_with_cache_avx2

# src/internal/vg_mldsa_montgomery_multiply_ntt_avx2.rs  vg_mldsa_montgomery_multiply_ntt_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2, @function
rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2:
.base64 "SYn4xf5vt+ADAAC4AeB/AMRh+W74xEJ9WP+4/99//MRh+W7wxEJ9WPa4/xkkAMRh+W7YxEJ9WNu5HwAAAA=="
20:
.base64 "xf5vHsV+byrF/m8vxEF9cOX1xf1w4/XFlfTbxZ305MWN9NPFhfTSxeXU2sXlc9MgxY301MWF9NLF3dTixeXr3MTBZfrfxe1y4x/FhdvSxeX+2sX+fx9Ig8cg"
.base64 "SIPGIEiDwiBIg+kB"
jne 20b
.base64 "xf5vHsV+byrF/W/uxEF9cOX1xf1w4/XFlfTbxZ305MWN9NPFhfTSxeXU2sXlc9MgxY301MWF9NLF3dTixeXr3MTBZfrfxe1y4x/FhdvSxeX+2sX+fx/F+HfD"
.size rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2, . - rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2

# src/internal/vg_mldsa_add_avx2.rs  vg_mldsa_add_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_add_avx2, @function
rattle_vg_mldsa__vg_mldsa_add_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uSAAAAA="
20:
.base64 "xf5vB8X+bw7F/f7BxMF9+sfF7XLgH8WF29LF/f7Cxf5/B0iDxyBIg8YgSIPpAQ=="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_add_avx2, . - rattle_vg_mldsa__vg_mldsa_add_avx2

# src/internal/vg_mldsa_sub_avx2.rs  vg_mldsa_sub_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_sub_avx2, @function
rattle_vg_mldsa__vg_mldsa_sub_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uSAAAAA="
20:
.base64 "xf5vB8X+bw7F/frBxe1y4B/FhdvSxf3+wsX+fwdIg8cgSIPGIEiD6QE="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_sub_avx2, . - rattle_vg_mldsa__vg_mldsa_sub_avx2

# src/internal/vg_mldsa_expand_mask_poly4_avx2.rs  vg_mldsa_expand_mask_poly4_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2, @function
rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2:
.base64 "SImZ4BMAAEiJqegTAABMiaHwEwAATImp+BMAAEyJsQAUAABIictJifxJidVJifZMiedIid5IgcZACQAASIna"
call rattle_vg_mldsa__vg_shake256_66x4_avx2
.base64 "SInfSIHHQAkAAEyJ8U2J6EmDwAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHH6AsAAEyJ8U2J6EmBwAAEAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHkA4AAEyJ8U2J6EmBwAAIAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHOBEAAEyJ8U2J6EmBwAAMAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "TIuzABQAAEyLq/gTAABMi6PwEwAASIur6BMAAEiLm+ATAADD"
.size rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2, . - rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2

# src/internal/vg_shake256_66x4_avx2.rs  vg_shake256_66x4_avx2
.p2align 6
.type rattle_vg_mldsa__vg_shake256_66x4_avx2, @function
rattle_vg_mldsa__vg_shake256_66x4_avx2:
.base64 "SYn7SYnwSInXSInWSIHGIAMAAEiJ0UiBwUAJAABIx8ABAAAAxOH5bsDE4n1ZwMX+f4dABgAASMfAgoAAAMTh+W7AxOJ9WcDF/n+HYAYAAEi4ioAAAAAAAIDE"
.base64 "4fluwMTifVnAxf5/h4AGAABIuACAAIAAAACAxOH5bsDE4n1ZwMX+f4egBgAASMfAi4AAAMTh+W7AxOJ9WcDF/n+HwAYAAEi4AQAAgAAAAADE4fluwMTifVnA"
.base64 "xf5/h+AGAABIuIGAAIAAAACAxOH5bsDE4n1ZwMX+f4cABwAASLgJgAAAAAAAgMTh+W7AxOJ9WcDF/n+HIAcAAEjHwIoAAADE4fluwMTifVnAxf5/h0AHAABI"
.base64 "x8CIAAAAxOH5bsDE4n1ZwMX+f4dgBwAASLgJgACAAAAAAMTh+W7AxOJ9WcDF/n+HgAcAAEi4CgAAgAAAAADE4fluwMTifVnAxf5/h6AHAABIuIuAAIAAAAAA"
.base64 "xOH5bsDE4n1ZwMX+f4fABwAASLiLAAAAAAAAgMTh+W7AxOJ9WcDF/n+H4AcAAEi4iYAAAAAAAIDE4fluwMTifVnAxf5/hwAIAABIuAOAAAAAAACAxOH5bsDE"
.base64 "4n1ZwMX+f4cgCAAASLgCgAAAAAAAgMTh+W7AxOJ9WcDF/n+HQAgAAEi4gAAAAAAAAIDE4fluwMTifVnAxf5/h2AIAABIx8AKgAAAxOH5bsDE4n1ZwMX+f4eA"
.base64 "CAAASLgKAACAAAAAgMTh+W7AxOJ9WcDF/n+HoAgAAEi4gYAAgAAAAIDE4fluwMTifVnAxf5/h8AIAABIuICAAAAAAACAxOH5bsDE4n1ZwMX+f4fgCAAASLgB"
.base64 "AACAAAAAAMTh+W7AxOJ9WcDF/n+HAAkAAEi4CIAAgAAAAIDE4fluwMTifVnAxf5/hyAJAADF/e/Axf5/B8X+f0cgxf5/R0DF/n9HYMX+f4eAAAAAxf5/h6AA"
.base64 "AADF/n+HwAAAAMX+f4fgAAAAxf5/hwABAADF/n+HIAEAAMX+f4dAAQAAxf5/h2ABAADF/n+HgAEAAMX+f4egAQAAxf5/h8ABAADF/n+H4AEAAMX+f4cAAgAA"
.base64 "xf5/hyACAADF/n+HQAIAAMX+f4dgAgAAxf5/h4ACAADF/n+HoAIAAMX+f4fAAgAAxf5/h+ACAADF/n+HAAMAAEi6AAAAAAAAAIBJiwNIiQdJi0MISIlHIEmL"
.base64 "QxBIiUdASYtDGEiJR2BJi0MgSImHgAAAAEmLQyhIiYegAAAASYtDMEiJh8AAAABJi0M4SImH4AAAAEEPt0NADQAAHwBIiYcAAQAASImXAAIAAEmLQ0JIiUcI"
.base64 "SYtDSkiJRyhJi0NSSIlHSEmLQ1pIiUdoSYtDYkiJh4gAAABJi0NqSImHqAAAAEmLQ3JIiYfIAAAASYtDekiJh+gAAABBD7eDggAAAA0AAB8ASImHCAEAAEiJ"
.base64 "lwgCAABJi4OEAAAASIlHEEmLg4wAAABIiUcwSYuDlAAAAEiJR1BJi4OcAAAASIlHcEmLg6QAAABIiYeQAAAASYuDrAAAAEiJh7AAAABJi4O0AAAASImH0AAA"
.base64 "AEmLg7wAAABIiYfwAAAAQQ+3g8QAAAANAAAfAEiJhxABAABIiZcQAgAASYuDxgAAAEiJRxhJi4POAAAASIlHOEmLg9YAAABIiUdYSYuD3gAAAEiJR3hJi4Pm"
.base64 "AAAASImHmAAAAEmLg+4AAABIiYe4AAAASYuD9gAAAEiJh9gAAABJi4P+AAAASImH+AAAAEEPt4MGAQAADQAAHwBIiYcYAQAASImXGAIAAEG6BQAAAA=="
20:
.base64 "SIn6SIHCQAYAAMV+bx/FJe+foAAAAMUl759AAQAAxSXvn+ABAADFJe+fgAIAAMV+b2cgxR3vp8AAAADFHe+nYAEAAMUd76cAAgAAxR3vp6ACAADFfm9vQMUV"
.base64 "76/gAAAAxRXvr4ABAADFFe+vIAIAAMUV76/AAgAAxX5vd2DFDe+3AAEAAMUN77egAQAAxQ3vt0ACAADFDe+34AIAAMV+b7+AAAAAxQXvvyABAADFBe+/wAEA"
.base64 "AMUF779gAgAAxQXvvwADAAA="
21:
.base64 "xMEtc/QBxMFVc9Q/xa3r7cWF7+3EwS1z9QHEwU1z1T/Frev2xaXv9sTBLXP2AcTBRXPWP8Wt6//Fne//xMEtc/cBxME9c9c/xEE968LEQT3vxcTBLXPzAcTB"
.base64 "NXPTP8RBNevKxEE1787F/m8Hxf3vxcX+b4/AAAAAxfXvzsWtc/EsxfVz0RTFrevJxf5vl4ABAADF7e/Xxa1z8ivF7XPSFcWt69LF/m+fQAIAAMW979vFrXPz"
.base64 "FcXlc9Mrxa3r28X+b6cAAwAAxbXv5MWtc/QOxd1z1DLFrevkxXXf2sUl79jFJe8axX5/HsVt3+PFHe/hxX5/ZiDFZd/sxRXv6sV+f25AxV3f8MUN7/PFfn92"
.base64 "YMV93/nFBe/8xX5/voAAAADF/m9HYMW978DFrXPwHMX9c9Akxa3rwMX+b48gAQAAxbXvycWtc/EUxfVz0SzFrevJxf5vl0ABAADF7e/Vxa1z8gPF7XPSPcWt"
.base64 "69LF/m+fAAIAAMXl797FrXPzLcXlc9MTxa3r28X+b6fAAgAAxd3v58Wtc/Q9xd1z1APFrevkxXXf0sUt79DFfn+WoAAAAMRBJe/axW3f08Ut79HFfn+WwAAA"
.base64 "AMRBHe/ixWXf1MUt79LFfn+W4AAAAMRBFe/qxV3f0MUt79PFfn+WAAEAAMRBDe/yxX3f0cUt79TFfn+WIAEAAMRBBe/6xf5vRyDF/e/Gxa1z8AHF/XPQP8Wt"
.base64 "68DF/m+P4AAAAMX178/FrXPxBsX1c9E6xa3rycX+b5egAQAAxb3v0sWtc/IZxe1z0ifFrevSxf5vn2ACAADFte/bxa1z8wjF5XPTOMWt69vF/m+ngAIAAMXd"
.base64 "7+XFrXP0EsXdc9Quxa3r5MV139LFLe/QxX5/lkABAADEQSXv2sVt39PFLe/RxX5/lmABAADEQR3v4sVl39TFLe/SxX5/loABAADEQRXv6sVd39DFLe/TxX5/"
.base64 "lqABAADEQQ3v8sV939HFLe/UxX5/lsABAADEQQXv+sX+b4eAAAAAxbXvwMWtc/Abxf1z0CXFrevAxf5vj6AAAADF9e/Nxa1z8STF9XPRHMWt68nF/m+XYAEA"
.base64 "AMXt79bFrXPyCsXtc9I2xa3r0sX+b58gAgAAxeXv38Wtc/MPxeVz0zHFrevbxf5vp+ACAADFve/kxa1z9DjF3XPUCMWt6+TFdd/SxS3v0MV+f5bgAQAAxEEl"
.base64 "79rFbd/TxS3v0cV+f5YAAgAAxEEd7+LFZd/UxS3v0sV+f5YgAgAAxEEV7+rFXd/QxS3v08V+f5ZAAgAAxEEN7/LFfd/RxS3v1MV+f5ZgAgAAxEEF7/rF/m9H"
.base64 "QMX978fFrXPwPsX9c9ACxa3rwMX+b48AAQAAxb3vycWtc/E3xfVz0QnFrevJxf5vl8ABAADFte/Sxa1z8ifF7XPSGcWt69LF/m+f4AEAAMXl793FrXPzKcXl"
.base64 "c9MXxa3r28X+b6egAgAAxd3v5sWtc/QCxd1z1D7FrevkxXXf0sUt79DFfn+WgAIAAMRBJe/axW3f08Ut79HFfn+WoAIAAMRBHe/ixWXf1MUt79LFfn+WwAIA"
.base64 "AMRBFe/qxV3f0MUt79PFfn+W4AIAAMRBDe/yxX3f0cUt79TFfn+WAAMAAMRBBe/6SIn4SIn3SInGSIPCIEg5ysTBLXP0AcTBVXPUP8Wt6+3Fhe/txMEtc/UB"
.base64 "xMFNc9U/xa3r9sWl7/bEwS1z9gHEwUVz1j/Frev/xZ3v/8TBLXP3AcTBPXPXP8RBPevCxEE978XEwS1z8wHEwTVz0z/EQTXrysRBNe/Oxf5vB8X978XF/m+P"
.base64 "wAAAAMX1787FrXPxLMX1c9EUxa3rycX+b5eAAQAAxe3v18Wtc/Irxe1z0hXFrevSxf5vn0ACAADFve/bxa1z8xXF5XPTK8Wt69vF/m+nAAMAAMW17+TFrXP0"
.base64 "DsXdc9Qyxa3r5MV139rFJe/YxSXvGsV+fx7Fbd/jxR3v4cV+f2YgxWXf7MUV7+rFfn9uQMVd3/DFDe/zxX5/dmDFfd/5xQXv/MV+f76AAAAAxf5vR2DFve/A"
.base64 "xa1z8BzF/XPQJMWt68DF/m+PIAEAAMW178nFrXPxFMX1c9Esxa3rycX+b5dAAQAAxe3v1cWtc/IDxe1z0j3FrevSxf5vnwACAADF5e/exa1z8y3F5XPTE8Wt"
.base64 "69vF/m+nwAIAAMXd7+fFrXP0PcXdc9QDxa3r5MV139LFLe/QxX5/lqAAAADEQSXv2sVt39PFLe/RxX5/lsAAAADEQR3v4sVl39TFLe/SxX5/luAAAADEQRXv"
.base64 "6sVd39DFLe/TxX5/lgABAADEQQ3v8sV939HFLe/UxX5/liABAADEQQXv+sX+b0cgxf3vxsWtc/ABxf1z0D/FrevAxf5vj+AAAADF9e/Pxa1z8QbF9XPROsWt"
.base64 "68nF/m+XoAEAAMW979LFrXPyGcXtc9Inxa3r0sX+b59gAgAAxbXv28Wtc/MIxeVz0zjFrevbxf5vp4ACAADF3e/lxa1z9BLF3XPULsWt6+TFdd/SxS3v0MV+"
.base64 "f5ZAAQAAxEEl79rFbd/TxS3v0cV+f5ZgAQAAxEEd7+LFZd/UxS3v0sV+f5aAAQAAxEEV7+rFXd/QxS3v08V+f5agAQAAxEEN7/LFfd/RxS3v1MV+f5bAAQAA"
.base64 "xEEF7/rF/m+HgAAAAMW178DFrXPwG8X9c9Alxa3rwMX+b4+gAAAAxfXvzcWtc/EkxfVz0RzFrevJxf5vl2ABAADF7e/Wxa1z8grF7XPSNsWt69LF/m+fIAIA"
.base64 "AMXl79/FrXPzD8Xlc9Mxxa3r28X+b6fgAgAAxb3v5MWtc/Q4xd1z1AjFrevkxXXf0sUt79DFfn+W4AEAAMRBJe/axW3f08Ut79HFfn+WAAIAAMRBHe/ixWXf"
.base64 "1MUt79LFfn+WIAIAAMRBFe/qxV3f0MUt79PFfn+WQAIAAMRBDe/yxX3f0cUt79TFfn+WYAIAAMRBBe/6xf5vR0DF/e/Hxa1z8D7F/XPQAsWt68DF/m+PAAEA"
.base64 "AMW978nFrXPxN8X1c9EJxa3rycX+b5fAAQAAxbXv0sWtc/Inxe1z0hnFrevSxf5vn+ABAADF5e/dxa1z8ynF5XPTF8Wt69vF/m+noAIAAMXd7+bFrXP0AsXd"
.base64 "c9Q+xa3r5MV139LFLe/QxX5/loACAADEQSXv2sVt39PFLe/RxX5/lqACAADEQR3v4sVl39TFLe/SxX5/lsACAADEQRXv6sVd39DFLe/TxX5/luACAADEQQ3v"
.base64 "8sV939HFLe/UxX5/lgADAADEQQXv+kiJ+EiJ90iJxkiDwiBIOco="
jne 21b
.base64 "SIsHSYkASItHIEmJQAhIi0dASYlAEEiLR2BJiUAYSIuHgAAAAEmJQCBIi4egAAAASYlAKEiLh8AAAABJiUAwSIuH4AAAAEmJQDhIi4cAAQAASYlAQEiLhyAB"
.base64 "AABJiUBISIuHQAEAAEmJQFBIi4dgAQAASYlAWEiLh4ABAABJiUBgSIuHoAEAAEmJQGhIi4fAAQAASYlAcEiLh+ABAABJiUB4SIuHAAIAAEmJgIAAAABIi0cI"
.base64 "SYmAqAIAAEiLRyhJiYCwAgAASItHSEmJgLgCAABIi0doSYmAwAIAAEiLh4gAAABJiYDIAgAASIuHqAAAAEmJgNACAABIi4fIAAAASYmA2AIAAEiLh+gAAABJ"
.base64 "iYDgAgAASIuHCAEAAEmJgOgCAABIi4coAQAASYmA8AIAAEiLh0gBAABJiYD4AgAASIuHaAEAAEmJgAADAABIi4eIAQAASYmACAMAAEiLh6gBAABJiYAQAwAA"
.base64 "SIuHyAEAAEmJgBgDAABIi4foAQAASYmAIAMAAEiLhwgCAABJiYAoAwAASItHEEmJgFAFAABIi0cwSYmAWAUAAEiLR1BJiYBgBQAASItHcEmJgGgFAABIi4eQ"
.base64 "AAAASYmAcAUAAEiLh7AAAABJiYB4BQAASIuH0AAAAEmJgIAFAABIi4fwAAAASYmAiAUAAEiLhxABAABJiYCQBQAASIuHMAEAAEmJgJgFAABIi4dQAQAASYmA"
.base64 "oAUAAEiLh3ABAABJiYCoBQAASIuHkAEAAEmJgLAFAABIi4ewAQAASYmAuAUAAEiLh9ABAABJiYDABQAASIuH8AEAAEmJgMgFAABIi4cQAgAASYmA0AUAAEiL"
.base64 "RxhJiYD4BwAASItHOEmJgAAIAABIi0dYSYmACAgAAEiLR3hJiYAQCAAASIuHmAAAAEmJgBgIAABIi4e4AAAASYmAIAgAAEiLh9gAAABJiYAoCAAASIuH+AAA"
.base64 "AEmJgDAIAABIi4cYAQAASYmAOAgAAEiLhzgBAABJiYBACAAASIuHWAEAAEmJgEgIAABIi4d4AQAASYmAUAgAAEiLh5gBAABJiYBYCAAASIuHuAEAAEmJgGAI"
.base64 "AABIi4fYAQAASYmAaAgAAEiLh/gBAABJiYBwCAAASIuHGAIAAEmJgHgIAABJgcCIAAAASYPqAQ=="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_shake256_66x4_avx2, . - rattle_vg_mldsa__vg_shake256_66x4_avx2

# src/internal/vg_mldsa_bit_unpack_avx2.rs  vg_mldsa_bit_unpack_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2, @function
rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2:
.base64 "iclMicaB+QAAAgA="
je 20f
.base64 "gfkAAAgA"
je 22f
.base64 "gfkAEAAA"
je 24f
.base64 "g/kE"
je 26f
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vEMX+b1gguAcAAADE4flu4MTifVjkuAIAAADE4flu6MTifVjtuAHgfwDE4flu8MTifVj2uSAAAAA="
28:
.base64 "D7ZHAkjB4BBED7cfTAHYxOH5bsAPtkcCSMHgEEQPtx9MAdjE4fluyMTjfTjBAcTifQDCxOJ9RcPF/dvExdX6wMX1cuAfxfXbzsX9/sHF/n8GSIPHA0iDxiBI"
.base64 "g+kB"
jne 28b
jmp 27f
26:
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vUEDF/m9YYLgPAAAAxOH5buDE4n1Y5LgEAAAAxOH5bujE4n1Y7bgB4H8AxOH5bvDE4n1Y9rkgAAAA"
29:
.base64 "iwfE4fluwIsHxOH5bsjE4304wQHE4n0AwsTifUXDxf3bxMXV+sDF9XLgH8X1287F/f7Bxf5/BkiDxwRIg8YgSIPpAQ=="
jne 29b
27:
jmp 25f
24:
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vkMAAAADF/m+Y4AAAALj/HwAAxOH5buDE4n1Y5LgAEAAAxOH5bujE4n1Y7bgB4H8AxOH5bvDE4n1Y9rkgAAAA"
210:
.base64 "SIsHxOH5bsBIi0cFxOH5bsjE4304wQHE4n0AwsTifUXDxf3bxMXV+sDF9XLgH8X1287F/f7Bxf5/BkiDxw1Ig8YgSIPpAQ=="
jne 210b
25:
jmp 23f
22:
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vkEABAADF/m+YYAEAALj//w8AxOH5buDE4n1Y5LgAAAgAxOH5bujE4n1Y7bgB4H8AxOH5bvDE4n1Y9rkgAAAA"
211:
.base64 "xfpvB8X6b08ExON9OMEBxOJ9AMLE4n1Fw8X928TF1frAxfVy4B/F9dvOxf3+wcX+fwZIg8cUSIPGIEiD6QE="
jne 211b
23:
jmp 21f
20:
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vkAABAADF/m+YIAEAALj//wMAxOH5buDE4n1Y5LgAAAIAxOH5bujE4n1Y7bgB4H8AxOH5bvDE4n1Y9rkgAAAA"
212:
.base64 "xfpvB8X6b08CxON9OMEBxOJ9AMLE4n1Fw8X928TF1frAxfVy4B/F9dvOxf3+wcX+fwZIg8cSSIPGIEiD6QE="
jne 212b
21:
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2, . - rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2

# src/internal/vg_mldsa_high_pack_avx2.rs  vg_mldsa_high_pack_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_high_pack_avx2, @function
rattle_vg_mldsa__vg_mldsa_high_pack_avx2:
.base64 "ifaB/gD/AwBIif5JidA="
je 20f
.base64 "uP90AQDEYfluwMRCfVjAuBZYFljEYfluyMRCfVjJuCwALADEYflu0MRCfVjSuAEAQADEYflu2MRCfVjbuAEAABDEYflu4MRCfVjk"
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_W1_TBL]
.base64 "xf5vKMX+b3AguQgAAAA="
22:
.base64 "xf5vBsX+b04gxb3+wMW9/snF/XLQCMX1ctEIxf1rwcW15cDF/XHQCMTBffnKxfVx4Q/F/dvBxaX1wMX9b+DF/m9GQMX+b05gxb3+wMW9/snF/XLQCMX1ctEI"
.base64 "xf1rwcW15cDF/XHQCMTBffnKxfVx4Q/F/dvBxaX1wMXda+DFnfXkxOP9AOTYxOJdAOXE4k025MTBen8gxON9OeQBZkgPfuBJiUAQSYPAGEiBxoAAAABIg+kB"
jne 22b
jmp 21f
20:
.base64 "uP//AwDEYfluwMRCfVjAuBBAEEDEYfluyMRCfVjJuA8ADwDEYflu0MRCfVjSuAEAEADEYflu2MRCfVjbuAEAAAHEYflu4MRCfVjkuQgAAAA="
23:
.base64 "xf5vBsX+b04gxb3+wMW9/snF/XLQCMX1ctEIxf1rwcW15cDF/XHQCcWt28DFpfXAxf1v4MX+b0ZAxf5vTmDFvf7Axb3+ycX9ctAIxfVy0QjF/WvBxbXlwMX9"
.base64 "cdAJxa3bwMWl9cDF3WvgxZ315MTjfTngAcX5cvAQxdnr4MTBen8gSYPAEEiBxoAAAABIg+kB"
jne 23b
21:
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_high_pack_avx2, . - rattle_vg_mldsa__vg_mldsa_high_pack_avx2

# src/internal/vg_mldsa_low_bits_avx2.rs  vg_mldsa_low_bits_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_low_bits_avx2, @function
rattle_vg_mldsa__vg_mldsa_low_bits_avx2:
.base64 "ifaB/gD/AwBJidI="
je 20f
.base64 "uH8AAADEYfluwMRCfVjAuAAAgADEYfluyMRCfVjJuCwAAADEYflu0MRCfVjSuAHgfwDEYflu+MRCfVj/uSAAAAA="
22:
.base64 "xf5vB8X9b9jFvf7Axf1y0AfF/W/Ixe1y8QHF/f7Cxe1y8QPF/f7Cxe1y8QrF/f7Cxe1y8QvF/f7Cxe1y8Q3F/f7CxbX+wMX9ctAYxMF9+srF9XLhH8X928HF"
.base64 "9XLwC8XtcvANxfX+ysXtcvAOxfX+ysXtcvAPxfX+ysXtcvARxfX+ysXl+tnF9XLjH8WF28nF5f7ZxMF+fxpIg8cgSYPCIEiD6QE="
jne 22b
jmp 21f
20:
.base64 "uH8AAADEYfluwMRCfVjAuAAAIADEYfluyMRCfVjJuBAAAADEYflu0MRCfVjSuAHgfwDEYflu+MRCfVj/uSAAAAA="
23:
.base64 "xf5vB8X9b9jFvf7Axf1y0AfF/W/Ixe1y8QrF/f7CxbX+wMX9ctAWxMF9+srF9XLhH8X928HF9XLwE8XtcvAJxfX6ysXl+tnF9XLjH8WF28nF5f7ZxMF+fxpI"
.base64 "g8cgSYPCIEiD6QE="
jne 23b
21:
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_low_bits_avx2, . - rattle_vg_mldsa__vg_mldsa_low_bits_avx2

# src/internal/vg_mldsa_norm_lt_avx2.rs  vg_mldsa_norm_lt_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_norm_lt_avx2, @function
rattle_vg_mldsa__vg_mldsa_norm_lt_avx2:
.base64 "ifaB/gHgfwA="
jb 20f
.base64 "vgHgfwA="
20:
.base64 "ifDEYfluwMRCfVjAuAHgfwAp8MRh+W7IxEJ9WMm4/////8Rh+W7QxEJ9WNK5IAAAAA=="
21:
.base64 "xf5vB8TBffrIxbX60MX168rFLdvRSIPHIEiD6QE="
jne 21b
.base64 "xMEtcuIfxMF918LF+HdIg8ABSMHoIMM="
.size rattle_vg_mldsa__vg_mldsa_norm_lt_avx2, . - rattle_vg_mldsa__vg_mldsa_norm_lt_avx2

# src/internal/vg_mldsa_make_hint_avx2.rs  vg_mldsa_make_hint_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_make_hint_avx2, @function
rattle_vg_mldsa__vg_mldsa_make_hint_avx2:
.base64 "idKB+gD/AwBJicpBuQAAAAA="
je 20f
.base64 "uH8AAADEYfluwMRCfVjAuAAAgADEYfluyMRCfVjJuCwAAADEYflu0MRCfVjSuAHgfwDEYflu+MRCfVj/uD8AAADEYflu2MRCfVjbuSAAAAA="
22:
.base64 "xf5vBsX+by/F/W/gxb3+wMX9ctAHxf1vyMXtcvEBxf3+wsXtcvEDxf3+wsXtcvEKxf3+wsXtcvELxf3+wsXtcvENxf3+wsW1/sDF/XLQGMTBffrKxfVy4R/F"
.base64 "/dvBxf1v2MXd/sXEwX36x8X1cuAfxYXbycX9/sHFvf7Axf1y0AfF/W/Ixe1y8QHF/f7Cxe1y8QPF/f7Cxe1y8QrF/f7Cxe1y8QvF/f7Cxe1y8Q3F/f7CxbX+"
.base64 "wMX9ctAYxMF9+srF9XLhH8X928HF/e/DxaX+wMX9ctAGxfVy8AfEwX5/AsX918GJwsHqBAHQicLB6ggB0InCweoQAdCD4A9JAcFIg8cgSIPGIEmDwiBIg+kB"
jne 22b
jmp 21f
20:
.base64 "uH8AAADEYfluwMRCfVjAuAAAIADEYfluyMRCfVjJuBAAAADEYflu0MRCfVjSuAHgfwDEYflu+MRCfVj/uD8AAADEYflu2MRCfVjbuSAAAAA="
23:
.base64 "xf5vBsX+by/F/W/gxb3+wMX9ctAHxf1vyMXtcvEKxf3+wsW1/sDF/XLQFsTBffrKxfVy4R/F/dvBxf1v2MXd/sXEwX36x8X1cuAfxYXbycX9/sHFvf7Axf1y"
.base64 "0AfF/W/Ixe1y8QrF/f7CxbX+wMX9ctAWxMF9+srF9XLhH8X928HF/e/DxaX+wMX9ctAGxfVy8AfEwX5/AsX918GJwsHqBAHQicLB6ggB0InCweoQAdCD4A9J"
.base64 "AcFIg8cgSIPGIEmDwiBIg+kB"
jne 23b
21:
.base64 "TInIxfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_make_hint_avx2, . - rattle_vg_mldsa__vg_mldsa_make_hint_avx2

# src/internal/vg_mldsa_add_windows_avx2.rs  vg_mldsa_add_windows_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_add_windows_avx2, @function
rattle_vg_mldsa__vg_mldsa_add_windows_avx2:
.base64 "xEH5bvHEQn1Y9rgB4H8AxGH5bvjEQn1Y/7j/AP8AxGH5buDEQn1Y5EG5AgAAAA=="
20:
.base64 "xd3v5MXV7+3Fze/2xcXv/8RBPe/AxEE178nEQS3v0sRBJe/bSYnK"
21:
.base64 "xf3vwMX178nF7e/SxeXv202Jw005wg=="
jb 22f
jmp 23f
22:
.base64 "TYnT"
23:
.base64 "TSna"
24:
.base64 "iwZIg8YESAHQxf39AMX1/Uggxe39UEDF5f1YYEmD6wE="
jne 24b
.base64 "xR3b6MWV/eTF/XHQCMU9/cDFHdvpxZX97cX1cdEIxTX9ycUd2+rFlf32xe1x0gjFLf3SxR3b68WV/f/F5XHTCMUl/dtNhdI="
jne 21b
.base64 "xMFdYcDEwV1p4MRBPe/Axf1vyMTBfWHAxMF1acjEwV1h0MTBXWngxON9RtkgxON9RsExxONtRswgxONtRtQxxeX+H8TBZfrexZVy4x/EQRXb78WV/tvEwWX6"
.base64 "38WVcuMfxEEV2+/Flf7bxf5/H8X1/k8gxMF1+s7FlXLhH8RBFdvvxZX+ycTBdfrPxZVy4R/EQRXb78WV/snF/n9PIMX9/kdAxMF9+sbFlXLgH8RBFdvvxZX+"
.base64 "wMTBffrHxZVy4B/EQRXb78WV/sDF/n9HQMXt/ldgxMFt+tbFlXLiH8RBFdvvxZX+0sTBbfrXxZVy4h/EQRXb78WV/tLF/n9XYMTBVWHBxMFVaenEQTXvycX9"
.base64 "b8jEwX1hwcTBdWnJxMFVYdHEwVVp6cTjfUbZIMTjfUbBMcTjbUbNIMTjbUbVMcXl/p+AAAAAxMFl+t7FlXLjH8RBFdvvxZX+28TBZfrfxZVy4x/EQRXb78WV"
.base64 "/tvF/n+fgAAAAMX1/o+gAAAAxMF1+s7FlXLhH8RBFdvvxZX+ycTBdfrPxZVy4R/EQRXb78WV/snF/n+PoAAAAMX9/ofAAAAAxMF9+sbFlXLgH8RBFdvvxZX+"
.base64 "wMTBffrHxZVy4B/EQRXb78WV/sDF/n+HwAAAAMXt/pfgAAAAxMFt+tbFlXLiH8RBFdvvxZX+0sTBbfrXxZVy4h/EQRXb78WV/tLF/n+X4AAAAMTBTWHCxMFN"
.base64 "afLEQS3v0sX9b8jEwX1hwsTBdWnKxMFNYdLEwU1p8sTjfUbZIMTjfUbBMcTjbUbOIMTjbUbWMcXl/p8AAQAAxMFl+t7FlXLjH8RBFdvvxZX+28TBZfrfxZVy"
.base64 "4x/EQRXb78WV/tvF/n+fAAEAAMX1/o8gAQAAxMF1+s7FlXLhH8RBFdvvxZX+ycTBdfrPxZVy4R/EQRXb78WV/snF/n+PIAEAAMX9/odAAQAAxMF9+sbFlXLg"
.base64 "H8RBFdvvxZX+wMTBffrHxZVy4B/EQRXb78WV/sDF/n+HQAEAAMXt/pdgAQAAxMFt+tbFlXLiH8RBFdvvxZX+0sTBbfrXxZVy4h/EQRXb78WV/tLF/n+XYAEA"
.base64 "AMTBRWHDxMFFafvEQSXv28X9b8jEwX1hw8TBdWnLxMFFYdPEwUVp+8TjfUbZIMTjfUbBMcTjbUbPIMTjbUbXMcXl/p+AAQAAxMFl+t7FlXLjH8RBFdvvxZX+"
.base64 "28TBZfrfxZVy4x/EQRXb78WV/tvF/n+fgAEAAMX1/o+gAQAAxMF1+s7FlXLhH8RBFdvvxZX+ycTBdfrPxZVy4R/EQRXb78WV/snF/n+PoAEAAMX9/ofAAQAA"
.base64 "xMF9+sbFlXLgH8RBFdvvxZX+wMTBffrHxZVy4B/EQRXb78WV/sDF/n+HwAEAAMXt/pfgAQAAxMFt+tbFlXLiH8RBFdvvxZX+0sTBbfrXxZVy4h/EQRXb78WV"
.base64 "/tLF/n+X4AEAAEiJyEjB4AJIKcZIgcKAAAAASIHHAAIAAEmD6QE="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_add_windows_avx2, . - rattle_vg_mldsa__vg_mldsa_add_windows_avx2

# src/internal/vg_mldsa44_sign_with_cache_body.rs  vg_mldsa44_sign_with_cache_body
.p2align 6
.type rattle_vg_mldsa__vg_mldsa44_sign_with_cache_body, @function
rattle_vg_mldsa__vg_mldsa44_sign_with_cache_body:
.base64 "SYmYSAMAAEmJqFADAABNiaBYAwAATYmoYAMAAE2JsGgDAABNibhwAwAATInDSIn9SYn0SYnVSYnOQb8BAAAATYmIuAMAAEiJ30iBx4AEAABIie5Ig8YAuQIA"
.base64 "AAA="
20:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 20b
.base64 "SInfSIHHogQAAEiJ7kiDxgC5AgAAAA=="
21:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 21b
.base64 "SInfSIHHxAQAAEiJ7kiDxgC5AgAAAA=="
22:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 22b
.base64 "SInfSIHH5gQAAEiJ7kiDxgC5AgAAAA=="
23:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 23b
.base64 "SInfSIHHCAUAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHKgUAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHTAUAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHbgUAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "McCIg6AEAAAxwIiDoQQAALgBAAAAiIPCBAAAMcCIg8MEAAC4AgAAAIiD5AQAADHAiIPlBAAAuAMAAACIgwYFAAAxwIiDBwUAADHAiIMoBQAAuAEAAACIgykF"
.base64 "AAC4AQAAAIiDSgUAALgBAAAAiINLBQAAuAIAAACIg2wFAAC4AQAAAIiDbQUAALgDAAAAiIOOBQAAuAEAAACIg48FAABIid9IgceABAAASIneSIHGAJgAAEiJ"
.base64 "2kiBwgDYAAD/VCQ4QSHHMcCIg6AEAAC4AgAAAIiDoQQAALgBAAAAiIPCBAAAuAIAAACIg8MEAAC4AgAAAIiD5AQAALgCAAAAiIPlBAAAuAMAAACIgwYFAAC4"
.base64 "AgAAAIiDBwUAADHAiIMoBQAAuAMAAACIgykFAAC4AQAAAIiDSgUAALgDAAAAiINLBQAAuAIAAACIg2wFAAC4AwAAAIiDbQUAALgDAAAAiIOOBQAAuAMAAACI"
.base64 "g48FAABIid9IgceABAAASIneSIHGALgAAEiJ2kiBwgDYAAD/VCQ4QSHHRYX/"
jne 28f
jmp 29f
28:
.base64 "SInvSIHHgAAAAEiJ3kiBxgBoAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHH4AAAAEiJ3kiBxgBsAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHQAEAAEiJ3kiBxgBwAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHoAEAAEiJ3kiBxgB0AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHAAIAAEiJ3kiBxgB4AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHYAIAAEiJ3kiBxgB8AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHwAIAAEiJ3kiBxgCAAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHIAMAAEiJ3kiBxgCEAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SIuDuAMAAEiFwA=="
jne 210f
.base64 "SInvSIHHgAMAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwACIAAD/VCRwSInfSIHHAIgAAEiJ3kiBxgAMAAD/VCQISInvSIHHIAUAAL6gAQAAuv8PAAC5ABAAAEmJ"
.base64 "2EmBwACMAAD/VCRwSInfSIHHAIwAAEiJ3kiBxgAMAAD/VCQISInvSIHHwAYAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwACQAAD/VCRwSInfSIHHAJAAAEiJ3kiB"
.base64 "xgAMAAD/VCQISInvSIHHYAgAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwACUAAD/VCRwSInfSIHHAJQAAEiJ3kiBxgAMAAD/VCQI"
jmp 211f
210:
.base64 "SInfSIHHAIgAAEiJ7kiBxgAqAAC5AAEAAA=="
212:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 212b
211:
.base64 "McBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOY"
.base64 "AAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid9Ig8cAvogAAAAx0kiJ6UiDwSBBuCAAAABJidlJgcHIAAAA/5QkgAAAAEiJ30iDxwC+"
.base64 "iAAAALogAAAATInpSIPBAEG4IAAAAEmJ2UmBwcgAAAD/lCSAAAAASInfSIPHAL6IAAAAukAAAABMieFIg8EAQbhAAAAASYnZSYHByAAAAP+UJIAAAABIid9I"
.base64 "g8cAvogAAAC6gAAAALkfAAAASYnYSYHAyAAAAP+UJIgAAABIid9Ig8cAvogAAAAx0kiJ2UiBwcADAABBuEAAAABJidlJgcHIAAAA/5QkkAAAADHASImDgAMA"
.base64 "ALguAwAASImDeAMAAA=="
213:
.base64 "SInfSIHHkAUAAEiJ3kiBxsADAAC5BAAAAA=="
214:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 214b
.base64 "SIuDgAMAAEiDwACIg9AFAABIwegIiIPRBQAASInfSIHH0gUAAEiJ3kiBxsADAAC5BAAAAA=="
215:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 215b
.base64 "SIuDgAMAAEiDwAGIgxIGAABIwegIiIMTBgAASInfSIHHFAYAAEiJ3kiBxsADAAC5BAAAAA=="
216:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 216b
.base64 "SIuDgAMAAEiDwAKIg1QGAABIwegIiINVBgAASInfSIHHVgYAAEiJ3kiBxsADAAC5BAAAAA=="
217:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 217b
.base64 "SIuDgAMAAEiDwAOIg5YGAABIwegIiIOXBgAASInfSIHHkAUAAL4AAAIASInaSIHCADgAAEiJ2UiBwQDYAAD/VCRASInfSIHHAEgAAEiJ3kiBxgA4AAC5QAAA"
.base64 "AA=="
218:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 218b
.base64 "SInfSIHHAEgAAEiJ3kiBxgAMAAD/VCQISInfSIHHAEwAAEiJ3kiBxgA8AAC5QAAAAA=="
219:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 219b
.base64 "SInfSIHHAEwAAEiJ3kiBxgAMAAD/VCQISInfSIHHAFAAAEiJ3kiBxgBAAAC5QAAAAA=="
220:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 220b
.base64 "SInfSIHHAFAAAEiJ3kiBxgAMAAD/VCQISInfSIHHAFQAAEiJ3kiBxgBEAAC5QAAAAA=="
221:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 221b
.base64 "SInfSIHHAFQAAEiJ3kiBxgAMAAD/VCQISInfSIHHAFgAAEiJ3kiBxgCYAABIidpIgcIASAAA/1QkGEiJ30iBxwBYAABIid5IgcYADAAA/1QkEEiJ30iBxwBc"
.base64 "AABIid5IgcYAqAAASInaSIHCAEgAAP9UJBhIid9IgccAXAAASIneSIHGAAwAAP9UJBBIid9IgccAYAAASIneSIHGALgAAEiJ2kiBwgBIAAD/VCQYSInfSIHH"
.base64 "AGAAAEiJ3kiBxgAMAAD/VCQQSInfSIHHAGQAAEiJ3kiBxgDIAABIidpIgcIASAAA/1QkGEiJ30iBxwBkAABIid5IgcYADAAA/1QkEEiJ30iBxwBYAAC+AHQB"
.base64 "AEiJ2kiBwgAIAAC5wAAAAP9UJEhIid9IgccAXAAAvgB0AQBIidpIgcLACAAAucAAAAD/VCRISInfSIHHAGAAAL4AdAEASInaSIHCgAkAALnAAAAA/1QkSEiJ"
.base64 "30iBxwBkAAC+AHQBAEiJ2kiBwkAKAAC5wAAAAP9UJEgxwEiJA0iJQwhIiUMQSIlDGEiJQyBIiUMoSIlDMEiJQzhIiUNASIlDSEiJQ1BIiUNYSIlDYEiJQ2hI"
.base64 "iUNwSIlDeEiJg4AAAABIiYOIAAAASImDkAAAAEiJg5gAAABIiYOgAAAASImDqAAAAEiJg7AAAABIiYO4AAAASImDwAAAAEiJ30iDxwC+iAAAADHSTInhSIPB"
.base64 "AEG4QAAAAEmJ2UmBwcgAAAD/lCSAAAAASInfSIPHAL6IAAAAukAAAABIidlIgcEACAAAQbgAAwAASYnZSYHByAAAAP+UJIAAAABIid9Ig8cAvogAAAC6EAAA"
.base64 "ALkfAAAASYnYSYHAyAAAAP+UJIgAAABIid9Ig8cAvogAAAAx0kiJ2UiBwRAEAABBuCAAAABJidlJgcHIAAAA/5QkkAAAAEiJ30iBxxAEAAC+IAAAALonAAAA"
.base64 "SInZSIHBABQAAEmJ2EmBwAAMAAA="
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "hcA="
jne 222f
.base64 "Qb8AAAAAuAEAAABIiYN4AwAA"
jmp 223f
222:
.base64 "SInfSIHHABQAAEiJ3kiBxqAGAAA="
call rattle_vg_mldsa__vg_mldsa_windows
.base64 "Qb8BAAAAMcBIiYOIAwAASInfSIHHADgAAEiJ3kiBxqAGAABIidpIgcIAaAAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHADgAAL6y/wEA/1QkWEEhx0WF"
.base64 "/w=="
jne 224f
jmp 225f
224:
.base64 "SInfSIHHADwAAEiJ3kiBxqAGAABIidpIgcIAbAAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHADwAAL6y/wEA/1QkWEEhx0WF/w=="
jne 226f
jmp 227f
226:
.base64 "SInfSIHHAEAAAEiJ3kiBxqAGAABIidpIgcIAcAAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAEAAAL6y/wEA/1QkWEEhx0WF/w=="
jne 228f
jmp 229f
228:
.base64 "SInfSIHHAEQAAEiJ3kiBxqAGAABIidpIgcIAdAAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAEQAAL6y/wEA/1QkWEEhx0WF/w=="
jne 230f
230:
229:
227:
225:
.base64 "RYX/"
jne 231f
jmp 232f
231:
.base64 "SInfSIHHAFgAAEiJ3kiBxqAGAABIidpIgcIAeQAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAFgAAL4AdAEASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vrJzAQD/VCRYQSHHRYX/"
jne 233f
jmp 234f
233:
.base64 "SInfSIHHAFwAAEiJ3kiBxqAGAABIidpIgcIAfQAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAFwAAL4AdAEASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vrJzAQD/VCRYQSHHRYX/"
jne 235f
jmp 236f
235:
.base64 "SInfSIHHAGAAAEiJ3kiBxqAGAABIidpIgcIAgQAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAGAAAL4AdAEASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vrJzAQD/VCRYQSHHRYX/"
jne 237f
jmp 238f
237:
.base64 "SInfSIHHAGQAAEiJ3kiBxqAGAABIidpIgcIAhQAAuScAAABBuBkAAABBucMAAAD/VCRoSInfSIHHAGQAAL4AdAEASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vrJzAQD/VCRYQSHHRYX/"
jne 239f
239:
238:
236:
234:
.base64 "RYX/"
jne 240f
jmp 241f
240:
.base64 "SInfSIHHABQAAEiJ3kiBxgAMAAD/VCQISInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAiAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAg"
.base64 "AAC+AHQBAP9UJFhBIcdIid9IgccAJAAASIneSIHGAFgAALlAAAAA"
242:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 242b
.base64 "SInfSIHHAFgAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBYAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBYAAC6AHQBAEiJ2UiBwQAoAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAjAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AHQBAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAFwAALlAAAAA"
243:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 243b
.base64 "SInfSIHHAFwAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBcAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBcAAC6AHQBAEiJ2UiBwQAsAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAkAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AHQBAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAGAAALlAAAAA"
244:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 244b
.base64 "SInfSIHHAGAAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBgAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBgAAC6AHQBAEiJ2UiBwQAwAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAlAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AHQBAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAGQAALlAAAAA"
245:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 245b
.base64 "SInfSIHHAGQAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBkAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBkAAC6AHQBAEiJ2UiBwQA0AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAAi4OIAwAASIPoUUjB6D9BIcc="
241:
232:
.base64 "RYX/"
jne 246f
.base64 "SIuDgAMAAEiDwARIiYOAAwAA"
jmp 247f
246:
.base64 "uAEAAABIiYN4AwAA"
247:
223:
.base64 "SIuDeAMAAEiD6AFIiYN4AwAA"
jne 213b
.base64 "RYX/"
jne 248f
jmp 249f
248:
.base64 "TIn3SIPHAEiJ3kiBxhAEAAC5AgAAAA=="
250:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 250b
.base64 "SInfSIHHADgAAL7//wEAugAAAgBMifFIg8EgQbhAAgAA/1QkeEiJ30iBxwA8AAC+//8BALoAAAIATInxSIHBYAIAAEG4QAIAAP9UJHhIid9IgccAQAAAvv//"
.base64 "AQC6AAACAEyJ8UiBwaAEAABBuEACAAD/VCR4SInfSIHHAEQAAL7//wEAugAAAgBMifFIgcHgBgAAQbhAAgAA/1QkeEiJ30iBxwAoAAC+AAQAALpQAAAATInx"
.base64 "SIHBIAkAAEG4VAAAAA=="
call rattle_vg_mldsa__vg_mldsa_hint_bit_pack
249:
29:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa44_sign_with_cache_body, . - rattle_vg_mldsa__vg_mldsa44_sign_with_cache_body

# src/internal/vg_mldsa_small_table2.rs  vg_mldsa_small_table2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_small_table2, @function
rattle_vg_mldsa__vg_mldsa_small_table2:
.base64 "Sbj/DwAA/w8AAEm5PwA/AD8APwBJugcHBwcHBwcHSbsDAwMDAwMDA7kgAAAA"
20:
.base64 "D7cHD7ZXAkjB4hBICdBIg8cDSInCSMHiFEgJ0EwhwEiJwkjB4gpICdBMIchIicJIweIFSAnQTCHQTInSSCnCTAHYSIkGSImWAAEAAEiJhgACAABIiZYAAwAA"
.base64 "SIPGCEiD6QE="
jne 20b
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_small_table2, . - rattle_vg_mldsa__vg_mldsa_small_table2

# src/internal/vg_mldsa_sample_in_ball.rs  vg_mldsa_sample_in_ball
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_sample_in_ball, @function
rattle_vg_mldsa__vg_mldsa_sample_in_ball:
.base64 "SYmY6AcAAEmJqPAHAABNiaD4BwAATInDSInNQYnUSIn5SYnwMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BI"
.base64 "iUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid++iAAAADHSSYnZSYHB"
.base64 "yAAAAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SInfvogAAABIicK5HwAAAEmJ2EmBwMgAAAA="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SYnpQboQAAAAZg/vwA=="
20:
.base64 "80EPfwHzQQ9/QRDzQQ9/QSDzQQ9/QTBJg8FASYPqAQ=="
jne 20b
.base64 "TIsLvwABAABEKedBvIgAAABIid5Ig8YIuYAAAABBuwAAAAA="
21:
.base64 "D7YGi1SFAIlUvQBNicpJ0eoZ0oHi/99/AIPCAUg5x0kPQtNND0PKSIPf/4lUhQBIg8YBSIPpAUiB/wABAABIGcBIIcg="
jne 21b
.base64 "SIH/AAEAAA=="
jb 22f
jmp 23f
22:
.base64 "SIm74AcAAEyJi9gHAABIid++iAAAAEyJ4kiJ2UiBwdADAABBuIgAAABJidlJgcHIAAAA"
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIu74AcAAEyLi9gHAABIid5IgcbQAwAAuYgAAABBuwAAAAA="
24:
.base64 "D7YGi1SFAIlUvQBNicpJ0eoZ0oHi/99/AIPCAUg5x0kPQtNND0PKSIPf/4lUhQBIg8YBSIPpAUiB/wABAABIGcBIIcg="
jne 24b
23:
.base64 "SIn4SMHoCEiLq/AHAABMi6P4BwAASIub6AcAAMM="
.size rattle_vg_mldsa__vg_mldsa_sample_in_ball, . - rattle_vg_mldsa__vg_mldsa_sample_in_ball

# src/internal/vg_mldsa_windows.rs  vg_mldsa_windows
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_windows, @function
rattle_vg_mldsa__vg_mldsa_windows:
.base64 "Qbj/////uQABAAA="
20:
.base64 "iwdIg8cESInCSMHqDkiB4gABAABIAcqJFkwBwEjB6B5Ig+AESAHGSIPpAQ=="
jne 20b
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_windows, . - rattle_vg_mldsa__vg_mldsa_windows

# src/internal/vg_mldsa_hint_bit_pack.rs  vg_mldsa_hint_bit_pack
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_hint_bit_pack, @function
rattle_vg_mldsa__vg_mldsa_hint_bit_pack:
.base64 "SInKTAHCSIPqMLgAAAAAZkgPbsDzD38B8w9/QRDzD39BIPMPfwLzD39CEPMPf0IgZkgPbsBJuAEQARABEAEQZkkPbuBmD2zkSbj/AP8A/wD/AGZJD27oZg9s"
.base64 "7UG5AAAAAA=="
20:
21:
.base64 "8w9vD/MPb1cQ8w9vXyBmD3bIZg920GYPdthmD2vK8w9vVzBmD3bQZg9r2mYPY8tmD9/MZg9v0WYPcdIIZg/rymYP281mD2PJZkkPfso="
22:
.base64 "TYnTSYPrAU0h000x2km4782riWdFIwFND6/CScHoPEkp8ESIBAFJg/oBSIPY/02J2kmD+gA="
jne 22b
.base64 "SIPHQEiD7hBBifBBgeD/AAAA"
jne 21b
.base64 "SQnBScHJCEiD/gA="
jne 20b
.base64 "QbgAAAAARIgEAUwLSihMiUooww=="
.size rattle_vg_mldsa__vg_mldsa_hint_bit_pack, . - rattle_vg_mldsa__vg_mldsa_hint_bit_pack

# src/internal/vg_mldsa_dot5_avx2.rs  vg_mldsa_dot5_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_dot5_avx2, @function
rattle_vg_mldsa__vg_mldsa_dot5_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2SYn4SYnyuSAAAAA="
20:
.base64 "xMF+bwLF/m8Kxf1w8PXF/XDZ9cXN9PPF/fTBxf1v6MTBfm+CAAQAAMX+b4oABAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAIAADF/m+KAAgA"
.base64 "AMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IADAAAxf5vigAMAADF/XDQ9cX9cNn1xe3008X99MHF1dToxc3U8sTBfm+CABAAAMX+b4oAEAAAxf1w"
.base64 "0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLFjfTVxYX00sXV1OrF1XPVIMWN9NbFhfTSxc3U8sXV6+7EwVX618TiVTvqxMF+fyhJg8AgSYPCIEiDwiBIg+kB"
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_dot5_avx2, . - rattle_vg_mldsa__vg_mldsa_dot5_avx2

# src/internal/vg_mldsa_use_hint_pack_avx2.rs  vg_mldsa_use_hint_pack_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2, @function
rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2:
.base64 "idKB+gD/AwBJicg="
je 20f
.base64 "uP90AQDEYfluwMRCfVjAuBZYFljEYfluyMRCfVjJuCwALADEYflu0MRCfVjSuAEAQADEYflu2MRCfVjbuAEAABDEYflu4MRCfVjkuOgC6ALEYflu8MRCfVj2"
.base64 "uHQBdAHEYflu+MRCfVj/"
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_W1_TBL]
.base64 "xf5vKMX+b3AguQgAAAA="
22:
.base64 "xf5vBsX+b04gxf5vF8X+b18gxb3+wMW9/snF/XLQCMX1ctEIxf1rwcXta9PF/W/IxbXlwMX9cdAIxY3V2MWF/dvF5fnZxeVx4w/F5dvaxeX928X9+cLF/f3D"
.base64 "xfVx4A/FrdvJxf39wcTBffnKxfVx4Q/F/dvBxaX1wMX9b+DF/m9GQMX+b05gxf5vV0DF/m9fYMW9/sDFvf7Jxf1y0AjF9XLRCMX9a8HF7WvTxf1vyMW15cDF"
.base64 "/XHQCMWN1djFhf3bxeX52cXlceMPxeXb2sXl/dvF/fnCxf39w8X1ceAPxa3bycX9/cHEwX35ysX1ceEPxf3bwcWl9cDF3WvgxZ315MTj/QDk2MTiXQDlxOJN"
.base64 "NuTEwXp/IMTjfTnkAWZID37gSYlAEEmDwBhIgceAAAAASIHGgAAAAEiD6QE="
jne 22b
jmp 21f
20:
.base64 "uP//AwDEYfluwMRCfVjAuBBAEEDEYfluyMRCfVjJuA8ADwDEYflu0MRCfVjSuAEAEADEYflu2MRCfVjbuAEAAAHEYflu4MRCfVjkuP4H/gfEYflu8MRCfVj2"
.base64 "uP8D/wPEYflu+MRCfVj/uQgAAAA="
23:
.base64 "xf5vBsX+b04gxf5vF8X+b18gxb3+wMW9/snF/XLQCMX1ctEIxf1rwcXta9PF/W/IxbXlwMX9cdAJxY3V2MWF/dvF5fnZxeVx4w/F5dvaxeX928X9+cLF/f3D"
.base64 "xa3bwMWl9cDF/W/gxf5vRkDF/m9OYMX+b1dAxf5vX2DFvf7Axb3+ycX9ctAIxfVy0QjF/WvBxe1r08X9b8jFteXAxf1x0AnFjdXYxYX928Xl+dnF5XHjD8Xl"
.base64 "29rF5f3bxf35wsX9/cPFrdvAxaX1wMXda+DFnfXkxON9OeABxfly8BDF2evgxMF6fyBJg8AQSIHHgAAAAEiBxoAAAABIg+kB"
jne 23b
21:
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2, . - rattle_vg_mldsa__vg_mldsa_use_hint_pack_avx2

# src/internal/vg_mldsa_unpack_t1_avx2.rs  vg_mldsa_unpack_t1_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2, @function
rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2:
lea rax, [rip + rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL]
.base64 "xf5vkIAAAADF/m+YoAAAALj/AwAAxOH5buDE4n1Y5LkgAAAA"
20:
.base64 "SIsHxOH5bsBIi0cCxOH5bsjE4304wQHE4n0AwsTifUXDxf3bxMX9cvANxf5/BkiDxwpIg8YgSIPpAQ=="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2, . - rattle_vg_mldsa__vg_mldsa_unpack_t1_avx2

# src/internal/vg_mldsa44_verify_message_cached_shared.rs  vg_mldsa44_verify_message_cached_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa44_verify_message_cached_shared, @function
rattle_vg_mldsa__vg_mldsa44_verify_message_cached_shared:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItcJAhMi1QkELgAAAAAV1ZSUUFQQVFBUkFTUESIRCQBSIt8JAhIgccAMAEAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwAwAQC+iAAAALoAAAAASItMJBBBuEAAAABMi0wkCEmBwcgwAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByDABAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwcgwAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHIMAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAMAEAvogAAABIicK5HwAAAEyLRCQISYHAyDABAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccAMAEAvogAAAC6AAAAAEiLTCQISIHBSDMBAEG4QAAAAEyLTCQISYHByDABAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkgzAQBIi1QkGEiLTCQIQbgAAAAA"
call rattle_vg_mldsa__vg_mldsa44_verify_with_cache_shared
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa44_verify_message_cached_shared, . - rattle_vg_mldsa__vg_mldsa44_verify_message_cached_shared

# src/internal/vg_mldsa44_verify_with_cache_shared.rs  vg_mldsa44_verify_with_cache_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa44_verify_with_cache_shared, @function
rattle_vg_mldsa__vg_mldsa44_verify_with_cache_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAATImBeAMAAEyJ70iBxyAJAAC+VAAAALpQAAAASInZ"
.base64 "SIHBACAAAEG4AAQAAA=="
call rattle_vg_mldsa__vg_mldsa_hint_bit_unpack
.base64 "QYnHRYX/"
jne 20f
jmp 21f
20:
.base64 "TInvSIPHIL5AAgAAuv//AQC5AAACAEmJ2EmBwABEAAD/lCSgAAAASInfSIHHAEQAAL6y/wEA/5QkkAAAAEEhx0yJ70iBx2ACAAC+QAIAALr//wEAuQAAAgBJ"
.base64 "idhJgcAASAAA/5QkoAAAAEiJ30iBxwBIAAC+sv8BAP+UJJAAAABBIcdMie9IgcegBAAAvkACAAC6//8BALkAAAIASYnYSYHAAEwAAP+UJKAAAABIid9IgccA"
.base64 "TAAAvrL/AQD/lCSQAAAAQSHHTInvSIHH4AYAAL5AAgAAuv//AQC5AAACAEmJ2EmBwABQAAD/lCSgAAAASInfSIHHAFAAAL6y/wEA/5QkkAAAAEEhx0WF/w=="
jne 22f
jmp 23f
22:
.base64 "SInfSIHHAAoAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHIgoAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHRAoAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHZgoAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "SInfSIHHiAoAAEiJ7kiDxgC5AgAAAA=="
28:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 28b
.base64 "SInfSIHHqgoAAEiJ7kiDxgC5AgAAAA=="
29:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 29b
.base64 "SInfSIHHzAoAAEiJ7kiDxgC5AgAAAA=="
210:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 210b
.base64 "SInfSIHH7goAAEiJ7kiDxgC5AgAAAA=="
211:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 211b
.base64 "McCIgyAKAAAxwIiDIQoAALgBAAAAiINCCgAAMcCIg0MKAAC4AgAAAIiDZAoAADHAiINlCgAAuAMAAACIg4YKAAAxwIiDhwoAADHAiIOoCgAAuAEAAACIg6kK"
.base64 "AAC4AQAAAIiDygoAALgBAAAAiIPLCgAAuAIAAACIg+wKAAC4AQAAAIiD7QoAALgDAAAAiIMOCwAAuAEAAACIgw8LAABIid9IgccACgAASIneSIHGAHAAAEiJ"
.base64 "2kiBwgDwAAD/lCSYAAAAQSHHhcA="
je 212f
jmp 213f
212:
.base64 "SInfSIHHAHAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
213:
.base64 "McCIgyAKAAC4AgAAAIiDIQoAALgBAAAAiINCCgAAuAIAAACIg0MKAAC4AgAAAIiDZAoAALgCAAAAiINlCgAAuAMAAACIg4YKAAC4AgAAAIiDhwoAADHAiIOo"
.base64 "CgAAuAMAAACIg6kKAAC4AQAAAIiDygoAALgDAAAAiIPLCgAAuAIAAACIg+wKAAC4AwAAAIiD7QoAALgDAAAAiIMOCwAAuAMAAACIgw8LAABIid9IgccACgAA"
.base64 "SIneSIHGAJAAAEiJ2kiBwgDwAAD/lCSYAAAAQSHHhcA="
je 214f
jmp 215f
214:
.base64 "SInfSIHHAJAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
215:
.base64 "TInvSIPHAL4gAAAAuicAAABIidlIgcEAYAAASYnYSYHAABAAAA=="
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "QSHHSInfSIHHAGAAALlAAAAA"
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEQAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEgAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEwAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAFAAAEiJ3kiBxgAQ"
.base64 "AAD/VCRoSInfSIHHAGAAAEiJ3kiBxgAQAAD/VCRouAAAAABIid9IgccAQAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEAAAEiJ3kiBxgBgAAD/lCSAAAAASIuDeAMAAEiFwA=="
jne 216f
.base64 "SInvSIPHIEiJ3kiBxgBsAAD/lCSoAAAASInfSIHHAGwAAEiJ3kiBxgAQAAD/VCRo"
jmp 217f
216:
.base64 "SInfSIHHAGwAAEiJ7kiBxiAFAAC5QAAAAA=="
218:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 218b
217:
.base64 "SInfSIHHAGgAAEiJ3kiBxgBsAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAgAABIid5IgcYAaAAAugB0AQBIidlIgcEA"
.base64 "BAAAQbjAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 219f
.base64 "SInvSIHHYAEAAEiJ3kiBxgB8AAD/lCSoAAAASInfSIHHAHwAAEiJ3kiBxgAQAAD/VCRo"
jmp 220f
219:
.base64 "SInfSIHHAHwAAEiJ7kiBxiAJAAC5QAAAAA=="
221:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 221b
220:
.base64 "SInfSIHHAGgAAEiJ3kiBxgB8AABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAkAABIid5IgcYAaAAAugB0AQBIidlIgcHA"
.base64 "BAAAQbjAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 222f
.base64 "SInvSIHHoAIAAEiJ3kiBxgCMAAD/lCSoAAAASInfSIHHAIwAAEiJ3kiBxgAQAAD/VCRo"
jmp 223f
222:
.base64 "SInfSIHHAIwAAEiJ7kiBxiANAAC5QAAAAA=="
224:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 224b
223:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCMAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAoAABIid5IgcYAaAAAugB0AQBIidlIgcGA"
.base64 "BQAAQbjAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 225f
.base64 "SInvSIHH4AMAAEiJ3kiBxgCcAAD/lCSoAAAASInfSIHHAJwAAEiJ3kiBxgAQAAD/VCRo"
jmp 226f
225:
.base64 "SInfSIHHAJwAAEiJ7kiBxiARAAC5QAAAAA=="
227:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 227b
226:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCcAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAsAABIid5IgcYAaAAAugB0AQBIidlIgcFA"
.base64 "BgAAQbjAAAAA/5QkiAAAADHASIkDSIlDCEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJ"
.base64 "g4gAAABIiYOQAAAASImDmAAAAEiJg6AAAABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJMieFIg8EAQbhAAAAASYnZSYHByAAA"
.base64 "AP+UJLAAAABIid9Ig8cAvogAAAC6QAAAAEiJ2UiBwQAEAABBuAADAABJidlJgcHIAAAA/5QksAAAAEiJ30iDxwC+iAAAALoQAAAAuR8AAABJidhJgcDIAAAA"
.base64 "/5QkuAAAAEiJ30iDxwC+iAAAADHSSInZSIHBAAgAAEG4IAAAAEmJ2UmBwcgAAAD/lCTAAAAASIneSIHGAAgAAEyJ70iDxwC5IAAAALoAAAAA"
228:
.base64 "D7YGRA+2B0wxwEgJwkiDxgFIg8cBSIPpAQ=="
jne 228b
.base64 "SIPqAUgZwEEhxw=="
23:
21:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa44_verify_with_cache_shared, . - rattle_vg_mldsa__vg_mldsa44_verify_with_cache_shared

# src/internal/vg_mldsa_hint_bit_unpack.rs  vg_mldsa_hint_bit_unpack
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_hint_bit_unpack, @function
rattle_vg_mldsa__vg_mldsa_hint_bit_unpack:
.base64 "idK4AAAAAEmJyU2JwknB6gRmD+/A"
20:
.base64 "80EPfwHzQQ9/QRDzQQ9/QSDzQQ9/QTBJg8FASYPqAQ=="
jne 20b
.base64 "SYn5SQHRSYnySSnS"
21:
.base64 "SDnC"
jae 22f
jmp 23f
22:
.base64 "RQ+2GUk5ww=="
jb 24f
.base64 "TDna"
jb 26f
.base64 "TDnY"
jb 28f
jmp 29f
28:
.base64 "D7Y0B0G4AQAAAESJBLFIg8ABTDnY"
jb 210f
jmp 211f
210:
212:
.base64 "RA+2RAf/D7Y0B0k58A=="
jb 213f
.base64 "uAABAAA="
jmp 214f
213:
.base64 "QbgBAAAARIkEsUiDwAE="
214:
.base64 "TDnY"
jb 212b
211:
29:
jmp 27f
26:
.base64 "uAABAAA="
27:
jmp 25f
24:
.base64 "uAABAAA="
25:
23:
.base64 "SYPBAUiBwQAEAABJg+oB"
jne 21b
.base64 "SDnQ"
jb 215f
jmp 216f
215:
217:
.base64 "RA+2BAdBg/gA"
jne 218f
.base64 "SIPAAQ=="
jmp 219f
218:
.base64 "uAABAAA="
219:
.base64 "SDnQ"
jb 217b
216:
.base64 "SDnCuAEAAACD2ADD"
.size rattle_vg_mldsa__vg_mldsa_hint_bit_unpack, . - rattle_vg_mldsa__vg_mldsa_hint_bit_unpack

# src/internal/vg_mldsa65_keygen_shared.rs  vg_mldsa65_keygen_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa65_keygen_shared, @function
rattle_vg_mldsa__vg_mldsa65_keygen_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAAuAYAAACIg4ADAAC4BQAAAIiDgQMAADHASIkDSIlD"
.base64 "CEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJg4gAAABIiYOQAAAASImDmAAAAEiJg6AA"
.base64 "AABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJIielIg8EAQbggAAAASYnZSYHByAAAAP9UJEhIid9Ig8cAvogAAAC6IAAAAEiJ"
.base64 "2UiBwYADAABBuAIAAABJidlJgcHIAAAA/1QkSEiJ30iDxwC+iAAAALoiAAAAuR8AAABJidhJgcDIAAAA/1QkUEiJ30iDxwC+iAAAADHSSInZSIHBAAQAAEG4"
.base64 "gAAAAEmJ2UmBwcgAAAD/VCRYSInfSIHHwAQAAEiJ3kiBxiAEAAC5CAAAAA=="
20:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 20b
.base64 "McCIgwEFAABIid9IgceABQAASIneSIHGAAQAALkEAAAA"
21:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 21b
.base64 "SInfSIHHogUAAEiJ3kiBxgAEAAC5BAAAAA=="
22:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 22b
.base64 "SInfSIHHxAUAAEiJ3kiBxgAEAAC5BAAAAA=="
23:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 23b
.base64 "SInfSIHH5gUAAEiJ3kiBxgAEAAC5BAAAAA=="
24:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 24b
.base64 "SInfSIHHCAYAAEiJ3kiBxgAEAAC5BAAAAA=="
25:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 25b
.base64 "SInfSIHHKgYAAEiJ3kiBxgAEAAC5BAAAAA=="
26:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 26b
.base64 "SInfSIHHTAYAAEiJ3kiBxgAEAAC5BAAAAA=="
27:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 27b
.base64 "SInfSIHHbgYAAEiJ3kiBxgAEAAC5BAAAAA=="
28:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 28b
.base64 "McCIg6AFAAAxwIiDoQUAALgBAAAAiIPCBQAAMcCIg8MFAAC4AgAAAIiD5AUAADHAiIPlBQAAuAMAAACIgwYGAAAxwIiDBwYAALgEAAAAiIMoBgAAMcCIgykG"
.base64 "AAAxwIiDSgYAALgBAAAAiINLBgAAuAEAAACIg2wGAAC4AQAAAIiDbQYAALgCAAAAiIOOBgAAuAEAAACIg48GAABIid9IgceABQAASIneSIHGABAAAEiJ2kiB"
.base64 "wgDAAAD/VCQghcA="
je 29f
jmp 210f
29:
.base64 "QSHHSInfSIHHABAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
210:
.base64 "uAMAAACIg6AFAAC4AQAAAIiDoQUAALgEAAAAiIPCBQAAuAEAAACIg8MFAAAxwIiD5AUAALgCAAAAiIPlBQAAuAEAAACIgwYGAAC4AgAAAIiDBwYAALgCAAAA"
.base64 "iIMoBgAAuAIAAACIgykGAAC4AwAAAIiDSgYAALgCAAAAiINLBgAAuAQAAACIg2wGAAC4AgAAAIiDbQYAADHAiIOOBgAAuAMAAACIg48GAABIid9IgceABQAA"
.base64 "SIneSIHGADAAAEiJ2kiBwgDAAAD/VCQghcA="
je 211f
jmp 212f
211:
.base64 "QSHHSInfSIHHADAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
212:
.base64 "uAEAAACIg6AFAAC4AwAAAIiDoQUAALgCAAAAiIPCBQAAuAMAAACIg8MFAAC4AwAAAIiD5AUAALgDAAAAiIPlBQAAuAQAAACIgwYGAAC4AwAAAIiDBwYAADHA"
.base64 "iIMoBgAAuAQAAACIgykGAAC4AQAAAIiDSgYAALgEAAAAiINLBgAAuAIAAACIg2wGAAC4BAAAAIiDbQYAALgDAAAAiIOOBgAAuAQAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGAFAAAEiJ2kiBwgDAAAD/VCQghcA="
je 213f
jmp 214f
213:
.base64 "QSHHSInfSIHHAFAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
214:
.base64 "uAIAAACIg6AFAAC4BAAAAIiDoQUAALgDAAAAiIPCBQAAuAQAAACIg8MFAAC4BAAAAIiD5AUAALgEAAAAiIPlBQAAMcCIgwYGAAC4BQAAAIiDBwYAALgBAAAA"
.base64 "iIMoBgAAuAUAAACIgykGAAC4AgAAAIiDSgYAALgFAAAAiINLBgAAuAMAAACIg2wGAAC4BQAAAIiDbQYAALgEAAAAiIOOBgAAuAUAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGAGgAAEiJ2kiBwgDAAAD/VCQghcA="
je 215f
jmp 216f
215:
.base64 "QSHHSInfSIHHAGgAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
216:
.base64 "SInfSIHHwAQAAL4AAAAASInaSIHCAMAAAP9UJChBicYxwIiDAAUAAEiJ30iBx8AEAAC+BAAAAEiJ2kiBwgCIAABIidlIgcEAwAAARYnw/1QkQEEhx0iJ30iB"
.base64 "xwCIAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAEAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAjAAASInZSIHBAMgAAEWJ8P9UJEBBIcdIid9IgccAjAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAIAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAkAAASInZSIHBANAAAEWJ8P9UJEBBIcdIid9IgccAkAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAMAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAlAAASInZSIHBANgAAEWJ8P9UJEBBIcdIid9IgccAlAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4EAAAASInaSIHCAMAAAP9UJChBica4BAAAAIiDAAUAAEiJ30iBx8AEAAC+BAAAAEiJ2kiBwgCYAABIidlIgcEAwAAARYnw/1QkQEEhx0iJ"
.base64 "30iBxwCYAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAUAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAnAAASInZSIHBAMgAAEWJ8P9UJEBBIcdIid9IgccAnAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAYAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAoAAASInZSIHBANAAAEWJ8P9UJEBBIcdIid9IgccAoAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAcAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIApAAASInZSIHBANgAAEWJ8P9UJEBBIcdIid9IgccApAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4IAAAASInaSIHCAMAAAP9UJChBica4CAAAAIiDAAUAAEiJ30iBx8AEAAC+BAAAAEiJ2kiBwgCoAABIidlIgcEAwAAARYnw/1QkQEEhx0iJ"
.base64 "30iBxwCoAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAkAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIArAAASInZSIHBAMgAAEWJ8P9UJEBBIcdIid9IgccArAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAoAAACIgwAFAABIid9IgcfABAAAvgQAAABIidpIgcIAsAAASInZSIHBANAAAEWJ8P9UJEBBIcdIid9IgccAsAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "TInnSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
217:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 217b
.base64 "TInvSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
218:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 218b
.base64 "TInvSIPHIEiJ3kiBxmAEAAC5BAAAAA=="
219:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 219b
.base64 "SInfSIHHAIgAAL4EAAAAugQAAABMielIgcGAAAAAQbiAAAAA/1QkOEiJ30iBxwCMAAC+BAAAALoEAAAATInpSIHBAAEAAEG4gAAAAP9UJDhIid9IgccAkAAA"
.base64 "vgQAAAC6BAAAAEyJ6UiBwYABAABBuIAAAAD/VCQ4SInfSIHHAJQAAL4EAAAAugQAAABMielIgcEAAgAAQbiAAAAA/1QkOEiJ30iBxwCYAAC+BAAAALoEAAAA"
.base64 "TInpSIHBgAIAAEG4gAAAAP9UJDhIid9IgccAnAAAvgQAAAC6BAAAAEyJ6UiBwQADAABBuIAAAAD/VCQ4SInfSIHHAKAAAL4EAAAAugQAAABMielIgcGAAwAA"
.base64 "QbiAAAAA/1QkOEiJ30iBxwCkAAC+BAAAALoEAAAATInpSIHBAAQAAEG4gAAAAP9UJDhIid9IgccAqAAAvgQAAAC6BAAAAEyJ6UiBwYAEAABBuIAAAAD/VCQ4"
.base64 "SInfSIHHAKwAAL4EAAAAugQAAABMielIgcEABQAAQbiAAAAA/1QkOEiJ30iBxwCwAAC+BAAAALoEAAAATInpSIHBgAUAAEG4gAAAAP9UJDhIid9IgccAiAAA"
.base64 "SIneSIHGAAgAAP9UJAhIid9IgccAjAAASIneSIHGAAgAAP9UJAhIid9IgccAkAAASIneSIHGAAgAAP9UJAhIid9IgccAlAAASIneSIHGAAgAAP9UJAhIid9I"
.base64 "gccAmAAASIneSIHGAAgAAP9UJAhIid9IgccAtAAASIneSIHGABAAAEiJ2kiBwgCIAAD/VCQQSInfSIHHALQAAEiJ3kiBxgAIAAD/VCQwSInfSIHHALQAAEiJ"
.base64 "3kiBxgCcAABMieJIg8IgTInpSIHBAAYAAP9UJBhIid9IgccAtAAASIneSIHGACQAAEiJ2kiBwgCIAAD/VCQQSInfSIHHALQAAEiJ3kiBxgAIAAD/VCQwSInf"
.base64 "SIHHALQAAEiJ3kiBxgCgAABMieJIgcJgAQAATInpSIHBoAcAAP9UJBhIid9IgccAtAAASIneSIHGADgAAEiJ2kiBwgCIAAD/VCQQSInfSIHHALQAAEiJ3kiB"
.base64 "xgAIAAD/VCQwSInfSIHHALQAAEiJ3kiBxgCkAABMieJIgcKgAgAATInpSIHBQAkAAP9UJBhIid9IgccAtAAASIneSIHGAEwAAEiJ2kiBwgCIAAD/VCQQSInf"
.base64 "SIHHALQAAEiJ3kiBxgAIAAD/VCQwSInfSIHHALQAAEiJ3kiBxgCoAABMieJIgcLgAwAATInpSIHB4AoAAP9UJBhIid9IgccAtAAASIneSIHGAGAAAEiJ2kiB"
.base64 "wgCIAAD/VCQQSInfSIHHALQAAEiJ3kiBxgAIAAD/VCQwSInfSIHHALQAAEiJ3kiBxgCsAABMieJIgcIgBQAATInpSIHBgAwAAP9UJBhIid9IgccAtAAASIne"
.base64 "SIHGAHQAAEiJ2kiBwgCIAAD/VCQQSInfSIHHALQAAEiJ3kiBxgAIAAD/VCQwSInfSIHHALQAAEiJ3kiBxgCwAABMieJIgcJgBgAATInpSIHBIA4AAP9UJBgx"
.base64 "wEiJA0iJQwhIiUMQSIlDGEiJQyBIiUMoSIlDMEiJQzhIiUNASIlDSEiJQ1BIiUNYSIlDYEiJQ2hIiUNwSIlDeEiJg4AAAABIiYOIAAAASImDkAAAAEiJg5gA"
.base64 "AABIiYOgAAAASImDqAAAAEiJg7AAAABIiYO4AAAASImDwAAAAEiJ30iDxwC+iAAAADHSTInhSIPBAEG4oAcAAEmJ2UmBwcgAAAD/VCRISInfSIPHAL6IAAAA"
.base64 "ujAAAAC5HwAAAEmJ2EmBwMgAAAD/VCRQSInfSIPHAL6IAAAAMdJMielIg8FAQbhAAAAASYnZSYHByAAAAP9UJFhEifhMi7twAwAATIuzaAMAAEyLq2ADAABM"
.base64 "i6NYAwAASIurUAMAAEiLm0gDAADD"
.size rattle_vg_mldsa__vg_mldsa65_keygen_shared, . - rattle_vg_mldsa__vg_mldsa65_keygen_shared

# src/internal/vg_mldsa65_sign_with_cache_avx2.rs  vg_mldsa65_sign_with_cache_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa65_sign_with_cache_avx2, @function
rattle_vg_mldsa__vg_mldsa65_sign_with_cache_avx2:
.base64 "SI2kJGj///8="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot5_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_expand_mask_poly4_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_high_pack_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_low_bits_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_make_hint_avx2]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_windows_avx2]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJGg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJHA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJHg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SImEJIAAAAA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SImEJIgAAAA="
call rattle_vg_mldsa__vg_mldsa65_sign_with_cache_body
.base64 "SI2kJJgAAADD"
.size rattle_vg_mldsa__vg_mldsa65_sign_with_cache_avx2, . - rattle_vg_mldsa__vg_mldsa65_sign_with_cache_avx2

# src/internal/vg_mldsa65_sign_with_cache_body.rs  vg_mldsa65_sign_with_cache_body
.p2align 6
.type rattle_vg_mldsa__vg_mldsa65_sign_with_cache_body, @function
rattle_vg_mldsa__vg_mldsa65_sign_with_cache_body:
.base64 "SYmYSAMAAEmJqFADAABNiaBYAwAATYmoYAMAAE2JsGgDAABNibhwAwAATInDSIn9SYn0SYnVSYnOQb8BAAAATYmIuAMAAEiJ30iBx4AEAABIie5Ig8YAuQIA"
.base64 "AAA="
20:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 20b
.base64 "SInfSIHHogQAAEiJ7kiDxgC5AgAAAA=="
21:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 21b
.base64 "SInfSIHHxAQAAEiJ7kiDxgC5AgAAAA=="
22:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 22b
.base64 "SInfSIHH5gQAAEiJ7kiDxgC5AgAAAA=="
23:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 23b
.base64 "SInfSIHHCAUAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHKgUAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHTAUAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHbgUAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "McCIg6AEAAAxwIiDoQQAALgBAAAAiIPCBAAAMcCIg8MEAAC4AgAAAIiD5AQAADHAiIPlBAAAuAMAAACIgwYFAAAxwIiDBwUAALgEAAAAiIMoBQAAMcCIgykF"
.base64 "AAAxwIiDSgUAALgBAAAAiINLBQAAuAEAAACIg2wFAAC4AQAAAIiDbQUAALgCAAAAiIOOBQAAuAEAAACIg48FAABIid9IgceABAAASIneSIHGAMQAAEiJ2kiB"
.base64 "wgA8AQD/VCQ4QSHHuAMAAACIg6AEAAC4AQAAAIiDoQQAALgEAAAAiIPCBAAAuAEAAACIg8MEAAAxwIiD5AQAALgCAAAAiIPlBAAAuAEAAACIgwYFAAC4AgAA"
.base64 "AIiDBwUAALgCAAAAiIMoBQAAuAIAAACIgykFAAC4AwAAAIiDSgUAALgCAAAAiINLBQAAuAQAAACIg2wFAAC4AgAAAIiDbQUAADHAiIOOBQAAuAMAAACIg48F"
.base64 "AABIid9IgceABAAASIneSIHGAOQAAEiJ2kiBwgA8AQD/VCQ4QSHHuAEAAACIg6AEAAC4AwAAAIiDoQQAALgCAAAAiIPCBAAAuAMAAACIg8MEAAC4AwAAAIiD"
.base64 "5AQAALgDAAAAiIPlBAAAuAQAAACIgwYFAAC4AwAAAIiDBwUAADHAiIMoBQAAuAQAAACIgykFAAC4AQAAAIiDSgUAALgEAAAAiINLBQAAuAIAAACIg2wFAAC4"
.base64 "BAAAAIiDbQUAALgDAAAAiIOOBQAAuAQAAACIg48FAABIid9IgceABAAASIneSIHGAAQBAEiJ2kiBwgA8AQD/VCQ4QSHHuAIAAACIg6AEAAC4BAAAAIiDoQQA"
.base64 "ALgDAAAAiIPCBAAAuAQAAACIg8MEAAC4BAAAAIiD5AQAALgEAAAAiIPlBAAAMcCIgwYFAAC4BQAAAIiDBwUAALgBAAAAiIMoBQAAuAUAAACIgykFAAC4AgAA"
.base64 "AIiDSgUAALgFAAAAiINLBQAAuAMAAACIg2wFAAC4BQAAAIiDbQUAALgEAAAAiIOOBQAAuAUAAACIg48FAABIid9IgceABAAASIneSIHGABwBAEiJ2kiBwgA8"
.base64 "AQD/VCQ4QSHHRYX/"
jne 28f
jmp 29f
28:
.base64 "SInvSIHHgAAAAEiJ3kiBxgCAAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHAAEAAEiJ3kiBxgCEAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHgAEAAEiJ3kiBxgCIAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHAAIAAEiJ3kiBxgCMAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHgAIAAEiJ3kiBxgCQAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHAAMAAEiJ3kiBxgCUAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHgAMAAEiJ3kiBxgCYAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHAAQAAEiJ3kiBxgCcAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHgAQAAEiJ3kiBxgCgAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHAAUAAEiJ3kiBxgCkAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SInvSIHHgAUAAEiJ3kiBxgCoAAA="
call rattle_vg_mldsa__vg_mldsa_small_table4
.base64 "SIuDuAMAAEiFwA=="
jne 210f
.base64 "SInvSIHHAAYAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwACsAAD/VCRwSInfSIHHAKwAAEiJ3kiBxgAMAAD/VCQISInvSIHHoAcAAL6gAQAAuv8PAAC5ABAAAEmJ"
.base64 "2EmBwACwAAD/VCRwSInfSIHHALAAAEiJ3kiBxgAMAAD/VCQISInvSIHHQAkAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwAC0AAD/VCRwSInfSIHHALQAAEiJ3kiB"
.base64 "xgAMAAD/VCQISInvSIHH4AoAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwAC4AAD/VCRwSInfSIHHALgAAEiJ3kiBxgAMAAD/VCQISInvSIHHgAwAAL6gAQAAuv8P"
.base64 "AAC5ABAAAEmJ2EmBwAC8AAD/VCRwSInfSIHHALwAAEiJ3kiBxgAMAAD/VCQISInvSIHHIA4AAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwADAAAD/VCRwSInfSIHH"
.base64 "AMAAAEiJ3kiBxgAMAAD/VCQI"
jmp 211f
210:
.base64 "SInfSIHHAKwAAEiJ7kiBxsA7AAC5gAEAAA=="
212:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 212b
211:
.base64 "McBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOY"
.base64 "AAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid9Ig8cAvogAAAAx0kiJ6UiDwSBBuCAAAABJidlJgcHIAAAA/5QkgAAAAEiJ30iDxwC+"
.base64 "iAAAALogAAAATInpSIPBAEG4IAAAAEmJ2UmBwcgAAAD/lCSAAAAASInfSIPHAL6IAAAAukAAAABMieFIg8EAQbhAAAAASYnZSYHByAAAAP+UJIAAAABIid9I"
.base64 "g8cAvogAAAC6gAAAALkfAAAASYnYSYHAyAAAAP+UJIgAAABIid9Ig8cAvogAAAAx0kiJ2UiBwcADAABBuEAAAABJidlJgcHIAAAA/5QkkAAAADHASImDgAMA"
.base64 "ALguAwAASImDeAMAAA=="
213:
.base64 "SIuDgAMAAEiD4AM="
je 214f
jmp 215f
214:
.base64 "SInfSIHHkAUAAEiJ3kiBxsADAAC5BAAAAA=="
216:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 216b
.base64 "SIuDgAMAAEiDwASIg9AFAABIwegIiIPRBQAASInfSIHH0gUAAEiJ3kiBxsADAAC5BAAAAA=="
217:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 217b
.base64 "SIuDgAMAAEiDwAmIgxIGAABIwegIiIMTBgAASInfSIHHFAYAAEiJ3kiBxsADAAC5BAAAAA=="
218:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 218b
.base64 "SIuDgAMAAEiDwA6Ig1QGAABIwegIiINVBgAASInfSIHHVgYAAEiJ3kiBxsADAAC5BAAAAA=="
219:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 219b
.base64 "SIuDgAMAAEiDwBOIg5YGAABIwegIiIOXBgAASInfSIHHkAUAAL4AAAgASInaSIHCAFwBAEiJ2UiBwQA8AQD/VCRA"
215:
.base64 "SInfSIHHkAUAAEiJ3kiBxsADAAC5BAAAAA=="
220:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 220b
.base64 "SIuDgAMAAEiDwACIg9AFAABIwegIiIPRBQAASInfSIHH0gUAAEiJ3kiBxsADAAC5BAAAAA=="
221:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 221b
.base64 "SIuDgAMAAEiDwAGIgxIGAABIwegIiIMTBgAASInfSIHHFAYAAEiJ3kiBxsADAAC5BAAAAA=="
222:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 222b
.base64 "SIuDgAMAAEiDwAKIg1QGAABIwegIiINVBgAASInfSIHHVgYAAEiJ3kiBxsADAAC5BAAAAA=="
223:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 223b
.base64 "SIuDgAMAAEiDwAOIg5YGAABIwegIiIOXBgAASInfSIHHkAUAAL4AAAgASInaSIHCAEAAAEiJ2UiBwQA8AQD/VCRASInfSIHHAFQAAEiJ3kiBxgBAAAC5QAAA"
.base64 "AA=="
224:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 224b
.base64 "SInfSIHHAFQAAEiJ3kiBxgAMAAD/VCQISInfSIHHAFgAAEiJ3kiBxgBEAAC5QAAAAA=="
225:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 225b
.base64 "SInfSIHHAFgAAEiJ3kiBxgAMAAD/VCQISInfSIHHAFwAAEiJ3kiBxgBIAAC5QAAAAA=="
226:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 226b
.base64 "SInfSIHHAFwAAEiJ3kiBxgAMAAD/VCQISInfSIHHAGAAAEiJ3kiBxgBMAAC5QAAAAA=="
227:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 227b
.base64 "SInfSIHHAGAAAEiJ3kiBxgAMAAD/VCQISIuDgAMAAEiD4ANIweAKSAHYSInfSIHHAFAAAEiJxkiBxgBcAQC5QAAAAA=="
228:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 228b
.base64 "SInfSIHHAGQAAEiJ3kiBxgBQAAC5QAAAAA=="
229:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 229b
.base64 "SInfSIHHAGQAAEiJ3kiBxgAMAAD/VCQISInfSIHHAGgAAEiJ3kiBxgDEAABIidpIgcIAVAAA/1QkGEiJ30iBxwBoAABIid5IgcYADAAA/1QkEEiJ30iBxwBs"
.base64 "AABIid5IgcYA2AAASInaSIHCAFQAAP9UJBhIid9IgccAbAAASIneSIHGAAwAAP9UJBBIid9IgccAcAAASIneSIHGAOwAAEiJ2kiBwgBUAAD/VCQYSInfSIHH"
.base64 "AHAAAEiJ3kiBxgAMAAD/VCQQSInfSIHHAHQAAEiJ3kiBxgAAAQBIidpIgcIAVAAA/1QkGEiJ30iBxwB0AABIid5IgcYADAAA/1QkEEiJ30iBxwB4AABIid5I"
.base64 "gcYAFAEASInaSIHCAFQAAP9UJBhIid9IgccAeAAASIneSIHGAAwAAP9UJBBIid9IgccAfAAASIneSIHGACgBAEiJ2kiBwgBUAAD/VCQYSInfSIHHAHwAAEiJ"
.base64 "3kiBxgAMAAD/VCQQSInfSIHHAGgAAL4A/wMASInaSIHCAAgAALmAAAAA/1QkSEiJ30iBxwBsAAC+AP8DAEiJ2kiBwoAIAAC5gAAAAP9UJEhIid9IgccAcAAA"
.base64 "vgD/AwBIidpIgcIACQAAuYAAAAD/VCRISInfSIHHAHQAAL4A/wMASInaSIHCgAkAALmAAAAA/1QkSEiJ30iBxwB4AAC+AP8DAEiJ2kiBwgAKAAC5gAAAAP9U"
.base64 "JEhIid9IgccAfAAAvgD/AwBIidpIgcKACgAAuYAAAAD/VCRIMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BI"
.base64 "iUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid9Ig8cAvogAAAAx0kyJ"
.base64 "4UiDwQBBuEAAAABJidlJgcHIAAAA/5QkgAAAAEiJ30iDxwC+iAAAALpAAAAASInZSIHBAAgAAEG4AAMAAEmJ2UmBwcgAAAD/lCSAAAAASInfSIPHAL6IAAAA"
.base64 "uhAAAAC5HwAAAEmJ2EmBwMgAAAD/lCSIAAAASInfSIPHAL6IAAAAMdJIidlIgcEQBAAAQbgwAAAASYnZSYHByAAAAP+UJJAAAABIid9IgccQBAAAvjAAAAC6"
.base64 "MQAAAEiJ2UiBwQAUAABJidhJgcAADAAA"
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "hcA="
jne 230f
.base64 "Qb8AAAAAuAEAAABIiYN4AwAA"
jmp 231f
230:
.base64 "SInfSIHHABQAAEiJ3kiBxqAGAAA="
call rattle_vg_mldsa__vg_mldsa_windows
.base64 "Qb8BAAAAMcBIiYOIAwAASInfSIHHAEAAAEiJ3kiBxqAGAABIidpIgcIAgAAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAEAAAL48/wcA/1QkWEEhx0WF"
.base64 "/w=="
jne 232f
jmp 233f
232:
.base64 "SInfSIHHAEQAAEiJ3kiBxqAGAABIidpIgcIAhAAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAEQAAL48/wcA/1QkWEEhx0WF/w=="
jne 234f
jmp 235f
234:
.base64 "SInfSIHHAEgAAEiJ3kiBxqAGAABIidpIgcIAiAAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAEgAAL48/wcA/1QkWEEhx0WF/w=="
jne 236f
jmp 237f
236:
.base64 "SInfSIHHAEwAAEiJ3kiBxqAGAABIidpIgcIAjAAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAEwAAL48/wcA/1QkWEEhx0WF/w=="
jne 238f
jmp 239f
238:
.base64 "SInfSIHHAFAAAEiJ3kiBxqAGAABIidpIgcIAkAAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAFAAAL48/wcA/1QkWEEhx0WF/w=="
jne 240f
240:
239:
237:
235:
233:
.base64 "RYX/"
jne 241f
jmp 242f
241:
.base64 "SInfSIHHAGgAAEiJ3kiBxqAGAABIidpIgcIAlQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAGgAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 243f
jmp 244f
243:
.base64 "SInfSIHHAGwAAEiJ3kiBxqAGAABIidpIgcIAmQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAGwAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 245f
jmp 246f
245:
.base64 "SInfSIHHAHAAAEiJ3kiBxqAGAABIidpIgcIAnQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAHAAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 247f
jmp 248f
247:
.base64 "SInfSIHHAHQAAEiJ3kiBxqAGAABIidpIgcIAoQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAHQAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 249f
jmp 250f
249:
.base64 "SInfSIHHAHgAAEiJ3kiBxqAGAABIidpIgcIApQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAHgAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 251f
jmp 252f
251:
.base64 "SInfSIHHAHwAAEiJ3kiBxqAGAABIidpIgcIAqQAAuTEAAABBuAsAAABBuRsCAAD/VCRoSInfSIHHAHwAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "vjz+AwD/VCRYQSHHRYX/"
jne 253f
253:
252:
250:
248:
246:
244:
.base64 "RYX/"
jne 254f
jmp 255f
254:
.base64 "SInfSIHHABQAAEiJ3kiBxgAMAAD/VCQISInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIArAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAg"
.base64 "AAC+AP8DAP9UJFhBIcdIid9IgccAJAAASIneSIHGAGgAALlAAAAA"
256:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 256b
.base64 "SInfSIHHAGgAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBoAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBoAAC6AP8DAEiJ2UiBwQAoAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAsAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAGwAALlAAAAA"
257:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 257b
.base64 "SInfSIHHAGwAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBsAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBsAAC6AP8DAEiJ2UiBwQAsAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAtAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAHAAALlAAAAA"
258:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 258b
.base64 "SInfSIHHAHAAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgBwAAD/VCQwSInfSIHHACQAAEiJ3kiBxgBwAAC6AP8DAEiJ2UiBwQAwAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAuAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAHQAALlAAAAA"
259:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 259b
.base64 "SInfSIHHAHQAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgB0AAD/VCQwSInfSIHHACQAAEiJ3kiBxgB0AAC6AP8DAEiJ2UiBwQA0AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAvAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAHgAALlAAAAA"
260:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 260b
.base64 "SInfSIHHAHgAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgB4AAD/VCQwSInfSIHHACQAAEiJ3kiBxgB4AAC6AP8DAEiJ2UiBwQA4AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIAwAAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAHwAALlAAAAA"
261:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 261b
.base64 "SInfSIHHAHwAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgB8AAD/VCQwSInfSIHHACQAAEiJ3kiBxgB8AAC6AP8DAEiJ2UiBwQA8AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAAi4OIAwAASIPoOEjB6D9BIcc="
255:
242:
.base64 "RYX/"
jne 262f
.base64 "SIuDgAMAAEiDwAVIiYOAAwAA"
jmp 263f
262:
.base64 "uAEAAABIiYN4AwAA"
263:
231:
.base64 "SIuDeAMAAEiD6AFIiYN4AwAA"
jne 213b
.base64 "RYX/"
jne 264f
jmp 265f
264:
.base64 "TIn3SIPHAEiJ3kiBxhAEAAC5AwAAAA=="
266:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 266b
.base64 "SInfSIHHAEAAAL7//wcAugAACABMifFIg8EwQbiAAgAA/1QkeEiJ30iBxwBEAAC+//8HALoAAAgATInxSIHBsAIAAEG4gAIAAP9UJHhIid9IgccASAAAvv//"
.base64 "BwC6AAAIAEyJ8UiBwTAFAABBuIACAAD/VCR4SInfSIHHAEwAAL7//wcAugAACABMifFIgcGwBwAAQbiAAgAA/1QkeEiJ30iBxwBQAAC+//8HALoAAAgATInx"
.base64 "SIHBMAoAAEG4gAIAAP9UJHhIid9IgccAKAAAvgAGAAC6NwAAAEyJ8UiBwbAMAABBuD0AAAA="
call rattle_vg_mldsa__vg_mldsa_hint_bit_pack
265:
29:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa65_sign_with_cache_body, . - rattle_vg_mldsa__vg_mldsa65_sign_with_cache_body

# src/internal/vg_mldsa_small_table4.rs  vg_mldsa_small_table4
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_small_table4, @function
rattle_vg_mldsa__vg_mldsa_small_table4:
.base64 "Sbj//wAA//8AAEm5/wD/AP8A/wBJug8PDw8PDw8PSbsHBwcHBwcHB7kgAAAA"
20:
.base64 "iwdIg8cESInCSMHiEEgJ0EwhwEiJwkjB4ghICdBMIchIicJIweIESAnQTCHQTInSSCnCTAHYSIkGSImWAAEAAEiJhgACAABIiZYAAwAASIPGCEiD6QE="
jne 20b
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa_small_table4, . - rattle_vg_mldsa__vg_mldsa_small_table4

# src/internal/vg_mldsa_dot6_avx2.rs  vg_mldsa_dot6_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_dot6_avx2, @function
rattle_vg_mldsa__vg_mldsa_dot6_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2SYn4SYnyuSAAAAA="
20:
.base64 "xMF+bwLF/m8Kxf1w8PXF/XDZ9cXN9PPF/fTBxf1v6MTBfm+CAAQAAMX+b4oABAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAIAADF/m+KAAgA"
.base64 "AMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IADAAAxf5vigAMAADF/XDQ9cX9cNn1xe3008X99MHF1dToxc3U8sTBfm+CABAAAMX+b4oAEAAAxf1w"
.base64 "0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAUAADF/m+KABQAAMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxY301cWF9NLF1dTqxdVz1SDFjfTWxYX0"
.base64 "0sXN1PLF1evuxMFV+tfE4lU76sTBfn8oSYPAIEmDwiBIg8IgSIPpAQ=="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_dot6_avx2, . - rattle_vg_mldsa__vg_mldsa_dot6_avx2

# src/internal/vg_mldsa65_verify_message_cached_shared.rs  vg_mldsa65_verify_message_cached_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa65_verify_message_cached_shared, @function
rattle_vg_mldsa__vg_mldsa65_verify_message_cached_shared:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItcJAhMi1QkELgAAAAAV1ZSUUFQQVFBUkFTUESIRCQBSIt8JAhIgccAlAEAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwCUAQC+iAAAALoAAAAASItMJBBBuEAAAABMi0wkCEmBwciUAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByJQBAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwciUAQA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHIlAEA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccAlAEAvogAAABIicK5HwAAAEyLRCQISYHAyJQBAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccAlAEAvogAAAC6AAAAAEiLTCQISIHBSJcBAEG4QAAAAEyLTCQISYHByJQBAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkiXAQBIi1QkGEiLTCQIQbgAAAAA"
call rattle_vg_mldsa__vg_mldsa65_verify_with_cache_shared
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa65_verify_message_cached_shared, . - rattle_vg_mldsa__vg_mldsa65_verify_message_cached_shared

# src/internal/vg_mldsa65_verify_with_cache_shared.rs  vg_mldsa65_verify_with_cache_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa65_verify_with_cache_shared, @function
rattle_vg_mldsa__vg_mldsa65_verify_with_cache_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAATImBeAMAAEyJ70iBx7AMAAC+PQAAALo3AAAASInZ"
.base64 "SIHBACAAAEG4AAYAAA=="
call rattle_vg_mldsa__vg_mldsa_hint_bit_unpack
.base64 "QYnHRYX/"
jne 20f
jmp 21f
20:
.base64 "TInvSIPHML6AAgAAuv//BwC5AAAIAEmJ2EmBwABEAAD/lCSgAAAASInfSIHHAEQAAL48/wcA/5QkkAAAAEEhx0yJ70iBx7ACAAC+gAIAALr//wcAuQAACABJ"
.base64 "idhJgcAASAAA/5QkoAAAAEiJ30iBxwBIAAC+PP8HAP+UJJAAAABBIcdMie9IgccwBQAAvoACAAC6//8HALkAAAgASYnYSYHAAEwAAP+UJKAAAABIid9IgccA"
.base64 "TAAAvjz/BwD/lCSQAAAAQSHHTInvSIHHsAcAAL6AAgAAuv//BwC5AAAIAEmJ2EmBwABQAAD/lCSgAAAASInfSIHHAFAAAL48/wcA/5QkkAAAAEEhx0yJ70iB"
.base64 "xzAKAAC+gAIAALr//wcAuQAACABJidhJgcAAVAAA/5QkoAAAAEiJ30iBxwBUAAC+PP8HAP+UJJAAAABBIcdFhf8="
jne 22f
jmp 23f
22:
.base64 "SInfSIHHAAoAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHIgoAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHRAoAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHZgoAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "SInfSIHHiAoAAEiJ7kiDxgC5AgAAAA=="
28:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 28b
.base64 "SInfSIHHqgoAAEiJ7kiDxgC5AgAAAA=="
29:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 29b
.base64 "SInfSIHHzAoAAEiJ7kiDxgC5AgAAAA=="
210:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 210b
.base64 "SInfSIHH7goAAEiJ7kiDxgC5AgAAAA=="
211:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 211b
.base64 "McCIgyAKAAAxwIiDIQoAALgBAAAAiINCCgAAMcCIg0MKAAC4AgAAAIiDZAoAADHAiINlCgAAuAMAAACIg4YKAAAxwIiDhwoAALgEAAAAiIOoCgAAMcCIg6kK"
.base64 "AAAxwIiDygoAALgBAAAAiIPLCgAAuAEAAACIg+wKAAC4AQAAAIiD7QoAALgCAAAAiIMOCwAAuAEAAACIgw8LAABIid9IgccACgAASIneSIHGAHAAAEiJ2kiB"
.base64 "wgAwAQD/lCSYAAAAQSHHhcA="
je 212f
jmp 213f
212:
.base64 "SInfSIHHAHAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
213:
.base64 "uAMAAACIgyAKAAC4AQAAAIiDIQoAALgEAAAAiINCCgAAuAEAAACIg0MKAAAxwIiDZAoAALgCAAAAiINlCgAAuAEAAACIg4YKAAC4AgAAAIiDhwoAALgCAAAA"
.base64 "iIOoCgAAuAIAAACIg6kKAAC4AwAAAIiDygoAALgCAAAAiIPLCgAAuAQAAACIg+wKAAC4AgAAAIiD7QoAADHAiIMOCwAAuAMAAACIgw8LAABIid9IgccACgAA"
.base64 "SIneSIHGAJAAAEiJ2kiBwgAwAQD/lCSYAAAAQSHHhcA="
je 214f
jmp 215f
214:
.base64 "SInfSIHHAJAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
215:
.base64 "uAEAAACIgyAKAAC4AwAAAIiDIQoAALgCAAAAiINCCgAAuAMAAACIg0MKAAC4AwAAAIiDZAoAALgDAAAAiINlCgAAuAQAAACIg4YKAAC4AwAAAIiDhwoAADHA"
.base64 "iIOoCgAAuAQAAACIg6kKAAC4AQAAAIiDygoAALgEAAAAiIPLCgAAuAIAAACIg+wKAAC4BAAAAIiD7QoAALgDAAAAiIMOCwAAuAQAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGALAAAEiJ2kiBwgAwAQD/lCSYAAAAQSHHhcA="
je 216f
jmp 217f
216:
.base64 "SInfSIHHALAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
217:
.base64 "uAIAAACIgyAKAAC4BAAAAIiDIQoAALgDAAAAiINCCgAAuAQAAACIg0MKAAC4BAAAAIiDZAoAALgEAAAAiINlCgAAMcCIg4YKAAC4BQAAAIiDhwoAALgBAAAA"
.base64 "iIOoCgAAuAUAAACIg6kKAAC4AgAAAIiDygoAALgFAAAAiIPLCgAAuAMAAACIg+wKAAC4BQAAAIiD7QoAALgEAAAAiIMOCwAAuAUAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGAMgAAEiJ2kiBwgAwAQD/lCSYAAAAQSHHhcA="
je 218f
jmp 219f
218:
.base64 "SInfSIHHAMgAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
219:
.base64 "TInvSIPHAL4wAAAAujEAAABIidlIgcEAYAAASYnYSYHAABAAAA=="
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "QSHHSInfSIHHAGAAALlAAAAA"
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEQAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEgAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEwAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAFAAAEiJ3kiBxgAQ"
.base64 "AAD/VCRoSInfSIHHAFQAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAGAAAEiJ3kiBxgAQAAD/VCRouAAAAABIid9IgccAQAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEAAAEiJ3kiBxgBgAAD/lCSAAAAASIuDeAMAAEiFwA=="
jne 220f
.base64 "SInvSIPHIEiJ3kiBxgBsAAD/lCSoAAAASInfSIHHAGwAAEiJ3kiBxgAQAAD/VCRo"
jmp 221f
220:
.base64 "SInfSIHHAGwAAEiJ7kiBxqAHAAC5QAAAAA=="
222:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 222b
221:
.base64 "SInfSIHHAGgAAEiJ3kiBxgBsAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAgAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BAAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 223f
.base64 "SInvSIHHYAEAAEiJ3kiBxgCAAAD/lCSoAAAASInfSIHHAIAAAEiJ3kiBxgAQAAD/VCRo"
jmp 224f
223:
.base64 "SInfSIHHAIAAAEiJ7kiBxqALAAC5QAAAAA=="
225:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 225b
224:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCAAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAkAABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BAAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 226f
.base64 "SInvSIHHoAIAAEiJ3kiBxgCUAAD/lCSoAAAASInfSIHHAJQAAEiJ3kiBxgAQAAD/VCRo"
jmp 227f
226:
.base64 "SInfSIHHAJQAAEiJ7kiBxqAPAAC5QAAAAA=="
228:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 228b
227:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCUAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAoAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BQAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 229f
.base64 "SInvSIHH4AMAAEiJ3kiBxgCoAAD/lCSoAAAASInfSIHHAKgAAEiJ3kiBxgAQAAD/VCRo"
jmp 230f
229:
.base64 "SInfSIHHAKgAAEiJ7kiBxqATAAC5QAAAAA=="
231:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 231b
230:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCoAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAsAABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BQAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 232f
.base64 "SInvSIHHIAUAAEiJ3kiBxgC8AAD/lCSoAAAASInfSIHHALwAAEiJ3kiBxgAQAAD/VCRo"
jmp 233f
232:
.base64 "SInfSIHHALwAAEiJ7kiBxqAXAAC5QAAAAA=="
234:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 234b
233:
.base64 "SInfSIHHAGgAAEiJ3kiBxgC8AABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAwAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BgAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 235f
.base64 "SInvSIHHYAYAAEiJ3kiBxgDQAAD/lCSoAAAASInfSIHHANAAAEiJ3kiBxgAQAAD/VCRo"
jmp 236f
235:
.base64 "SInfSIHHANAAAEiJ7kiBxqAbAAC5QAAAAA=="
237:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 237b
236:
.base64 "SInfSIHHAGgAAEiJ3kiBxgDQAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwA0AABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BgAAQbiAAAAA/5QkiAAAADHASIkDSIlDCEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJ"
.base64 "g4gAAABIiYOQAAAASImDmAAAAEiJg6AAAABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJMieFIg8EAQbhAAAAASYnZSYHByAAA"
.base64 "AP+UJLAAAABIid9Ig8cAvogAAAC6QAAAAEiJ2UiBwQAEAABBuAADAABJidlJgcHIAAAA/5QksAAAAEiJ30iDxwC+iAAAALoQAAAAuR8AAABJidhJgcDIAAAA"
.base64 "/5QkuAAAAEiJ30iDxwC+iAAAADHSSInZSIHBAAgAAEG4MAAAAEmJ2UmBwcgAAAD/lCTAAAAASIneSIHGAAgAAEyJ70iDxwC5MAAAALoAAAAA"
238:
.base64 "D7YGRA+2B0wxwEgJwkiDxgFIg8cBSIPpAQ=="
jne 238b
.base64 "SIPqAUgZwEEhxw=="
23:
21:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa65_verify_with_cache_shared, . - rattle_vg_mldsa__vg_mldsa65_verify_with_cache_shared

# src/internal/vg_mldsa_dot7_avx2.rs  vg_mldsa_dot7_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_dot7_avx2, @function
rattle_vg_mldsa__vg_mldsa_dot7_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2SYn4SYnyuSAAAAA="
20:
.base64 "xMF+bwLF/m8Kxf1w8PXF/XDZ9cXN9PPF/fTBxf1v6MTBfm+CAAQAAMX+b4oABAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAIAADF/m+KAAgA"
.base64 "AMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IADAAAxf5vigAMAADF/XDQ9cX9cNn1xe3008X99MHF1dToxc3U8sTBfm+CABAAAMX+b4oAEAAAxf1w"
.base64 "0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAUAADF/m+KABQAAMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IAGAAAxf5vigAYAADF/XDQ9cX9"
.base64 "cNn1xe3008X99MHF1dToxc3U8sWN9NXFhfTSxdXU6sXVc9UgxY301sWF9NLFzdTyxdXr7sTBVfrXxOJVO+rEwX5/KEmDwCBJg8IgSIPCIEiD6QE="
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_dot7_avx2, . - rattle_vg_mldsa__vg_mldsa_dot7_avx2

# src/internal/vg_mldsa87_keygen_shared.rs  vg_mldsa87_keygen_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa87_keygen_shared, @function
rattle_vg_mldsa__vg_mldsa87_keygen_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAAuAgAAACIg4ADAAC4BwAAAIiDgQMAADHASIkDSIlD"
.base64 "CEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJg4gAAABIiYOQAAAASImDmAAAAEiJg6AA"
.base64 "AABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJIielIg8EAQbggAAAASYnZSYHByAAAAP9UJEhIid9Ig8cAvogAAAC6IAAAAEiJ"
.base64 "2UiBwYADAABBuAIAAABJidlJgcHIAAAA/1QkSEiJ30iDxwC+iAAAALoiAAAAuR8AAABJidhJgcDIAAAA/1QkUEiJ30iDxwC+iAAAADHSSInZSIHBAAQAAEG4"
.base64 "gAAAAEmJ2UmBwcgAAAD/VCRYSInfSIHHwAQAAEiJ3kiBxiAEAAC5CAAAAA=="
20:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 20b
.base64 "McCIgwEFAABIid9IgceABQAASIneSIHGAAQAALkEAAAA"
21:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 21b
.base64 "SInfSIHHogUAAEiJ3kiBxgAEAAC5BAAAAA=="
22:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 22b
.base64 "SInfSIHHxAUAAEiJ3kiBxgAEAAC5BAAAAA=="
23:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 23b
.base64 "SInfSIHH5gUAAEiJ3kiBxgAEAAC5BAAAAA=="
24:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 24b
.base64 "SInfSIHHCAYAAEiJ3kiBxgAEAAC5BAAAAA=="
25:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 25b
.base64 "SInfSIHHKgYAAEiJ3kiBxgAEAAC5BAAAAA=="
26:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 26b
.base64 "SInfSIHHTAYAAEiJ3kiBxgAEAAC5BAAAAA=="
27:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 27b
.base64 "SInfSIHHbgYAAEiJ3kiBxgAEAAC5BAAAAA=="
28:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 28b
.base64 "McCIg6AFAAAxwIiDoQUAALgBAAAAiIPCBQAAMcCIg8MFAAC4AgAAAIiD5AUAADHAiIPlBQAAuAMAAACIgwYGAAAxwIiDBwYAALgEAAAAiIMoBgAAMcCIgykG"
.base64 "AAC4BQAAAIiDSgYAADHAiINLBgAAuAYAAACIg2wGAAAxwIiDbQYAADHAiIOOBgAAuAEAAACIg48GAABIid9IgceABQAASIneSIHGABAAAEiJ2kiBwgA4AQD/"
.base64 "VCQghcA="
je 29f
jmp 210f
29:
.base64 "QSHHSInfSIHHABAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
210:
.base64 "uAEAAACIg6AFAAC4AQAAAIiDoQUAALgCAAAAiIPCBQAAuAEAAACIg8MFAAC4AwAAAIiD5AUAALgBAAAAiIPlBQAAuAQAAACIgwYGAAC4AQAAAIiDBwYAALgF"
.base64 "AAAAiIMoBgAAuAEAAACIgykGAAC4BgAAAIiDSgYAALgBAAAAiINLBgAAMcCIg2wGAAC4AgAAAIiDbQYAALgBAAAAiIOOBgAAuAIAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGADAAAEiJ2kiBwgA4AQD/VCQghcA="
je 211f
jmp 212f
211:
.base64 "QSHHSInfSIHHADAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
212:
.base64 "uAIAAACIg6AFAAC4AgAAAIiDoQUAALgDAAAAiIPCBQAAuAIAAACIg8MFAAC4BAAAAIiD5AUAALgCAAAAiIPlBQAAuAUAAACIgwYGAAC4AgAAAIiDBwYAALgG"
.base64 "AAAAiIMoBgAAuAIAAACIgykGAAAxwIiDSgYAALgDAAAAiINLBgAAuAEAAACIg2wGAAC4AwAAAIiDbQYAALgCAAAAiIOOBgAAuAMAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGAFAAAEiJ2kiBwgA4AQD/VCQghcA="
je 213f
jmp 214f
213:
.base64 "QSHHSInfSIHHAFAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
214:
.base64 "uAMAAACIg6AFAAC4AwAAAIiDoQUAALgEAAAAiIPCBQAAuAMAAACIg8MFAAC4BQAAAIiD5AUAALgDAAAAiIPlBQAAuAYAAACIgwYGAAC4AwAAAIiDBwYAADHA"
.base64 "iIMoBgAAuAQAAACIgykGAAC4AQAAAIiDSgYAALgEAAAAiINLBgAAuAIAAACIg2wGAAC4BAAAAIiDbQYAALgDAAAAiIOOBgAAuAQAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGAHAAAEiJ2kiBwgA4AQD/VCQghcA="
je 215f
jmp 216f
215:
.base64 "QSHHSInfSIHHAHAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
216:
.base64 "uAQAAACIg6AFAAC4BAAAAIiDoQUAALgFAAAAiIPCBQAAuAQAAACIg8MFAAC4BgAAAIiD5AUAALgEAAAAiIPlBQAAMcCIgwYGAAC4BQAAAIiDBwYAALgBAAAA"
.base64 "iIMoBgAAuAUAAACIgykGAAC4AgAAAIiDSgYAALgFAAAAiINLBgAAuAMAAACIg2wGAAC4BQAAAIiDbQYAALgEAAAAiIOOBgAAuAUAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGAJAAAEiJ2kiBwgA4AQD/VCQghcA="
je 217f
jmp 218f
217:
.base64 "QSHHSInfSIHHAJAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
218:
.base64 "uAUAAACIg6AFAAC4BQAAAIiDoQUAALgGAAAAiIPCBQAAuAUAAACIg8MFAAAxwIiD5AUAALgGAAAAiIPlBQAAuAEAAACIgwYGAAC4BgAAAIiDBwYAALgCAAAA"
.base64 "iIMoBgAAuAYAAACIgykGAAC4AwAAAIiDSgYAALgGAAAAiINLBgAAuAQAAACIg2wGAAC4BgAAAIiDbQYAALgFAAAAiIOOBgAAuAYAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGALAAAEiJ2kiBwgA4AQD/VCQghcA="
je 219f
jmp 220f
219:
.base64 "QSHHSInfSIHHALAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
220:
.base64 "uAYAAACIg6AFAAC4BgAAAIiDoQUAADHAiIPCBQAAuAcAAACIg8MFAAC4AQAAAIiD5AUAALgHAAAAiIPlBQAAuAIAAACIgwYGAAC4BwAAAIiDBwYAALgDAAAA"
.base64 "iIMoBgAAuAcAAACIgykGAAC4BAAAAIiDSgYAALgHAAAAiINLBgAAuAUAAACIg2wGAAC4BwAAAIiDbQYAALgGAAAAiIOOBgAAuAcAAACIg48GAABIid9IgceA"
.base64 "BQAASIneSIHGANAAAEiJ2kiBwgA4AQD/VCQghcA="
je 221f
jmp 222f
221:
.base64 "QSHHSInfSIHHANAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
222:
.base64 "SInfSIHHwAQAAL4AAAAASInaSIHCADgBAP9UJChBicYxwIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgDwAABIidlIgcEAOAEARYnw/1QkQEEhx0iJ30iB"
.base64 "xwDwAAC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAEAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIA9AAASInZSIHBAEABAEWJ8P9UJEBBIcdIid9IgccA9AAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAIAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIA+AAASInZSIHBAEgBAEWJ8P9UJEBBIcdIid9IgccA+AAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAMAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIA/AAASInZSIHBAFABAEWJ8P9UJEBBIcdIid9IgccA/AAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4EAAAASInaSIHCADgBAP9UJChBica4BAAAAIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgAAAQBIidlIgcEAOAEARYnw/1QkQEEhx0iJ"
.base64 "30iBxwAAAQC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAUAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIABAEASInZSIHBAEABAEWJ8P9UJEBBIcdIid9IgccABAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAYAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIACAEASInZSIHBAEgBAEWJ8P9UJEBBIcdIid9IgccACAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAcAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIADAEASInZSIHBAFABAEWJ8P9UJEBBIcdIid9IgccADAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4IAAAASInaSIHCADgBAP9UJChBica4CAAAAIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgAQAQBIidlIgcEAOAEARYnw/1QkQEEhx0iJ"
.base64 "30iBxwAQAQC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAkAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAFAEASInZSIHBAEABAEWJ8P9UJEBBIcdIid9IgccAFAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAoAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAGAEASInZSIHBAEgBAEWJ8P9UJEBBIcdIid9IgccAGAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uAsAAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAHAEASInZSIHBAFABAEWJ8P9UJEBBIcdIid9IgccAHAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHwAQAAL4MAAAASInaSIHCADgBAP9UJChBica4DAAAAIiDAAUAAEiJ30iBx8AEAAC+AgAAAEiJ2kiBwgAgAQBIidlIgcEAOAEARYnw/1QkQEEhx0iJ"
.base64 "30iBxwAgAQC5QAAAAA=="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uA0AAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAJAEASInZSIHBAEABAEWJ8P9UJEBBIcdIid9IgccAJAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "uA4AAACIgwAFAABIid9IgcfABAAAvgIAAABIidpIgcIAKAEASInZSIHBAEgBAEWJ8P9UJEBBIcdIid9IgccAKAEAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "TInnSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
223:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 223b
.base64 "TInvSIPHAEiJ3kiBxgAEAAC5BAAAAA=="
224:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 224b
.base64 "TInvSIPHIEiJ3kiBxmAEAAC5BAAAAA=="
225:
.base64 "SIsGSIkHSIPHCEiDxghIg+kB"
jne 225b
.base64 "SInfSIHHAPAAAL4CAAAAugIAAABMielIgcGAAAAAQbhgAAAA/1QkOEiJ30iBxwD0AAC+AgAAALoCAAAATInpSIHB4AAAAEG4YAAAAP9UJDhIid9IgccA+AAA"
.base64 "vgIAAAC6AgAAAEyJ6UiBwUABAABBuGAAAAD/VCQ4SInfSIHHAPwAAL4CAAAAugIAAABMielIgcGgAQAAQbhgAAAA/1QkOEiJ30iBxwAAAQC+AgAAALoCAAAA"
.base64 "TInpSIHBAAIAAEG4YAAAAP9UJDhIid9IgccABAEAvgIAAAC6AgAAAEyJ6UiBwWACAABBuGAAAAD/VCQ4SInfSIHHAAgBAL4CAAAAugIAAABMielIgcHAAgAA"
.base64 "QbhgAAAA/1QkOEiJ30iBxwAMAQC+AgAAALoCAAAATInpSIHBIAMAAEG4YAAAAP9UJDhIid9IgccAEAEAvgIAAAC6AgAAAEyJ6UiBwYADAABBuGAAAAD/VCQ4"
.base64 "SInfSIHHABQBAL4CAAAAugIAAABMielIgcHgAwAAQbhgAAAA/1QkOEiJ30iBxwAYAQC+AgAAALoCAAAATInpSIHBQAQAAEG4YAAAAP9UJDhIid9IgccAHAEA"
.base64 "vgIAAAC6AgAAAEyJ6UiBwaAEAABBuGAAAAD/VCQ4SInfSIHHACABAL4CAAAAugIAAABMielIgcEABQAAQbhgAAAA/1QkOEiJ30iBxwAkAQC+AgAAALoCAAAA"
.base64 "TInpSIHBYAUAAEG4YAAAAP9UJDhIid9IgccAKAEAvgIAAAC6AgAAAEyJ6UiBwcAFAABBuGAAAAD/VCQ4SInfSIHHAPAAAEiJ3kiBxgAIAAD/VCQISInfSIHH"
.base64 "APQAAEiJ3kiBxgAIAAD/VCQISInfSIHHAPgAAEiJ3kiBxgAIAAD/VCQISInfSIHHAPwAAEiJ3kiBxgAIAAD/VCQISInfSIHHAAABAEiJ3kiBxgAIAAD/VCQI"
.base64 "SInfSIHHAAQBAEiJ3kiBxgAIAAD/VCQISInfSIHHAAgBAEiJ3kiBxgAIAAD/VCQISInfSIHHACwBAEiJ3kiBxgAQAABIidpIgcIA8AAA/1QkEEiJ30iBxwAs"
.base64 "AQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYADAEATIniSIPCIEyJ6UiBwSAGAAD/VCQYSInfSIHHACwBAEiJ3kiBxgAsAABIidpIgcIA8AAA/1Qk"
.base64 "EEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYAEAEATIniSIHCYAEAAEyJ6UiBwcAHAAD/VCQYSInfSIHHACwBAEiJ3kiBxgBIAABI"
.base64 "idpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYAFAEATIniSIHCoAIAAEyJ6UiBwWAJAAD/VCQYSInfSIHHACwB"
.base64 "AEiJ3kiBxgBkAABIidpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYAGAEATIniSIHC4AMAAEyJ6UiBwQALAAD/"
.base64 "VCQYSInfSIHHACwBAEiJ3kiBxgCAAABIidpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYAHAEATIniSIHCIAUA"
.base64 "AEyJ6UiBwaAMAAD/VCQYSInfSIHHACwBAEiJ3kiBxgCcAABIidpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iBxwAsAQBIid5IgcYA"
.base64 "IAEATIniSIHCYAYAAEyJ6UiBwUAOAAD/VCQYSInfSIHHACwBAEiJ3kiBxgC4AABIidpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYACAAA/1QkMEiJ30iB"
.base64 "xwAsAQBIid5IgcYAJAEATIniSIHCoAcAAEyJ6UiBweAPAAD/VCQYSInfSIHHACwBAEiJ3kiBxgDUAABIidpIgcIA8AAA/1QkEEiJ30iBxwAsAQBIid5IgcYA"
.base64 "CAAA/1QkMEiJ30iBxwAsAQBIid5IgcYAKAEATIniSIHC4AgAAEyJ6UiBwYARAAD/VCQYMcBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJ"
.base64 "Q0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOYAAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABI"
.base64 "id9Ig8cAvogAAAAx0kyJ4UiDwQBBuCAKAABJidlJgcHIAAAA/1QkSEiJ30iDxwC+iAAAALoIAAAAuR8AAABJidhJgcDIAAAA/1QkUEiJ30iDxwC+iAAAADHS"
.base64 "TInpSIPBQEG4QAAAAEmJ2UmBwcgAAAD/VCRYRIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa87_keygen_shared, . - rattle_vg_mldsa__vg_mldsa87_keygen_shared

# src/internal/vg_mldsa87_sign_with_cache_avx2.rs  vg_mldsa87_sign_with_cache_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa87_sign_with_cache_avx2, @function
rattle_vg_mldsa__vg_mldsa87_sign_with_cache_avx2:
.base64 "SI2kJGj///8="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_ntt_avx2]
.base64 "SIkEJA=="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_inv_ntt_avx2]
.base64 "SIlEJAg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_dot7_avx2]
.base64 "SIlEJBA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_montgomery_multiply_ntt_avx2]
.base64 "SIlEJBg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_avx2]
.base64 "SIlEJCA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_sub_avx2]
.base64 "SIlEJCg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_rej_ntt_poly8_avx2]
.base64 "SIlEJDA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_expand_mask_poly8_avx2]
.base64 "SIlEJDg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_high_pack_avx2]
.base64 "SIlEJEA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_low_bits_avx2]
.base64 "SIlEJEg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_norm_lt_avx2]
.base64 "SIlEJFA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_make_hint_avx2]
.base64 "SIlEJFg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_add_windows_avx2]
.base64 "SIlEJGA="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2]
.base64 "SIlEJGg="
lea rax, [rip + rattle_vg_mldsa__vg_mldsa_bit_pack_avx2]
.base64 "SIlEJHA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_absorb_scratch]
.base64 "SIlEJHg="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_pad_scratch]
.base64 "SImEJIAAAAA="
lea rax, [rip + rattle_vg_mldsa__vg_keccak_squeeze_scratch]
.base64 "SImEJIgAAAA="
call rattle_vg_mldsa__vg_mldsa87_sign_with_cache_body
.base64 "SI2kJJgAAADD"
.size rattle_vg_mldsa__vg_mldsa87_sign_with_cache_avx2, . - rattle_vg_mldsa__vg_mldsa87_sign_with_cache_avx2

# src/internal/vg_mldsa_expand_mask_poly8_avx2.rs  vg_mldsa_expand_mask_poly8_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_expand_mask_poly8_avx2, @function
rattle_vg_mldsa__vg_mldsa_expand_mask_poly8_avx2:
.base64 "SImZgB4AAEyJoYgeAABMiamQHgAATImxmB4AAEiJy0mJ/EmJ1UmJ9kyJ50iDxwBIid5Ig8YASInaSIHCQBUAAA=="
call rattle_vg_mldsa__vg_shake256_66x4_avx2
.base64 "TInnSIHHCAEAAEiJ3kiBxqAKAABIidpIgcJAFQAA"
call rattle_vg_mldsa__vg_shake256_66x4_avx2
.base64 "SInfSIPHAEyJ8U2J6EmDwAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHqAIAAEyJ8U2J6EmBwAAEAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHUAUAAEyJ8U2J6EmBwAAIAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHH+AcAAEyJ8U2J6EmBwAAMAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHoAoAAEyJ8U2J6EmBwAAQAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHSA0AAEyJ8U2J6EmBwAAUAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHH8A8AAEyJ8U2J6EmBwAAYAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInfSIHHmBIAAEyJ8U2J6EmBwAAcAAA="
call rattle_vg_mldsa__vg_mldsa_bit_unpack_avx2
.base64 "SInaSIuagB4AAEyLoogeAABMi6qQHgAATIuymB4AAMM="
.size rattle_vg_mldsa__vg_mldsa_expand_mask_poly8_avx2, . - rattle_vg_mldsa__vg_mldsa_expand_mask_poly8_avx2

# src/internal/vg_mldsa87_sign_with_cache_body.rs  vg_mldsa87_sign_with_cache_body
.p2align 6
.type rattle_vg_mldsa__vg_mldsa87_sign_with_cache_body, @function
rattle_vg_mldsa__vg_mldsa87_sign_with_cache_body:
.base64 "SYmYSAMAAEmJqFADAABNiaBYAwAATYmoYAMAAE2JsGgDAABNibhwAwAATInDSIn9SYn0SYnVSYnOQb8BAAAATYmIuAMAAEiJ30iBx4AEAABIie5Ig8YAuQIA"
.base64 "AAA="
20:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 20b
.base64 "SInfSIHHogQAAEiJ7kiDxgC5AgAAAA=="
21:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 21b
.base64 "SInfSIHHxAQAAEiJ7kiDxgC5AgAAAA=="
22:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 22b
.base64 "SInfSIHH5gQAAEiJ7kiDxgC5AgAAAA=="
23:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 23b
.base64 "SInfSIHHCAUAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHKgUAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHTAUAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHbgUAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "McCIg6AEAAAxwIiDoQQAALgBAAAAiIPCBAAAMcCIg8MEAAC4AgAAAIiD5AQAADHAiIPlBAAAuAMAAACIgwYFAAAxwIiDBwUAALgEAAAAiIMoBQAAMcCIgykF"
.base64 "AAC4BQAAAIiDSgUAADHAiINLBQAAuAYAAACIg2wFAAAxwIiDbQUAADHAiIOOBQAAuAEAAACIg48FAABIid9IgceABAAASIneSIHGAPwAAEiJ2kiBwgDcAQD/"
.base64 "VCQ4QSHHuAEAAACIg6AEAAC4AQAAAIiDoQQAALgCAAAAiIPCBAAAuAEAAACIg8MEAAC4AwAAAIiD5AQAALgBAAAAiIPlBAAAuAQAAACIgwYFAAC4AQAAAIiD"
.base64 "BwUAALgFAAAAiIMoBQAAuAEAAACIgykFAAC4BgAAAIiDSgUAALgBAAAAiINLBQAAMcCIg2wFAAC4AgAAAIiDbQUAALgBAAAAiIOOBQAAuAIAAACIg48FAABI"
.base64 "id9IgceABAAASIneSIHGABwBAEiJ2kiBwgDcAQD/VCQ4QSHHuAIAAACIg6AEAAC4AgAAAIiDoQQAALgDAAAAiIPCBAAAuAIAAACIg8MEAAC4BAAAAIiD5AQA"
.base64 "ALgCAAAAiIPlBAAAuAUAAACIgwYFAAC4AgAAAIiDBwUAALgGAAAAiIMoBQAAuAIAAACIgykFAAAxwIiDSgUAALgDAAAAiINLBQAAuAEAAACIg2wFAAC4AwAA"
.base64 "AIiDbQUAALgCAAAAiIOOBQAAuAMAAACIg48FAABIid9IgceABAAASIneSIHGADwBAEiJ2kiBwgDcAQD/VCQ4QSHHuAMAAACIg6AEAAC4AwAAAIiDoQQAALgE"
.base64 "AAAAiIPCBAAAuAMAAACIg8MEAAC4BQAAAIiD5AQAALgDAAAAiIPlBAAAuAYAAACIgwYFAAC4AwAAAIiDBwUAADHAiIMoBQAAuAQAAACIgykFAAC4AQAAAIiD"
.base64 "SgUAALgEAAAAiINLBQAAuAIAAACIg2wFAAC4BAAAAIiDbQUAALgDAAAAiIOOBQAAuAQAAACIg48FAABIid9IgceABAAASIneSIHGAFwBAEiJ2kiBwgDcAQD/"
.base64 "VCQ4QSHHuAQAAACIg6AEAAC4BAAAAIiDoQQAALgFAAAAiIPCBAAAuAQAAACIg8MEAAC4BgAAAIiD5AQAALgEAAAAiIPlBAAAMcCIgwYFAAC4BQAAAIiDBwUA"
.base64 "ALgBAAAAiIMoBQAAuAUAAACIgykFAAC4AgAAAIiDSgUAALgFAAAAiINLBQAAuAMAAACIg2wFAAC4BQAAAIiDbQUAALgEAAAAiIOOBQAAuAUAAACIg48FAABI"
.base64 "id9IgceABAAASIneSIHGAHwBAEiJ2kiBwgDcAQD/VCQ4QSHHuAUAAACIg6AEAAC4BQAAAIiDoQQAALgGAAAAiIPCBAAAuAUAAACIg8MEAAAxwIiD5AQAALgG"
.base64 "AAAAiIPlBAAAuAEAAACIgwYFAAC4BgAAAIiDBwUAALgCAAAAiIMoBQAAuAYAAACIgykFAAC4AwAAAIiDSgUAALgGAAAAiINLBQAAuAQAAACIg2wFAAC4BgAA"
.base64 "AIiDbQUAALgFAAAAiIOOBQAAuAYAAACIg48FAABIid9IgceABAAASIneSIHGAJwBAEiJ2kiBwgDcAQD/VCQ4QSHHuAYAAACIg6AEAAC4BgAAAIiDoQQAADHA"
.base64 "iIPCBAAAuAcAAACIg8MEAAC4AQAAAIiD5AQAALgHAAAAiIPlBAAAuAIAAACIgwYFAAC4BwAAAIiDBwUAALgDAAAAiIMoBQAAuAcAAACIgykFAAC4BAAAAIiD"
.base64 "SgUAALgHAAAAiINLBQAAuAUAAACIg2wFAAC4BwAAAIiDbQUAALgGAAAAiIOOBQAAuAcAAACIg48FAABIid9IgceABAAASIneSIHGALwBAEiJ2kiBwgDcAQD/"
.base64 "VCQ4QSHHRYX/"
jne 28f
jmp 29f
28:
.base64 "SInvSIHHgAAAAEiJ3kiBxgCgAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHH4AAAAEiJ3kiBxgCkAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHQAEAAEiJ3kiBxgCoAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHoAEAAEiJ3kiBxgCsAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHAAIAAEiJ3kiBxgCwAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHYAIAAEiJ3kiBxgC0AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHwAIAAEiJ3kiBxgC4AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHIAMAAEiJ3kiBxgC8AAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHgAMAAEiJ3kiBxgDAAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHH4AMAAEiJ3kiBxgDEAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHQAQAAEiJ3kiBxgDIAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHoAQAAEiJ3kiBxgDMAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHAAUAAEiJ3kiBxgDQAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHYAUAAEiJ3kiBxgDUAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SInvSIHHwAUAAEiJ3kiBxgDYAAA="
call rattle_vg_mldsa__vg_mldsa_small_table2
.base64 "SIuDuAMAAEiFwA=="
jne 210f
.base64 "SInvSIHHIAYAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwADcAAD/VCRwSInfSIHHANwAAEiJ3kiBxgAMAAD/VCQISInvSIHHwAcAAL6gAQAAuv8PAAC5ABAAAEmJ"
.base64 "2EmBwADgAAD/VCRwSInfSIHHAOAAAEiJ3kiBxgAMAAD/VCQISInvSIHHYAkAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwADkAAD/VCRwSInfSIHHAOQAAEiJ3kiB"
.base64 "xgAMAAD/VCQISInvSIHHAAsAAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwADoAAD/VCRwSInfSIHHAOgAAEiJ3kiBxgAMAAD/VCQISInvSIHHoAwAAL6gAQAAuv8P"
.base64 "AAC5ABAAAEmJ2EmBwADsAAD/VCRwSInfSIHHAOwAAEiJ3kiBxgAMAAD/VCQISInvSIHHQA4AAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwADwAAD/VCRwSInfSIHH"
.base64 "APAAAEiJ3kiBxgAMAAD/VCQISInvSIHH4A8AAL6gAQAAuv8PAAC5ABAAAEmJ2EmBwAD0AAD/VCRwSInfSIHHAPQAAEiJ3kiBxgAMAAD/VCQISInvSIHHgBEA"
.base64 "AL6gAQAAuv8PAAC5ABAAAEmJ2EmBwAD4AAD/VCRwSInfSIHHAPgAAEiJ3kiBxgAMAAD/VCQI"
jmp 211f
210:
.base64 "SInfSIHHANwAAEiJ7kiBxiBPAAC5AAIAAA=="
212:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 212b
211:
.base64 "McBIiQNIiUMISIlDEEiJQxhIiUMgSIlDKEiJQzBIiUM4SIlDQEiJQ0hIiUNQSIlDWEiJQ2BIiUNoSIlDcEiJQ3hIiYOAAAAASImDiAAAAEiJg5AAAABIiYOY"
.base64 "AAAASImDoAAAAEiJg6gAAABIiYOwAAAASImDuAAAAEiJg8AAAABIid9Ig8cAvogAAAAx0kiJ6UiDwSBBuCAAAABJidlJgcHIAAAA/5QkgAAAAEiJ30iDxwC+"
.base64 "iAAAALogAAAATInpSIPBAEG4IAAAAEmJ2UmBwcgAAAD/lCSAAAAASInfSIPHAL6IAAAAukAAAABMieFIg8EAQbhAAAAASYnZSYHByAAAAP+UJIAAAABIid9I"
.base64 "g8cAvogAAAC6gAAAALkfAAAASYnYSYHAyAAAAP+UJIgAAABIid9Ig8cAvogAAAAx0kiJ2UiBwcADAABBuEAAAABJidlJgcHIAAAA/5QkkAAAADHASImDgAMA"
.base64 "ALguAwAASImDeAMAAA=="
213:
.base64 "SInfSIHHAAwAAEiJ3kiBxsADAAC5BAAAAA=="
214:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 214b
.base64 "SIuDgAMAAEiDwACIg0AMAABIwegIiINBDAAASInfSIHHQgwAAEiJ3kiBxsADAAC5BAAAAA=="
215:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 215b
.base64 "SIuDgAMAAEiDwAGIg4IMAABIwegIiIODDAAASInfSIHHhAwAAEiJ3kiBxsADAAC5BAAAAA=="
216:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 216b
.base64 "SIuDgAMAAEiDwAKIg8QMAABIwegIiIPFDAAASInfSIHHxgwAAEiJ3kiBxsADAAC5BAAAAA=="
217:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 217b
.base64 "SIuDgAMAAEiDwAOIgwYNAABIwegIiIMHDQAASInfSIHHCA0AAEiJ3kiBxsADAAC5BAAAAA=="
218:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 218b
.base64 "SIuDgAMAAEiDwASIg0gNAABIwegIiINJDQAASInfSIHHSg0AAEiJ3kiBxsADAAC5BAAAAA=="
219:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 219b
.base64 "SIuDgAMAAEiDwAWIg4oNAABIwegIiIOLDQAASInfSIHHjA0AAEiJ3kiBxsADAAC5BAAAAA=="
220:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 220b
.base64 "SIuDgAMAAEiDwAaIg8wNAABIwegIiIPNDQAASInfSIHHzg0AAEiJ3kiBxsADAAC5BAAAAA=="
221:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 221b
.base64 "SIuDgAMAAEiDwAeIgw4OAABIwegIiIMPDgAASInfSIHHAAwAAL4AAAgASInaSIHCAEgAAEiJ2UiBwQDcAQD/VCRASInfSIHHAGQAAEiJ3kiBxgBIAAC5QAAA"
.base64 "AA=="
222:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 222b
.base64 "SInfSIHHAGQAAEiJ3kiBxgAMAAD/VCQISInfSIHHAGgAAEiJ3kiBxgBMAAC5QAAAAA=="
223:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 223b
.base64 "SInfSIHHAGgAAEiJ3kiBxgAMAAD/VCQISInfSIHHAGwAAEiJ3kiBxgBQAAC5QAAAAA=="
224:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 224b
.base64 "SInfSIHHAGwAAEiJ3kiBxgAMAAD/VCQISInfSIHHAHAAAEiJ3kiBxgBUAAC5QAAAAA=="
225:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 225b
.base64 "SInfSIHHAHAAAEiJ3kiBxgAMAAD/VCQISInfSIHHAHQAAEiJ3kiBxgBYAAC5QAAAAA=="
226:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 226b
.base64 "SInfSIHHAHQAAEiJ3kiBxgAMAAD/VCQISInfSIHHAHgAAEiJ3kiBxgBcAAC5QAAAAA=="
227:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 227b
.base64 "SInfSIHHAHgAAEiJ3kiBxgAMAAD/VCQISInfSIHHAHwAAEiJ3kiBxgBgAAC5QAAAAA=="
228:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 228b
.base64 "SInfSIHHAHwAAEiJ3kiBxgAMAAD/VCQISInfSIHHAIAAAEiJ3kiBxgD8AABIidpIgcIAZAAA/1QkGEiJ30iBxwCAAABIid5IgcYADAAA/1QkEEiJ30iBxwCE"
.base64 "AABIid5IgcYAGAEASInaSIHCAGQAAP9UJBhIid9IgccAhAAASIneSIHGAAwAAP9UJBBIid9IgccAiAAASIneSIHGADQBAEiJ2kiBwgBkAAD/VCQYSInfSIHH"
.base64 "AIgAAEiJ3kiBxgAMAAD/VCQQSInfSIHHAIwAAEiJ3kiBxgBQAQBIidpIgcIAZAAA/1QkGEiJ30iBxwCMAABIid5IgcYADAAA/1QkEEiJ30iBxwCQAABIid5I"
.base64 "gcYAbAEASInaSIHCAGQAAP9UJBhIid9IgccAkAAASIneSIHGAAwAAP9UJBBIid9IgccAlAAASIneSIHGAIgBAEiJ2kiBwgBkAAD/VCQYSInfSIHHAJQAAEiJ"
.base64 "3kiBxgAMAAD/VCQQSInfSIHHAJgAAEiJ3kiBxgCkAQBIidpIgcIAZAAA/1QkGEiJ30iBxwCYAABIid5IgcYADAAA/1QkEEiJ30iBxwCcAABIid5IgcYAwAEA"
.base64 "SInaSIHCAGQAAP9UJBhIid9IgccAnAAASIneSIHGAAwAAP9UJBBIid9IgccAgAAAvgD/AwBIidpIgcIACAAAuYAAAAD/VCRISInfSIHHAIQAAL4A/wMASIna"
.base64 "SIHCgAgAALmAAAAA/1QkSEiJ30iBxwCIAAC+AP8DAEiJ2kiBwgAJAAC5gAAAAP9UJEhIid9IgccAjAAAvgD/AwBIidpIgcKACQAAuYAAAAD/VCRISInfSIHH"
.base64 "AJAAAL4A/wMASInaSIHCAAoAALmAAAAA/1QkSEiJ30iBxwCUAAC+AP8DAEiJ2kiBwoAKAAC5gAAAAP9UJEhIid9IgccAmAAAvgD/AwBIidpIgcIACwAAuYAA"
.base64 "AAD/VCRISInfSIHHAJwAAL4A/wMASInaSIHCgAsAALmAAAAA/1QkSDHASIkDSIlDCEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hI"
.base64 "iUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJg4gAAABIiYOQAAAASImDmAAAAEiJg6AAAABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAA"
.base64 "MdJMieFIg8EAQbhAAAAASYnZSYHByAAAAP+UJIAAAABIid9Ig8cAvogAAAC6QAAAAEiJ2UiBwQAIAABBuAAEAABJidlJgcHIAAAA/5QkgAAAAEiJ30iDxwC+"
.base64 "iAAAADHSuR8AAABJidhJgcDIAAAA/5QkiAAAAEiJ30iDxwC+iAAAADHSSInZSIHBEAQAAEG4QAAAAEmJ2UmBwcgAAAD/lCSQAAAASInfSIHHEAQAAL5AAAAA"
.base64 "ujwAAABIidlIgcEAFAAASYnYSYHAAAwAAA=="
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "hcA="
jne 229f
.base64 "Qb8AAAAAuAEAAABIiYN4AwAA"
jmp 230f
229:
.base64 "SInfSIHHABQAAEiJ3kiBxqAGAAA="
call rattle_vg_mldsa__vg_mldsa_windows
.base64 "Qb8BAAAAMcBIiYOIAwAASInfSIHHAEgAAEiJ3kiBxqAGAABIidpIgcIAoAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAEgAAL6I/wcA/1QkWEEhx0WF"
.base64 "/w=="
jne 231f
jmp 232f
231:
.base64 "SInfSIHHAEwAAEiJ3kiBxqAGAABIidpIgcIApAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAEwAAL6I/wcA/1QkWEEhx0WF/w=="
jne 233f
jmp 234f
233:
.base64 "SInfSIHHAFAAAEiJ3kiBxqAGAABIidpIgcIAqAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAFAAAL6I/wcA/1QkWEEhx0WF/w=="
jne 235f
jmp 236f
235:
.base64 "SInfSIHHAFQAAEiJ3kiBxqAGAABIidpIgcIArAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAFQAAL6I/wcA/1QkWEEhx0WF/w=="
jne 237f
jmp 238f
237:
.base64 "SInfSIHHAFgAAEiJ3kiBxqAGAABIidpIgcIAsAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAFgAAL6I/wcA/1QkWEEhx0WF/w=="
jne 239f
jmp 240f
239:
.base64 "SInfSIHHAFwAAEiJ3kiBxqAGAABIidpIgcIAtAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAFwAAL6I/wcA/1QkWEEhx0WF/w=="
jne 241f
jmp 242f
241:
.base64 "SInfSIHHAGAAAEiJ3kiBxqAGAABIidpIgcIAuAAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAGAAAL6I/wcA/1QkWEEhx0WF/w=="
jne 243f
243:
242:
240:
238:
236:
234:
232:
.base64 "RYX/"
jne 244f
jmp 245f
244:
.base64 "SInfSIHHAIAAAEiJ3kiBxqAGAABIidpIgcIAvQAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAIAAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 246f
jmp 247f
246:
.base64 "SInfSIHHAIQAAEiJ3kiBxqAGAABIidpIgcIAwQAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAIQAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 248f
jmp 249f
248:
.base64 "SInfSIHHAIgAAEiJ3kiBxqAGAABIidpIgcIAxQAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAIgAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 250f
jmp 251f
250:
.base64 "SInfSIHHAIwAAEiJ3kiBxqAGAABIidpIgcIAyQAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAIwAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 252f
jmp 253f
252:
.base64 "SInfSIHHAJAAAEiJ3kiBxqAGAABIidpIgcIAzQAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAJAAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 254f
jmp 255f
254:
.base64 "SInfSIHHAJQAAEiJ3kiBxqAGAABIidpIgcIA0QAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAJQAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 256f
jmp 257f
256:
.base64 "SInfSIHHAJgAAEiJ3kiBxqAGAABIidpIgcIA1QAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAJgAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 258f
jmp 259f
258:
.base64 "SInfSIHHAJwAAEiJ3kiBxqAGAABIidpIgcIA2QAAuTwAAABBuBkAAABBuSwBAAD/VCRoSInfSIHHAJwAAL4A/wMASInaSIHCABwAAP9UJFBIid9IgccAHAAA"
.base64 "voj+AwD/VCRYQSHHRYX/"
jne 260f
260:
259:
257:
255:
253:
251:
249:
247:
.base64 "RYX/"
jne 261f
jmp 262f
261:
.base64 "SInfSIHHABQAAEiJ3kiBxgAMAAD/VCQISInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA3AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAg"
.base64 "AAC+AP8DAP9UJFhBIcdIid9IgccAJAAASIneSIHGAIAAALlAAAAA"
263:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 263b
.base64 "SInfSIHHAIAAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCAAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCAAAC6AP8DAEiJ2UiBwQAoAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA4AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAIQAALlAAAAA"
264:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 264b
.base64 "SInfSIHHAIQAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCEAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCEAAC6AP8DAEiJ2UiBwQAsAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA5AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAIgAALlAAAAA"
265:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 265b
.base64 "SInfSIHHAIgAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCIAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCIAAC6AP8DAEiJ2UiBwQAwAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA6AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAIwAALlAAAAA"
266:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 266b
.base64 "SInfSIHHAIwAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCMAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCMAAC6AP8DAEiJ2UiBwQA0AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA7AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAJAAALlAAAAA"
267:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 267b
.base64 "SInfSIHHAJAAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCQAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCQAAC6AP8DAEiJ2UiBwQA4AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA8AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAJQAALlAAAAA"
268:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 268b
.base64 "SInfSIHHAJQAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCUAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCUAAC6AP8DAEiJ2UiBwQA8AAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA9AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAJgAALlAAAAA"
269:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 269b
.base64 "SInfSIHHAJgAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCYAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCYAAC6AP8DAEiJ2UiBwQBAAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAASInfSIHHACAAAEiJ3kiBxgAUAABIidpIgcIA+AAA/1QkIEiJ30iBxwAgAABIid5IgcYADAAA/1QkEEiJ30iBxwAgAAC+AP8DAP9UJFhB"
.base64 "IcdIid9IgccAJAAASIneSIHGAJwAALlAAAAA"
270:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 270b
.base64 "SInfSIHHAJwAAEiJ3kiBxgAgAAD/VCQoSInfSIHHACQAAEiJ3kiBxgCcAAD/VCQwSInfSIHHACQAAEiJ3kiBxgCcAAC6AP8DAEiJ2UiBwQBEAAD/VCRgi4uI"
.base64 "AwAAAcFIiYuIAwAAi4OIAwAASIPoTEjB6D9BIcc="
262:
245:
.base64 "RYX/"
jne 271f
.base64 "SIuDgAMAAEiDwAdIiYOAAwAA"
jmp 272f
271:
.base64 "uAEAAABIiYN4AwAA"
272:
230:
.base64 "SIuDeAMAAEiD6AFIiYN4AwAA"
jne 213b
.base64 "RYX/"
jne 273f
jmp 274f
273:
.base64 "TIn3SIPHAEiJ3kiBxhAEAAC5BAAAAA=="
275:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 275b
.base64 "SInfSIHHAEgAAL7//wcAugAACABMifFIg8FAQbiAAgAA/1QkeEiJ30iBxwBMAAC+//8HALoAAAgATInxSIHBwAIAAEG4gAIAAP9UJHhIid9IgccAUAAAvv//"
.base64 "BwC6AAAIAEyJ8UiBwUAFAABBuIACAAD/VCR4SInfSIHHAFQAAL7//wcAugAACABMifFIgcHABwAAQbiAAgAA/1QkeEiJ30iBxwBYAAC+//8HALoAAAgATInx"
.base64 "SIHBQAoAAEG4gAIAAP9UJHhIid9IgccAXAAAvv//BwC6AAAIAEyJ8UiBwcAMAABBuIACAAD/VCR4SInfSIHHAGAAAL7//wcAugAACABMifFIgcFADwAAQbiA"
.base64 "AgAA/1QkeEiJ30iBxwAoAAC+AAgAALpLAAAATInxSIHBwBEAAEG4UwAAAA=="
call rattle_vg_mldsa__vg_mldsa_hint_bit_pack
274:
29:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa87_sign_with_cache_body, . - rattle_vg_mldsa__vg_mldsa87_sign_with_cache_body

# src/internal/vg_mldsa_dot8_avx2.rs  vg_mldsa_dot8_avx2
.p2align 6
.type rattle_vg_mldsa__vg_mldsa_dot8_avx2, @function
rattle_vg_mldsa__vg_mldsa_dot8_avx2:
.base64 "uAHgfwDEYflu+MRCfVj/uP/ff/zEYflu8MRCfVj2SYn4SYnyuSAAAAA="
20:
.base64 "xMF+bwLF/m8Kxf1w8PXF/XDZ9cXN9PPF/fTBxf1v6MTBfm+CAAQAAMX+b4oABAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAIAADF/m+KAAgA"
.base64 "AMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IADAAAxf5vigAMAADF/XDQ9cX9cNn1xe3008X99MHF1dToxc3U8sTBfm+CABAAAMX+b4oAEAAAxf1w"
.base64 "0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLEwX5vggAUAADF/m+KABQAAMX9cND1xf1w2fXF7fTTxf30wcXV1OjFzdTyxMF+b4IAGAAAxf5vigAYAADF/XDQ9cX9"
.base64 "cNn1xe3008X99MHF1dToxc3U8sTBfm+CABwAAMX+b4oAHAAAxf1w0PXF/XDZ9cXt9NPF/fTBxdXU6MXN1PLFjfTVxYX00sXV1OrF1XPVIMWN9NbFhfTSxc3U"
.base64 "8sXV6+7EwVX618TiVTvqxMF+fyhJg8AgSYPCIEiDwiBIg+kB"
jne 20b
.base64 "xfh3ww=="
.size rattle_vg_mldsa__vg_mldsa_dot8_avx2, . - rattle_vg_mldsa__vg_mldsa_dot8_avx2

# src/internal/vg_mldsa87_verify_message_cached_shared.rs  vg_mldsa87_verify_message_cached_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa87_verify_message_cached_shared, @function
rattle_vg_mldsa__vg_mldsa87_verify_message_cached_shared:
.base64 "SYH4AAEAAA=="
jb 20f
.base64 "uAIAAAA="
jmp 21f
20:
.base64 "TItcJAhMi1QkELgAAAAAV1ZSUUFQQVFBUkFTUESIRCQBSIt8JAhIgccANAIAuAAAAABIiQdIiUcISIlHEEiJRxhIiUcgSIlHKEiJRzBIiUc4SIlHQEiJR0hI"
.base64 "iUdQSIlHWEiJR2BIiUdoSIlHcEiJR3hIiYeAAAAASImHiAAAAEiJh5AAAABIiYeYAAAASImHoAAAAEiJh6gAAABIiYewAAAASImHuAAAAEiJh8AAAABIi3wk"
.base64 "CEiBxwA0AgC+iAAAALoAAAAASItMJBBBuEAAAABMi0wkCEmBwcg0AgA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6QAAAAEiJ4UG4AgAAAEyLTCQISYHByDQCAA=="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6QgAAAEiLTCQoTItEJCBMi0wkCEmBwcg0AgA="
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAABIicJIi0wkOEyLRCQwTItMJAhJgcHINAIA"
call rattle_vg_mldsa__vg_keccak_absorb_scratch
.base64 "SIt8JAhIgccANAIAvogAAABIicK5HwAAAEyLRCQISYHAyDQCAA=="
call rattle_vg_mldsa__vg_keccak_pad_scratch
.base64 "SIt8JAhIgccANAIAvogAAAC6AAAAAEiLTCQISIHBSDcCAEG4QAAAAEyLTCQISYHByDQCAA=="
call rattle_vg_mldsa__vg_keccak_squeeze_scratch
.base64 "SIt8JEBIi3QkCEiBxkg3AgBIi1QkGEiLTCQIQbgAAAAA"
call rattle_vg_mldsa__vg_mldsa87_verify_with_cache_shared
.base64 "QVtBW0FbQVtBW0FbQVtBW0Fb"
21:
.base64 "ww=="
.size rattle_vg_mldsa__vg_mldsa87_verify_message_cached_shared, . - rattle_vg_mldsa__vg_mldsa87_verify_message_cached_shared

# src/internal/vg_mldsa87_verify_with_cache_shared.rs  vg_mldsa87_verify_with_cache_shared
.p2align 6
.type rattle_vg_mldsa__vg_mldsa87_verify_with_cache_shared, @function
rattle_vg_mldsa__vg_mldsa87_verify_with_cache_shared:
.base64 "SImZSAMAAEiJqVADAABMiaFYAwAATImpYAMAAEyJsWgDAABMiblwAwAASInLSIn9SYn0SYnVQb8BAAAATImBeAMAAEyJ70iBx8ARAAC+UwAAALpLAAAASInZ"
.base64 "SIHBACAAAEG4AAgAAA=="
call rattle_vg_mldsa__vg_mldsa_hint_bit_unpack
.base64 "QYnHRYX/"
jne 20f
jmp 21f
20:
.base64 "TInvSIPHQL6AAgAAuv//BwC5AAAIAEmJ2EmBwABEAAD/lCSgAAAASInfSIHHAEQAAL6I/wcA/5QkkAAAAEEhx0yJ70iBx8ACAAC+gAIAALr//wcAuQAACABJ"
.base64 "idhJgcAASAAA/5QkoAAAAEiJ30iBxwBIAAC+iP8HAP+UJJAAAABBIcdMie9IgcdABQAAvoACAAC6//8HALkAAAgASYnYSYHAAEwAAP+UJKAAAABIid9IgccA"
.base64 "TAAAvoj/BwD/lCSQAAAAQSHHTInvSIHHwAcAAL6AAgAAuv//BwC5AAAIAEmJ2EmBwABQAAD/lCSgAAAASInfSIHHAFAAAL6I/wcA/5QkkAAAAEEhx0yJ70iB"
.base64 "x0AKAAC+gAIAALr//wcAuQAACABJidhJgcAAVAAA/5QkoAAAAEiJ30iBxwBUAAC+iP8HAP+UJJAAAABBIcdMie9IgcfADAAAvoACAAC6//8HALkAAAgASYnY"
.base64 "SYHAAFgAAP+UJKAAAABIid9IgccAWAAAvoj/BwD/lCSQAAAAQSHHTInvSIHHQA8AAL6AAgAAuv//BwC5AAAIAEmJ2EmBwABcAAD/lCSgAAAASInfSIHHAFwA"
.base64 "AL6I/wcA/5QkkAAAAEEhx0WF/w=="
jne 22f
jmp 23f
22:
.base64 "SInfSIHHAAoAAEiJ7kiDxgC5AgAAAA=="
24:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 24b
.base64 "SInfSIHHIgoAAEiJ7kiDxgC5AgAAAA=="
25:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 25b
.base64 "SInfSIHHRAoAAEiJ7kiDxgC5AgAAAA=="
26:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 26b
.base64 "SInfSIHHZgoAAEiJ7kiDxgC5AgAAAA=="
27:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 27b
.base64 "SInfSIHHiAoAAEiJ7kiDxgC5AgAAAA=="
28:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 28b
.base64 "SInfSIHHqgoAAEiJ7kiDxgC5AgAAAA=="
29:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 29b
.base64 "SInfSIHHzAoAAEiJ7kiDxgC5AgAAAA=="
210:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 210b
.base64 "SInfSIHH7goAAEiJ7kiDxgC5AgAAAA=="
211:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 211b
.base64 "McCIgyAKAAAxwIiDIQoAALgBAAAAiINCCgAAMcCIg0MKAAC4AgAAAIiDZAoAADHAiINlCgAAuAMAAACIg4YKAAAxwIiDhwoAALgEAAAAiIOoCgAAMcCIg6kK"
.base64 "AAC4BQAAAIiDygoAADHAiIPLCgAAuAYAAACIg+wKAAAxwIiD7QoAADHAiIMOCwAAuAEAAACIgw8LAABIid9IgccACgAASIneSIHGAHAAAEiJ2kiBwgBwAQD/"
.base64 "lCSYAAAAQSHHhcA="
je 212f
jmp 213f
212:
.base64 "SInfSIHHAHAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
213:
.base64 "uAEAAACIgyAKAAC4AQAAAIiDIQoAALgCAAAAiINCCgAAuAEAAACIg0MKAAC4AwAAAIiDZAoAALgBAAAAiINlCgAAuAQAAACIg4YKAAC4AQAAAIiDhwoAALgF"
.base64 "AAAAiIOoCgAAuAEAAACIg6kKAAC4BgAAAIiDygoAALgBAAAAiIPLCgAAMcCIg+wKAAC4AgAAAIiD7QoAALgBAAAAiIMOCwAAuAIAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGAJAAAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 214f
jmp 215f
214:
.base64 "SInfSIHHAJAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
215:
.base64 "uAIAAACIgyAKAAC4AgAAAIiDIQoAALgDAAAAiINCCgAAuAIAAACIg0MKAAC4BAAAAIiDZAoAALgCAAAAiINlCgAAuAUAAACIg4YKAAC4AgAAAIiDhwoAALgG"
.base64 "AAAAiIOoCgAAuAIAAACIg6kKAAAxwIiDygoAALgDAAAAiIPLCgAAuAEAAACIg+wKAAC4AwAAAIiD7QoAALgCAAAAiIMOCwAAuAMAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGALAAAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 216f
jmp 217f
216:
.base64 "SInfSIHHALAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
217:
.base64 "uAMAAACIgyAKAAC4AwAAAIiDIQoAALgEAAAAiINCCgAAuAMAAACIg0MKAAC4BQAAAIiDZAoAALgDAAAAiINlCgAAuAYAAACIg4YKAAC4AwAAAIiDhwoAADHA"
.base64 "iIOoCgAAuAQAAACIg6kKAAC4AQAAAIiDygoAALgEAAAAiIPLCgAAuAIAAACIg+wKAAC4BAAAAIiD7QoAALgDAAAAiIMOCwAAuAQAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGANAAAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 218f
jmp 219f
218:
.base64 "SInfSIHHANAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
219:
.base64 "uAQAAACIgyAKAAC4BAAAAIiDIQoAALgFAAAAiINCCgAAuAQAAACIg0MKAAC4BgAAAIiDZAoAALgEAAAAiINlCgAAMcCIg4YKAAC4BQAAAIiDhwoAALgBAAAA"
.base64 "iIOoCgAAuAUAAACIg6kKAAC4AgAAAIiDygoAALgFAAAAiIPLCgAAuAMAAACIg+wKAAC4BQAAAIiD7QoAALgEAAAAiIMOCwAAuAUAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGAPAAAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 220f
jmp 221f
220:
.base64 "SInfSIHHAPAAALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
221:
.base64 "uAUAAACIgyAKAAC4BQAAAIiDIQoAALgGAAAAiINCCgAAuAUAAACIg0MKAAAxwIiDZAoAALgGAAAAiINlCgAAuAEAAACIg4YKAAC4BgAAAIiDhwoAALgCAAAA"
.base64 "iIOoCgAAuAYAAACIg6kKAAC4AwAAAIiDygoAALgGAAAAiIPLCgAAuAQAAACIg+wKAAC4BgAAAIiD7QoAALgFAAAAiIMOCwAAuAYAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGABABAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 222f
jmp 223f
222:
.base64 "SInfSIHHABABALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
223:
.base64 "uAYAAACIgyAKAAC4BgAAAIiDIQoAADHAiINCCgAAuAcAAACIg0MKAAC4AQAAAIiDZAoAALgHAAAAiINlCgAAuAIAAACIg4YKAAC4BwAAAIiDhwoAALgDAAAA"
.base64 "iIOoCgAAuAcAAACIg6kKAAC4BAAAAIiDygoAALgHAAAAiIPLCgAAuAUAAACIg+wKAAC4BwAAAIiD7QoAALgGAAAAiIMOCwAAuAcAAACIgw8LAABIid9IgccA"
.base64 "CgAASIneSIHGADABAEiJ2kiBwgBwAQD/lCSYAAAAQSHHhcA="
je 224f
jmp 225f
224:
.base64 "SInfSIHHADABALkAAgAA"
call rattle_vg_mldsa__vg_mldsa_mask
225:
.base64 "TInvSIPHAL5AAAAAujwAAABIidlIgcEAYAAASYnYSYHAABAAAA=="
call rattle_vg_mldsa__vg_mldsa_sample_in_ball
.base64 "QSHHSInfSIHHAGAAALlAAAAA"
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEQAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEgAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAEwAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAFAAAEiJ3kiBxgAQ"
.base64 "AAD/VCRoSInfSIHHAFQAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAFgAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAFwAAEiJ3kiBxgAQAAD/VCRoSInfSIHHAGAAAEiJ"
.base64 "3kiBxgAQAAD/VCRouAAAAABIid9IgccAQAAAuUAAAAA="
call rattle_vg_mldsa__vg_mldsa_mask
.base64 "SInfSIHHAEAAAEiJ3kiBxgBgAAD/lCSAAAAASIuDeAMAAEiFwA=="
jne 226f
.base64 "SInvSIPHIEiJ3kiBxgBsAAD/lCSoAAAASInfSIHHAGwAAEiJ3kiBxgAQAAD/VCRo"
jmp 227f
226:
.base64 "SInfSIHHAGwAAEiJ7kiBxiAKAAC5QAAAAA=="
228:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 228b
227:
.base64 "SInfSIHHAGgAAEiJ3kiBxgBsAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAgAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BAAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 229f
.base64 "SInvSIHHYAEAAEiJ3kiBxgCIAAD/lCSoAAAASInfSIHHAIgAAEiJ3kiBxgAQAAD/VCRo"
jmp 230f
229:
.base64 "SInfSIHHAIgAAEiJ7kiBxiAOAAC5QAAAAA=="
231:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 231b
230:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCIAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAkAABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BAAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 232f
.base64 "SInvSIHHoAIAAEiJ3kiBxgCkAAD/lCSoAAAASInfSIHHAKQAAEiJ3kiBxgAQAAD/VCRo"
jmp 233f
232:
.base64 "SInfSIHHAKQAAEiJ7kiBxiASAAC5QAAAAA=="
234:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 234b
233:
.base64 "SInfSIHHAGgAAEiJ3kiBxgCkAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAoAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BQAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 235f
.base64 "SInvSIHH4AMAAEiJ3kiBxgDAAAD/lCSoAAAASInfSIHHAMAAAEiJ3kiBxgAQAAD/VCRo"
jmp 236f
235:
.base64 "SInfSIHHAMAAAEiJ7kiBxiAWAAC5QAAAAA=="
237:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 237b
236:
.base64 "SInfSIHHAGgAAEiJ3kiBxgDAAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAsAABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BQAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 238f
.base64 "SInvSIHHIAUAAEiJ3kiBxgDcAAD/lCSoAAAASInfSIHHANwAAEiJ3kiBxgAQAAD/VCRo"
jmp 239f
238:
.base64 "SInfSIHHANwAAEiJ7kiBxiAaAAC5QAAAAA=="
240:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 240b
239:
.base64 "SInfSIHHAGgAAEiJ3kiBxgDcAABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwAwAABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BgAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 241f
.base64 "SInvSIHHYAYAAEiJ3kiBxgD4AAD/lCSoAAAASInfSIHHAPgAAEiJ3kiBxgAQAAD/VCRo"
jmp 242f
241:
.base64 "SInfSIHHAPgAAEiJ7kiBxiAeAAC5QAAAAA=="
243:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 243b
242:
.base64 "SInfSIHHAGgAAEiJ3kiBxgD4AABIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwA0AABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BgAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 244f
.base64 "SInvSIHHoAcAAEiJ3kiBxgAUAQD/lCSoAAAASInfSIHHABQBAEiJ3kiBxgAQAAD/VCRo"
jmp 245f
244:
.base64 "SInfSIHHABQBAEiJ7kiBxiAiAAC5QAAAAA=="
246:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 246b
245:
.base64 "SInfSIHHAGgAAEiJ3kiBxgAUAQBIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwA4AABIid5IgcYAaAAAugD/AwBIidlIgcEA"
.base64 "BwAAQbiAAAAA/5QkiAAAAEiLg3gDAABIhcA="
jne 247f
.base64 "SInvSIHH4AgAAEiJ3kiBxgAwAQD/lCSoAAAASInfSIHHADABAEiJ3kiBxgAQAAD/VCRo"
jmp 248f
247:
.base64 "SInfSIHHADABAEiJ7kiBxiAmAAC5QAAAAA=="
249:
.base64 "8w9vBvMPfwdIg8cQSIPGEEiD6QE="
jne 249b
248:
.base64 "SInfSIHHAGgAAEiJ3kiBxgAwAQBIidpIgcIAQAAA/1QkeEiJ30iBxwBoAABIid5IgcYAEAAA/1QkcEiJ30iBxwA8AABIid5IgcYAaAAAugD/AwBIidlIgcGA"
.base64 "BwAAQbiAAAAA/5QkiAAAADHASIkDSIlDCEiJQxBIiUMYSIlDIEiJQyhIiUMwSIlDOEiJQ0BIiUNISIlDUEiJQ1hIiUNgSIlDaEiJQ3BIiUN4SImDgAAAAEiJ"
.base64 "g4gAAABIiYOQAAAASImDmAAAAEiJg6AAAABIiYOoAAAASImDsAAAAEiJg7gAAABIiYPAAAAASInfSIPHAL6IAAAAMdJMieFIg8EAQbhAAAAASYnZSYHByAAA"
.base64 "AP+UJLAAAABIid9Ig8cAvogAAAC6QAAAAEiJ2UiBwQAEAABBuAAEAABJidlJgcHIAAAA/5QksAAAAEiJ30iDxwC+iAAAADHSuR8AAABJidhJgcDIAAAA/5Qk"
.base64 "uAAAAEiJ30iDxwC+iAAAADHSSInZSIHBAAgAAEG4QAAAAEmJ2UmBwcgAAAD/lCTAAAAASIneSIHGAAgAAEyJ70iDxwC5QAAAALoAAAAA"
250:
.base64 "D7YGRA+2B0wxwEgJwkiDxgFIg8cBSIPpAQ=="
jne 250b
.base64 "SIPqAUgZwEEhxw=="
23:
21:
.base64 "RIn4TIu7cAMAAEyLs2gDAABMi6tgAwAATIujWAMAAEiLq1ADAABIi5tIAwAAww=="
.size rattle_vg_mldsa__vg_mldsa87_verify_with_cache_shared, . - rattle_vg_mldsa__vg_mldsa87_verify_with_cache_shared

.section .rodata
.p2align 6
.type rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2, @object
rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2:
.base64 "AP4/AAD+PwD3ZAAA92QAAAMRWAADEVgABPV3AAT1dwBEngMARJ4DABkBdAAZAXQAKYFyACmBcgAkHgcAJB4HACveGwAr3hsAK+kjACvpIwCuZHoArmR6AID0"
.base64 "XwCA9F8AdZovAHWaLwAK21MACttTAEl6LwBJei8AJ+UoACflKABYlikAWJYpAHCgDwBwoA8ApWVvAKVlbwCItzYAiLc2AJF9dwCRfXcAocpuAKHKbgBo+ScA"
.base64 "aPknAHyzXwB8s18A141fANeNXwDo+kQA6PpEAPiEagD4hGoAmdxNAJncTQA10BoANdAaACOUfwAjlH8AATI9AAEyPQDFRQQAxUUEAGdKKQBnSikAZ0opAGdK"
.base64 "KQAgdgEAIHYBACB2AQAgdgEAzfQuAM30LgDN9C4AzfQuAMXeNQDF3jUAxd41AMXeNQAEhWYABIVmAASFZgAEhWYALRBJAC0QSQAtEEkALRBJANUnWQDVJ1kA"
.base64 "1SdZANUnWQCvvjsAr747AK++OwCvvjsAhvVEAIb1RACG9UQAhvVEAH1uUQB9blEAfW5RAH1uUQCWijYAloo2AJaKNgCWijYAQh5UAEIeVABCHlQAQh5UAAAE"
.base64 "NgAABDYAAAQ2AAAENgBOSnsATkp7AE5KewBOSnsAnNYjAJzWIwCc1iMAnNYjAF6ldwBepXcAXqV3AF6ldwA+8mUAPvJlAD7yZQA+8mUA18pmANfKZgDXymYA"
.base64 "18pmAB5+NQAefjUAHn41AB5+NQBaj0UAWo9FAFqPRQBaj0UAP4Q1AD+ENQA/hDUAP4Q1ABg2XwAYNl8AGDZfABg2XwBddGcAXXRnAF10ZwBddGcAjHM4AIxz"
.base64 "OACMczgAjHM4AKhjDACoYwwAqGMMAKhjDACaGwgAmhsIAJobCACaGwgAdo8OAHaPDgB2jw4Ado8OAFM4OwBTODsAUzg7AFM4OwA0hTsANIU7ADSFOwA0hTsA"
.base64 "MdxYADHcWAAx3FgAMdxYAFSdHwBUnR8AVJ0fAFSdHwAuL1UALi9VAC4vVQAuL1UA5uZDAObmQwDQwUcA0MFHAIKMaACCjGgAGnhRABp4UQBetmkAXrZpAMc1"
.base64 "IQDHNSEA7gk1AO4JNQC8r2cAvK9nAHavbAB2r2wAc5BBAHOQQQBylx0AcpcdAPeccAD3nHAAgTJPAIEyTwDhcEgA4XBIAK+yTwCvsk8Ayu8BAMrvAQDyEDQA"
.base64 "8hA0ADjGIAA4xiAAht5wAIbecACfbikAn24pAKSXUgCkl1IAbpp5AG6aeQBMhEcATIRHAAoUWgAKFFoAg6J1AIOidQA8hn8APIZ/ABQhbQAUIW0A+OlrAPjp"
.base64 "awDeC3oA3gt6AGNFHABjRRwA1JUUANSVFABjDGoAYwxqAOrbTADq20wAF8QHABfEBwDwCgQA8AoEAIhFLwCIRS8AAK0AAACtAABEzQ0ARM0NAL8WbwC/Fm8A"
.base64 "Wmc8AFpnPADLC0cAywtHAEg5GQBIORkAf75/AH++fwDBSU4AwUlOAGx1JABsdSQAoZgLAKGYCwDgp3wA4Kd8AAnIawAJyGsAbOQCAGzkAgDCNjAAwjYwAAmo"
.base64 "SQAJqEkA959jAPefYwCUHFsAlBxbAAUTFAAFExQA4Sp9AOEqfQCSdxQAkncUACWeEwAlnhMARXlzAEV5cwDhsGcA4bBnAAPoaQAD6GkAo85RAKPOUQBYgEgA"
.base64 "WIBIAJ2nRACdp0QA2Zc6ANmXOgCT6h8AWv8zAHPfTAD7PSIA1FgjAPhBOgCgi1oAI4RJAPUSBACHJSUAoShKAP2CRgDxBG0AXZs1AFebbQDfJU8AXr4NABpe"
.base64 "HACDjwcAi0JnAObgDQBafwwABTd/AP3mdwAi4HUA9zpQAH6ZSQDX3HcAhAAfAIbvMACTJXQAwwFJABk5BQAMYQQA53I0ADzgTABCrVoAG7A+AMd8GgAkGQMA"
.base64 "5V4rAJkRKQAc4T0AhAkTADtaWABxTRMAUfAlAEZaGAAZZUYAvhQTAIowUgA/hRwAkTgoAJG7SQBLCx0Ap9ZvAL+IawAb4RIA5f14AMcGFAA/Pk0AMA1qAINy"
.base64 "MgBv7WEAVFlsAJlAHQAF5BYA59sLAHkFWQCu5WoA6B0iAM/4MwA1mXcADapUABxxWAATDEcA+V9mAFixYwDYEAkAID5GAFkmYQCLHSUAmN0dAJhoMwC3cyUA"
.base64 "kFx9ALvUAgCoc20Av0xPABx8AgClXAwAmjcZAAiqGABx/S0AaIFHAD5sZAA9gVEAOcU1APfEIQD1+3AAFQE7AMAdBADnNRoADjQHAEZdeQDQTBoAmW5mADQG"
.base64 "bwCvXGQAaCYdANvlewDcX0UAZQdTALDBXQCTzAIABvhwAN5zeQAK/VwAKpwYAKrFSQBRancALM87AMoVPABoXhUATyN/AOAWawC39nIAzikeAA=="
.size rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2, . - rattle_vg_mldsa__VG_MLDSA_ZETAS_AVX2
.p2align 6
.type rattle_vg_mldsa__VG_MLDSA_PARSE_TBL, @object
rattle_vg_mldsa__VG_MLDSA_PARSE_TBL:
.base64 "AAECgAMEBYAGBwiACQoLgAQFBoAHCAmACgsMgA0OD4D//38A//9/AP//fwD//38A//9/AP//fwD//38A//9/AAHgfwAB4H8AAeB/AAHgfwAB4H8AAeB/AAHg"
.base64 "fwAB4H8A"
.size rattle_vg_mldsa__VG_MLDSA_PARSE_TBL, . - rattle_vg_mldsa__VG_MLDSA_PARSE_TBL
.p2align 6
.type rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL, @object
rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL:
.base64 "AIAAgAGAAYACgAKAA4ADgASABIAFgAWABoAGgAeAB4APAA8ADwAPAA8ADwAPAA8ADwAPAA8ADwAPAA8ADwAPAAkACQAJAAkACQAJAAkACQAJAAkACQAJAAkA"
.base64 "CQAJAAkA"
.size rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL, . - rattle_vg_mldsa__VG_MLDSA_BOUNDED_TBL
.p2align 6
.type rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL, @object
rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL:
.base64 "gICAgICAgICAgICAgICAgAABgICAgICAgICAgICAgIACA4CAgICAgICAgICAgICAAAECA4CAgICAgICAgICAgAQFgICAgICAgICAgICAgIAAAQQFgICAgICA"
.base64 "gICAgICAAgMEBYCAgICAgICAgICAgAABAgMEBYCAgICAgICAgIAGB4CAgICAgICAgICAgICAAAEGB4CAgICAgICAgICAgAIDBgeAgICAgICAgICAgIAAAQID"
.base64 "BgeAgICAgICAgICABAUGB4CAgICAgICAgICAgAABBAUGB4CAgICAgICAgIACAwQFBgeAgICAgICAgICAAAECAwQFBgeAgICAgICAgAgJgICAgICAgICAgICA"
.base64 "gIAAAQgJgICAgICAgICAgICAAgMICYCAgICAgICAgICAgAABAgMICYCAgICAgICAgIAEBQgJgICAgICAgICAgICAAAEEBQgJgICAgICAgICAgAIDBAUICYCA"
.base64 "gICAgICAgIAAAQIDBAUICYCAgICAgICABgcICYCAgICAgICAgICAgAABBgcICYCAgICAgICAgIACAwYHCAmAgICAgICAgICAAAECAwYHCAmAgICAgICAgAQF"
.base64 "BgcICYCAgICAgICAgIAAAQQFBgcICYCAgICAgICAAgMEBQYHCAmAgICAgICAgAABAgMEBQYHCAmAgICAgIAKC4CAgICAgICAgICAgICAAAEKC4CAgICAgICA"
.base64 "gICAgAIDCguAgICAgICAgICAgIAAAQIDCguAgICAgICAgICABAUKC4CAgICAgICAgICAgAABBAUKC4CAgICAgICAgIACAwQFCguAgICAgICAgICAAAECAwQF"
.base64 "CguAgICAgICAgAYHCguAgICAgICAgICAgIAAAQYHCguAgICAgICAgICAAgMGBwoLgICAgICAgICAgAABAgMGBwoLgICAgICAgIAEBQYHCguAgICAgICAgICA"
.base64 "AAEEBQYHCguAgICAgICAgAIDBAUGBwoLgICAgICAgIAAAQIDBAUGBwoLgICAgICACAkKC4CAgICAgICAgICAgAABCAkKC4CAgICAgICAgIACAwgJCguAgICA"
.base64 "gICAgICAAAECAwgJCguAgICAgICAgAQFCAkKC4CAgICAgICAgIAAAQQFCAkKC4CAgICAgICAAgMEBQgJCguAgICAgICAgAABAgMEBQgJCguAgICAgIAGBwgJ"
.base64 "CguAgICAgICAgICAAAEGBwgJCguAgICAgICAgAIDBgcICQoLgICAgICAgIAAAQIDBgcICQoLgICAgICABAUGBwgJCguAgICAgICAgAABBAUGBwgJCguAgICA"
.base64 "gIACAwQFBgcICQoLgICAgICAAAECAwQFBgcICQoLgICAgAwNgICAgICAgICAgICAgIAAAQwNgICAgICAgICAgICAAgMMDYCAgICAgICAgICAgAABAgMMDYCA"
.base64 "gICAgICAgIAEBQwNgICAgICAgICAgICAAAEEBQwNgICAgICAgICAgAIDBAUMDYCAgICAgICAgIAAAQIDBAUMDYCAgICAgICABgcMDYCAgICAgICAgICAgAAB"
.base64 "BgcMDYCAgICAgICAgIACAwYHDA2AgICAgICAgICAAAECAwYHDA2AgICAgICAgAQFBgcMDYCAgICAgICAgIAAAQQFBgcMDYCAgICAgICAAgMEBQYHDA2AgICA"
.base64 "gICAgAABAgMEBQYHDA2AgICAgIAICQwNgICAgICAgICAgICAAAEICQwNgICAgICAgICAgAIDCAkMDYCAgICAgICAgIAAAQIDCAkMDYCAgICAgICABAUICQwN"
.base64 "gICAgICAgICAgAABBAUICQwNgICAgICAgIACAwQFCAkMDYCAgICAgICAAAECAwQFCAkMDYCAgICAgAYHCAkMDYCAgICAgICAgIAAAQYHCAkMDYCAgICAgICA"
.base64 "AgMGBwgJDA2AgICAgICAgAABAgMGBwgJDA2AgICAgIAEBQYHCAkMDYCAgICAgICAAAEEBQYHCAkMDYCAgICAgAIDBAUGBwgJDA2AgICAgIAAAQIDBAUGBwgJ"
.base64 "DA2AgICACgsMDYCAgICAgICAgICAgAABCgsMDYCAgICAgICAgIACAwoLDA2AgICAgICAgICAAAECAwoLDA2AgICAgICAgAQFCgsMDYCAgICAgICAgIAAAQQF"
.base64 "CgsMDYCAgICAgICAAgMEBQoLDA2AgICAgICAgAABAgMEBQoLDA2AgICAgIAGBwoLDA2AgICAgICAgICAAAEGBwoLDA2AgICAgICAgAIDBgcKCwwNgICAgICA"
.base64 "gIAAAQIDBgcKCwwNgICAgICABAUGBwoLDA2AgICAgICAgAABBAUGBwoLDA2AgICAgIACAwQFBgcKCwwNgICAgICAAAECAwQFBgcKCwwNgICAgAgJCgsMDYCA"
.base64 "gICAgICAgIAAAQgJCgsMDYCAgICAgICAAgMICQoLDA2AgICAgICAgAABAgMICQoLDA2AgICAgIAEBQgJCgsMDYCAgICAgICAAAEEBQgJCgsMDYCAgICAgAID"
.base64 "BAUICQoLDA2AgICAgIAAAQIDBAUICQoLDA2AgICABgcICQoLDA2AgICAgICAgAABBgcICQoLDA2AgICAgIACAwYHCAkKCwwNgICAgICAAAECAwYHCAkKCwwN"
.base64 "gICAgAQFBgcICQoLDA2AgICAgIAAAQQFBgcICQoLDA2AgICAAgMEBQYHCAkKCwwNgICAgAABAgMEBQYHCAkKCwwNgIAOD4CAgICAgICAgICAgICAAAEOD4CA"
.base64 "gICAgICAgICAgAIDDg+AgICAgICAgICAgIAAAQIDDg+AgICAgICAgICABAUOD4CAgICAgICAgICAgAABBAUOD4CAgICAgICAgIACAwQFDg+AgICAgICAgICA"
.base64 "AAECAwQFDg+AgICAgICAgAYHDg+AgICAgICAgICAgIAAAQYHDg+AgICAgICAgICAAgMGBw4PgICAgICAgICAgAABAgMGBw4PgICAgICAgIAEBQYHDg+AgICA"
.base64 "gICAgICAAAEEBQYHDg+AgICAgICAgAIDBAUGBw4PgICAgICAgIAAAQIDBAUGBw4PgICAgICACAkOD4CAgICAgICAgICAgAABCAkOD4CAgICAgICAgIACAwgJ"
.base64 "Dg+AgICAgICAgICAAAECAwgJDg+AgICAgICAgAQFCAkOD4CAgICAgICAgIAAAQQFCAkOD4CAgICAgICAAgMEBQgJDg+AgICAgICAgAABAgMEBQgJDg+AgICA"
.base64 "gIAGBwgJDg+AgICAgICAgICAAAEGBwgJDg+AgICAgICAgAIDBgcICQ4PgICAgICAgIAAAQIDBgcICQ4PgICAgICABAUGBwgJDg+AgICAgICAgAABBAUGBwgJ"
.base64 "Dg+AgICAgIACAwQFBgcICQ4PgICAgICAAAECAwQFBgcICQ4PgICAgAoLDg+AgICAgICAgICAgIAAAQoLDg+AgICAgICAgICAAgMKCw4PgICAgICAgICAgAAB"
.base64 "AgMKCw4PgICAgICAgIAEBQoLDg+AgICAgICAgICAAAEEBQoLDg+AgICAgICAgAIDBAUKCw4PgICAgICAgIAAAQIDBAUKCw4PgICAgICABgcKCw4PgICAgICA"
.base64 "gICAgAABBgcKCw4PgICAgICAgIACAwYHCgsOD4CAgICAgICAAAECAwYHCgsOD4CAgICAgAQFBgcKCw4PgICAgICAgIAAAQQFBgcKCw4PgICAgICAAgMEBQYH"
.base64 "CgsOD4CAgICAgAABAgMEBQYHCgsOD4CAgIAICQoLDg+AgICAgICAgICAAAEICQoLDg+AgICAgICAgAIDCAkKCw4PgICAgICAgIAAAQIDCAkKCw4PgICAgICA"
.base64 "BAUICQoLDg+AgICAgICAgAABBAUICQoLDg+AgICAgIACAwQFCAkKCw4PgICAgICAAAECAwQFCAkKCw4PgICAgAYHCAkKCw4PgICAgICAgIAAAQYHCAkKCw4P"
.base64 "gICAgICAAgMGBwgJCgsOD4CAgICAgAABAgMGBwgJCgsOD4CAgIAEBQYHCAkKCw4PgICAgICAAAEEBQYHCAkKCw4PgICAgAIDBAUGBwgJCgsOD4CAgIAAAQID"
.base64 "BAUGBwgJCgsOD4CADA0OD4CAgICAgICAgICAgAABDA0OD4CAgICAgICAgIACAwwNDg+AgICAgICAgICAAAECAwwNDg+AgICAgICAgAQFDA0OD4CAgICAgICA"
.base64 "gIAAAQQFDA0OD4CAgICAgICAAgMEBQwNDg+AgICAgICAgAABAgMEBQwNDg+AgICAgIAGBwwNDg+AgICAgICAgICAAAEGBwwNDg+AgICAgICAgAIDBgcMDQ4P"
.base64 "gICAgICAgIAAAQIDBgcMDQ4PgICAgICABAUGBwwNDg+AgICAgICAgAABBAUGBwwNDg+AgICAgIACAwQFBgcMDQ4PgICAgICAAAECAwQFBgcMDQ4PgICAgAgJ"
.base64 "DA0OD4CAgICAgICAgIAAAQgJDA0OD4CAgICAgICAAgMICQwNDg+AgICAgICAgAABAgMICQwNDg+AgICAgIAEBQgJDA0OD4CAgICAgICAAAEEBQgJDA0OD4CA"
.base64 "gICAgAIDBAUICQwNDg+AgICAgIAAAQIDBAUICQwNDg+AgICABgcICQwNDg+AgICAgICAgAABBgcICQwNDg+AgICAgIACAwYHCAkMDQ4PgICAgICAAAECAwYH"
.base64 "CAkMDQ4PgICAgAQFBgcICQwNDg+AgICAgIAAAQQFBgcICQwNDg+AgICAAgMEBQYHCAkMDQ4PgICAgAABAgMEBQYHCAkMDQ4PgIAKCwwNDg+AgICAgICAgICA"
.base64 "AAEKCwwNDg+AgICAgICAgAIDCgsMDQ4PgICAgICAgIAAAQIDCgsMDQ4PgICAgICABAUKCwwNDg+AgICAgICAgAABBAUKCwwNDg+AgICAgIACAwQFCgsMDQ4P"
.base64 "gICAgICAAAECAwQFCgsMDQ4PgICAgAYHCgsMDQ4PgICAgICAgIAAAQYHCgsMDQ4PgICAgICAAgMGBwoLDA0OD4CAgICAgAABAgMGBwoLDA0OD4CAgIAEBQYH"
.base64 "CgsMDQ4PgICAgICAAAEEBQYHCgsMDQ4PgICAgAIDBAUGBwoLDA0OD4CAgIAAAQIDBAUGBwoLDA0OD4CACAkKCwwNDg+AgICAgICAgAABCAkKCwwNDg+AgICA"
.base64 "gIACAwgJCgsMDQ4PgICAgICAAAECAwgJCgsMDQ4PgICAgAQFCAkKCwwNDg+AgICAgIAAAQQFCAkKCwwNDg+AgICAAgMEBQgJCgsMDQ4PgICAgAABAgMEBQgJ"
.base64 "CgsMDQ4PgIAGBwgJCgsMDQ4PgICAgICAAAEGBwgJCgsMDQ4PgICAgAIDBgcICQoLDA0OD4CAgIAAAQIDBgcICQoLDA0OD4CABAUGBwgJCgsMDQ4PgICAgAAB"
.base64 "BAUGBwgJCgsMDQ4PgIACAwQFBgcICQoLDA0OD4CAAAECAwQFBgcICQoLDA0ODwABAQIDBAQFBgcHCAkKCgsEBQUGBwgICQoLCwwNDg4P/w//D/8P/w//D/8P"
.base64 "/w//D/8P/w//D/8P/w//D/8P/w8BDQENAQ0BDQENAQ0BDQENAQ0BDQENAQ0BDQENAQ0BDQAAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAIAAAAAAAAAAQAAAAAA"
.base64 "AAACAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAABAAAAAAAAAAIAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAA"
.base64 "AQAAAAAAAAACAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAACAAAAAAAAAAMAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQA"
.base64 "AAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAABAAAAAAAAAAIAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAA"
.base64 "AAAAAAQAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAMAAAAAAAAABAAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAIAAAAAAAAAAwAAAAAA"
.base64 "AAADAAAAAAAAAAQAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAA"
.base64 "BQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAAAQAAAAAAAAACAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAACAAAAAAAAAAMAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAIA"
.base64 "AAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAACAAAAAAAAAAMAAAAAAAAAAwAAAAAAAAAEAAAA"
.base64 "AAAAAAMAAAAAAAAABAAAAAAAAAAEAAAAAAAAAAUAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAEAAAAAAAAAAUAAAAAAAAABQAAAAAA"
.base64 "AAAGAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAADAAAAAAAAAAQAAAAAAAAA"
.base64 "BAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAEAAAAAAAAAAUA"
.base64 "AAAAAAAABQAAAAAAAAAGAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABQAAAAAAAAAGAAAAAAAAAAYAAAAAAAAABwAAAAAAAAABAAAA"
.base64 "AAAAAAIAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAMAAAAAAAAABAAAAAAA"
.base64 "AAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAA"
.base64 "BQAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAAAgAAAAAAAAADAAAAAAAAAAMA"
.base64 "AAAAAAAABAAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAMAAAAAAAAABAAAAAAAAAAEAAAAAAAAAAUAAAAAAAAABAAAAAAAAAAFAAAA"
.base64 "AAAAAAUAAAAAAAAABgAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABAAAAAAA"
.base64 "AAAFAAAAAAAAAAUAAAAAAAAABgAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABgAAAAAAAAAHAAAAAAAAAAIAAAAAAAAAAwAAAAAAAAADAAAAAAAAAAQAAAAAAAAA"
.base64 "AwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAAAAAAAAYA"
.base64 "AAAAAAAAAwAAAAAAAAAEAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAEAAAAAAAAAAUAAAAAAAAABQAAAAAAAAAGAAAAAAAAAAQAAAAAAAAABQAAAAAAAAAFAAAA"
.base64 "AAAAAAYAAAAAAAAABQAAAAAAAAAGAAAAAAAAAAYAAAAAAAAABwAAAAAAAAADAAAAAAAAAAQAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAQAAAAAAAAABQAAAAAA"
.base64 "AAAFAAAAAAAAAAYAAAAAAAAABAAAAAAAAAAFAAAAAAAAAAUAAAAAAAAABgAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABgAAAAAAAAAHAAAAAAAAAAQAAAAAAAAA"
.base64 "BQAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABQAAAAAAAAAGAAAAAAAAAAYAAAAAAAAABwAAAAAAAAAFAAAAAAAAAAYAAAAAAAAABgAAAAAAAAAHAAAAAAAAAAYA"
.base64 "AAAAAAAABwAAAAAAAAAHAAAAAAAAAAgAAAAAAAAAAAABAAIAAwAEAAUAAAAAAAYABwAIAAkACgALAAAAAAAMAA0ADgAPABAAEQAAAAAAEgATABQAFQAWABcA"
.base64 "AAAAAAAABAAAAAQAAAAEAAAABAAAAAQAAAAEAAAABAAAAAQA"
.size rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL, . - rattle_vg_mldsa__VG_MLKEM_SAMPLE_TBL
.p2align 6
.type rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL, @object
rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL:
.base64 "AAECgAABAoAAAQKAAQIDgAECA4ABAgOAAgMEgAIDBIAAAAAAAwAAAAYAAAABAAAABAAAAAcAAAACAAAABQAAAAABAoAAAQKAAQIDgAECA4ACAwSAAgMEgAME"
.base64 "BYADBAWAAAAAAAQAAAAAAAAABAAAAAAAAAAEAAAAAAAAAAQAAAAAAQKAAQIDgAIDBIADBAWAAwQFgAQFBoAFBgeABgcIgAAAAAACAAAABAAAAAYAAAAAAAAA"
.base64 "AgAAAAQAAAAGAAAAAAECgAECA4ADBAWABAUGgAECA4ADBAWABAUGgAYHCIAAAAAABQAAAAIAAAAHAAAABAAAAAEAAAAGAAAAAwAAAAABAoACAwSABAUGgAYH"
.base64 "CIAHCAmACQoLgAsMDYANDg+AAAAAAAIAAAAEAAAABgAAAAAAAAACAAAABAAAAAYAAAAAAQKAAgMEgAUGB4AHCAmABgcIgAgJCoALDA2ADQ4PgAAAAAAEAAAA"
.base64 "AAAAAAQAAAAAAAAABAAAAAAAAAAEAAAA"
.size rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL, . - rattle_vg_mldsa__VG_MLDSA_UNPACK_TBL
.p2align 6
.type rattle_vg_mldsa__VG_MLDSA_W1_TBL, @object
rattle_vg_mldsa__VG_MLDSA_W1_TBL:
.base64 "AAECCAkKBAUGDA0O/////wABAggJCgQFBgwNDv////8AAAAAAQAAAAIAAAAEAAAABQAAAAYAAAAAAAAAAAAAAA=="
.size rattle_vg_mldsa__VG_MLDSA_W1_TBL, . - rattle_vg_mldsa__VG_MLDSA_W1_TBL

.section .note.GNU-stack,"",@progbits
