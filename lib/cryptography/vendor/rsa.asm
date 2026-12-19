# Generated from verified-garbage-asm-x86_64-0.1.1 by vendor/import_groups.py. See vendor/LICENSE.
.intel_syntax noprefix
.text

# src/rsa.rs  vg_rsa_public_precompute
.p2align 6
.globl vg_rsa_public_precompute
.hidden vg_rsa_public_precompute
.type vg_rsa_public_precompute, @function
vg_rsa_public_precompute:
.base64 "SYkYSYloCE2JYBBNiWgYTYlwIE2JeChJibiAAAAASYmQiAAAAEmJiJAAAABMiccPtgJIg/gBSBntD7ZECv9Ig+ABSIP4AUgZ9kgJ9UiJzkiD7kBIwc44D7YC"
.base64 "SAHGSIH+gAAAAEgZ9kgJ9UiF7Q=="
jne 20f
.base64 "SIuPkAAAAEmJzEmDxAdJwewDTIlnMEyJ4EiDwAJIAcBIAcBIAcBIifpIgcIAAQAASIlXQEgBwkiJV0hIAcJIiVdQSAHCSIlXWEgBwkiJV2BIAcJIiVdoSAHC"
.base64 "SIlXcEgBwkiJV3hIAcJIi7eIAAAASItfQEiJyEiD4AdIg/gA"
je 22f
.base64 "McBIicpJifY="
24:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 25f
jmp 26f
25:
.base64 "SInVSMHtA0iJBOsxwA=="
26:
.base64 "SIXS"
jne 24b
jmp 23f
22:
.base64 "SYn2SQHOMdI="
27:
.base64 "SYPuCEmLBkgPyEiJBBNIg8IISDnK"
jne 27b
23:
.base64 "SYnaTItnMEiLG0iJ2UiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4C"
.base64 "AAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFFMf9JKc9MiX84S4tE4vhIweg/SIPwAUyJ4UiD4QNICcg="
je 28f
.base64 "S4tE4vi6AQAAALlAAAAASIP4AQ=="
je 210f
211:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 211b
210:
.base64 "SImP0AAAAEyJ4UiD6QFMi0dgMcBFMfY="
212:
.base64 "S4kE8EmDxgFNOeY="
jne 212b
.base64 "S4kE4EuJROAISYkUyEiLj9AAAABIA08wSImP0AAAAA=="
213:
.base64 "SItfYEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
214:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 214b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
215:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 215b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
216:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 216b
.base64 "SIuP0AAAAEiD6QFIiY/QAAAA"
jne 213b
.base64 "uAYAAABIiYfQAAAA"
217:
.base64 "ugQAAAC5BAAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiD6AFIiYfQAAAA"
jne 217b
jmp 29f
28:
.base64 "SItfYEyLV0BMi2cwTItHWDHtRTH2"
218:
.base64 "McBIAe1LGwTySBntSokE80mDxgFNOeY="
jne 218b
.base64 "S4t04vhIifJIg/L/SMfA/////zHJQb1AAAAA"
219:
.base64 "SAHASBHSTRnbSYnWSSn2TRn/SYP3/00J302F/0kPRdZIAclMKflJg+0B"
jne 219b
.base64 "SYkISItPMEjB6QJIiY/QAAAA"
220:
.base64 "SItfYEyLV0BMi0dQTItnMEiLb1hLi3Ti+EqLVOP4SotE4/BJifFJKdFJg/kBTRnJTYnLSYPz/0wh2kmJxkmJ1UiLRQBJ9+VMAfBMEepIidFIg8EBSYnFSInI"
.base64 "SPfmSSnGTTn1TRn/TAH5SSH3TQH+SYn3SYPvAU0590iD0QBMCclLi0Ti8Ej34UmJwUmJ00uLROL4SPfhTAHYSIPSAE6LbOPoTSnNTot04/BJGcZOi3zj+EkZ"
.base64 "102J+00B200Z20wB2UuLROLwTCHYS4tU4vhMIdpJAcVJEdZJg9cATYn7TQHbTRnbTAHZS4tE4vBMIdhLi1Ti+Ewh2kkBxUkR1kmD1wBJiwJI9+FJidEx0kgp"
.base64 "wkmJEEgZ7UG+AQAAAA=="
221:
.base64 "S4sE8kj34UwByEiD0gBJidFKi1Tz+EgB7UgZwkgZ7UuJFPBJg8YBTTnm"
jne 221b
.base64 "SotU4/hIAe1MGcpLiRTgS4sE4EgBwE0Z2zHtRTH2"
222:
.base64 "S4sE8kwh2EgB7UsTBPBIGe1LiQTwSYPGAU055g=="
jne 222b
.base64 "S4sE4EgB7UiD0ABLiQTgTInGRTH2"
223:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 223b
.base64 "SIuP0AAAAEiD6QFIiY/QAAAA"
jne 220b
.base64 "uAIAAABIiYfQAAAA"
224:
.base64 "ugQAAAC5BAAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiD6AFIiYfQAAAA"
jne 224b
29:
.base64 "TItnMEiLd0BIi5+AAAAARTH2"
225:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 225b
.base64 "TIngSAHASAHASAHASAHDSIt3YEUx9g=="
226:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 226b
.base64 "uAEAAABIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
jmp 21f
20:
.base64 "SIu3gAAAAEiLj5AAAABIg8EHSMHpA0gByUgByUgByUgByTHA"
227:
.base64 "iAZIg8YBSIPpAQ=="
jne 227b
.base64 "SIsfSItvCEyLZxBMi28YTIt3IEyLfyg="
21:
.base64 "Zg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJAiJ"
.base64 "wDHJMdIx9jH/RTHARTHJRTHSww=="
.size vg_rsa_public_precompute, . - vg_rsa_public_precompute

# src/rsa.rs  vg_rsa_private_precompute
.p2align 6
.globl vg_rsa_private_precompute
.hidden vg_rsa_private_precompute
.type vg_rsa_private_precompute, @function
vg_rsa_private_precompute:
.base64 "TItcJBhMi1QkCEiLRCQQSYkbSYlrCE2JYxBNiWsYTYlzIE2JeyhJibuAAAAASYmTiAAAAEmJi5AAAABJibuoAAAATYmDmAAAAE2Ji6AAAABNiYPIAAAASYm7"
.base64 "4AAAAE2Jk7gAAABNiZPYAAAASYmDwAAAAEyJ30iJ8UgByUgByUgByUiLt4AAAAAxwA=="
20:
.base64 "iAZIg8YBSIPpAQ=="
jne 20b
.base64 "SIuXiAAAAEiLj5AAAAAPtgJIg/gBSBntD7ZECv9Ig+ABSIP4AUgZ9kgJ9UiJzkiD7kBIwc44D7YCSAHGSIH+gAAAAEgZ9kgJ9UiF7Q=="
jne 21f
.base64 "SIuPkAAAAEmJzEmDxAdJwewDTIlnMEyJ4EiDwAJIAcBIAcBIAcBIifpIgcIAAQAASIlXQEgBwkiJV0hIAcJIiVdQSAHCSIlXWEgBwkiJV2BIAcJIiVdoSAHC"
.base64 "SIlXcEgBwkiJV3hIAcJIi7eIAAAASItfQDHASInKSYn2"
23:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 24f
jmp 25f
24:
.base64 "SInVSMHtA0iJBOsxwA=="
25:
.base64 "SIXS"
jne 23b
.base64 "SIu3qAAAAEiLj5AAAABIi19IMcBIicpJifY="
26:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 27f
jmp 28f
27:
.base64 "SInVSMHtA0iJBOsxwA=="
28:
.base64 "SIXS"
jne 26b
.base64 "TItnMEiLX0hMi1dAMe1FMfY="
29:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 29b
.base64 "SImvsAAAAEmLGkiJ2UiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4C"
.base64 "AAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFFMf9JKc9MiX84ugEAAAAxyUyLR3gxwEUx9g=="
210:
.base64 "S4kE8EmDxgFNOeY="
jne 210b
.base64 "S4kE4EuJROAISYkUyEuLROL4SMHoP0iD8AFMieFIg+EDSAnI"
je 211f
.base64 "S4tE4vi6AQAAALlAAAAASIP4AQ=="
je 213f
214:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 214b
213:
.base64 "SImP0AAAAEyJ4UiD6QFMi0dgMcBFMfY="
215:
.base64 "S4kE8EmDxgFNOeY="
jne 215b
.base64 "S4kE4EuJROAISYkUyEiLj9AAAABIA08wSImP0AAAAA=="
216:
.base64 "SItfYEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
217:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 217b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
218:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 218b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
219:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 219b
.base64 "SIuP0AAAAEiD6QFIiY/QAAAA"
jne 216b
.base64 "uAYAAABIiYfQAAAA"
220:
.base64 "ugQAAAC5BAAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiD6AFIiYfQAAAA"
jne 220b
jmp 212f
211:
.base64 "SItfYEyLV0BMi2cwTItHWDHtRTH2"
221:
.base64 "McBIAe1LGwTySBntSokE80mDxgFNOeY="
jne 221b
.base64 "S4t04vhIifJIg/L/SMfA/////zHJQb1AAAAA"
222:
.base64 "SAHASBHSTRnbSYnWSSn2TRn/SYP3/00J302F/0kPRdZIAclMKflJg+0B"
jne 222b
.base64 "SYkISItPMEjB6QJIiY/QAAAA"
223:
.base64 "SItfYEyLV0BMi0dQTItnMEiLb1hLi3Ti+EqLVOP4SotE4/BJifFJKdFJg/kBTRnJTYnLSYPz/0wh2kmJxkmJ1UiLRQBJ9+VMAfBMEepIidFIg8EBSYnFSInI"
.base64 "SPfmSSnGTTn1TRn/TAH5SSH3TQH+SYn3SYPvAU0590iD0QBMCclLi0Ti8Ej34UmJwUmJ00uLROL4SPfhTAHYSIPSAE6LbOPoTSnNTot04/BJGcZOi3zj+EkZ"
.base64 "102J+00B200Z20wB2UuLROLwTCHYS4tU4vhMIdpJAcVJEdZJg9cATYn7TQHbTRnbTAHZS4tE4vBMIdhLi1Ti+Ewh2kkBxUkR1kmD1wBJiwJI9+FJidEx0kgp"
.base64 "wkmJEEgZ7UG+AQAAAA=="
224:
.base64 "S4sE8kj34UwByEiD0gBJidFKi1Tz+EgB7UgZwkgZ7UuJFPBJg8YBTTnm"
jne 224b
.base64 "SotU4/hIAe1MGcpLiRTgS4sE4EgBwE0Z2zHtRTH2"
225:
.base64 "S4sE8kwh2EgB7UsTBPBIGe1LiQTwSYPGAU055g=="
jne 225b
.base64 "S4sE4EgB7UiD0ABLiQTgTInGRTH2"
226:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 226b
.base64 "SIuP0AAAAEiD6QFIiY/QAAAA"
jne 223b
.base64 "uAIAAABIiYfQAAAA"
227:
.base64 "ugQAAAC5BAAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiD6AFIiYfQAAAA"
jne 227b
212:
.base64 "ugUAAAC5AQAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIn6SItCeEiLUjBIg8ICSAHSSAHSSAHSSAHQSImH6AAAAEyLp6AAAABJg8QHScHsA0mD/AI="
jb 228f
jmp 229f
228:
.base64 "QbwCAAAA"
229:
.base64 "SIn+SInHSIm3gAAAAEyJZzBMieBIg8ACSAHASAHASAHASIn6SIHCAAEAAEiJV0BIAcJIiVdISAHCSIlXUEgBwkiJV1hIAcJIiVdgSAHCSIlXaEgBwkiJV3BI"
.base64 "AcJIiVd4SAHCSIn3SIuX6AAAAEiLQnhIi1IwSIPCAkgB0kgB0kgB0kgB0EgB0kgB0kgB0kgB0kgB0kgB0EiJh/AAAABMi6fAAAAASYPEB0nB7ANJg/wC"
jb 230f
jmp 231f
230:
.base64 "QbwCAAAA"
231:
.base64 "SIn+SInHSIm3gAAAAEyJZzBMieBIg8ACSAHASAHASAHASIn6SIHCAAEAAEiJV0BIAcJIiVdISAHCSIlXUEgBwkiJV1hIAcJIiVdgSAHCSIlXaEgBwkiJV3BI"
.base64 "AcJIiVd4SAHCSIn3SIu/6AAAAEyLR0BMi2cwMcBFMfY="
232:
.base64 "S4kE8EmDxgFNOeY="
jne 232b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsJgAAABIi4igAAAASItfQDHASInKSYn2"
233:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 234f
jmp 235f
234:
.base64 "SInVSMHtA0iJBOsxwA=="
235:
.base64 "SIXS"
jne 233b
.base64 "TItHSEyLZzAxwEUx9g=="
236:
.base64 "S4kE8EmDxgFNOeY="
jne 236b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsOAAAABIi4igAAAASItfSDHASInKSYn2"
237:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 238f
jmp 239f
238:
.base64 "SInVSMHtA0iJBOsxwA=="
239:
.base64 "SIXS"
jne 237b
.base64 "SIu/gAAAAEiLv/AAAABMi0dATItnMDHARTH2"
240:
.base64 "S4kE8EmDxgFNOeY="
jne 240b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsLgAAABIi4jAAAAASItfQDHASInKSYn2"
241:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 242f
jmp 243f
242:
.base64 "SInVSMHtA0iJBOsxwA=="
243:
.base64 "SIXS"
jne 241b
.base64 "SIu/gAAAAEyLR1BIi18wMcBIidlIAclIg8ECRTH2"
244:
.base64 "S4kE8EmDxgFJOc4="
jne 244b
.base64 "SIuH6AAAAEyLWEBMi1AwSIuH8AAAAEyLSEBMi2AwTItHUEUx7Q=="
245:
.base64 "S4sM6zHtRTH2"
246:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 246b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmDwAhJg8UBTTnV"
jne 245b
.base64 "TItnMEiLX1BMi1dAMe1FMfY="
247:
.base64 "SosE80szBPJICcVJg8YBTTnm"
jne 247b
.base64 "TIngSAHASAHASAHASAHDSYPEAkUx9g=="
248:
.base64 "SosE80gJxUmDxgFNOeY="
jne 248b
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAASIu/6AAAAEyLZzBIi19ITItXQDHtRTH2"
249:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 249b
.base64 "SIuHgAAAAEgjqLAAAABIiaiwAAAASIuHgAAAAEiLgLAAAABIiYfAAAAATIu/wAAAAEyLZzBIi19ARTH2"
250:
.base64 "SosE80wh+EqJBPNJg8YBTTnm"
jne 250b
.base64 "TIn4SIPw/0iD4ANICwNIiQNIicNIidlIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZI"
.base64 "icFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBRTH/SSnPTIl/OLoBAAAAMclMi0d4McBFMfY="
251:
.base64 "S4kE8EmDxgFNOeY="
jne 251b
.base64 "S4kE4EuJROAISYkUyEiLv4AAAABIi7/wAAAASIuHgAAAAEiLgLAAAABIiYfAAAAATIu/wAAAAEyLZzBIi19ARTH2"
252:
.base64 "SosE80wh+EqJBPNJg8YBTTnm"
jne 252b
.base64 "TIn4SIPw/0iD4ANICwNIiQNIicNIidlIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZI"
.base64 "icFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBRTH/SSnPTIl/OLoBAAAAMclMi0d4McBFMfY="
253:
.base64 "S4kE8EmDxgFNOeY="
jne 253b
.base64 "S4kE4EuJROAISYkUyEiLv4AAAABIi7/oAAAATItHYEyLZzAxwEUx9g=="
254:
.base64 "S4kE8EmDxgFNOeY="
jne 254b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUGBIiZe4AAAASItQMEiJl7AAAAA="
255:
.base64 "TItHSEyLZzAxwEUx9g=="
256:
.base64 "S4kE8EmDxgFNOeY="
jne 256b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 257f
.base64 "TItnMA=="
257:
.base64 "SIu3uAAAAEiLX0hFMfY="
258:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 258b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
259:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 259b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
260:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 260b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
261:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 261b
.base64 "SIuHsAAAAEiFwA=="
jne 255b
.base64 "TItnMEiLd2BIi19wRTH2"
262:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 262b
.base64 "SItHMEyLp4AAAABNi2QkMDHJ"
263:
.base64 "SAHBTDnh"
jb 263b
.base64 "SAHJSAHJSAHJSAHJSAHJSAHJSAHASAHASAHASAHASAHASAHASAHASAHBTIungAAAAE2LZCQwTQHkTQHkTQHkTQHkTQHkTQHkTQHkSImP+AAAAEw54Q=="
jb 264f
jmp 265f
264:
266:
.base64 "ugYAAAC5BgAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "TIungAAAAE2LZCQwTQHkTQHkTQHkTQHkTQHkTQHkTQHkSItPMEgByUgByUgByUgByUgByUgByUgDj/gAAABIiY/4AAAATDnh"
jb 266b
265:
.base64 "SIuP+AAAAEyLp4AAAABNi2QkME0B5E0B5E0B5E0B5E0B5E0B5E0B5Ewp4Q=="
je 267f
.base64 "SImPsAAAAA=="
268:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
269:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 269b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
270:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 270b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
271:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 271b
.base64 "SIuPsAAAAEiD6QFIiY+wAAAA"
jne 268b
267:
.base64 "SIu/gAAAAEiLv/AAAABMi0dgTItnMDHARTH2"
272:
.base64 "S4kE8EmDxgFNOeY="
jne 272b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUGBIiZe4AAAASItQMEiJl7AAAAA="
273:
.base64 "TItHSEyLZzAxwEUx9g=="
274:
.base64 "S4kE8EmDxgFNOeY="
jne 274b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 275f
.base64 "TItnMA=="
275:
.base64 "SIu3uAAAAEiLX0hFMfY="
276:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 276b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
277:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 277b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
278:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 278b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
279:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 279b
.base64 "SIuHsAAAAEiFwA=="
jne 273b
.base64 "TItnMEiLd2BIi19wRTH2"
280:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 280b
.base64 "SItHMEyLp4AAAABNi2QkMDHJ"
281:
.base64 "SAHBTDnh"
jb 281b
.base64 "SAHJSAHJSAHJSAHJSAHJSAHJSAHASAHASAHASAHASAHASAHASAHASAHBTIungAAAAE2LZCQwTQHkTQHkTQHkTQHkTQHkTQHkTQHkSImP+AAAAEw54Q=="
jb 282f
jmp 283f
282:
284:
.base64 "ugYAAAC5BgAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "TIungAAAAE2LZCQwTQHkTQHkTQHkTQHkTQHkTQHkTQHkSItPMEgByUgByUgByUgByUgByUgByUgDj/gAAABIiY/4AAAATDnh"
jb 284b
283:
.base64 "SIuP+AAAAEyLp4AAAABNi2QkME0B5E0B5E0B5E0B5E0B5E0B5E0B5Ewp4Q=="
je 285f
.base64 "SImPsAAAAA=="
286:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
287:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 287b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
288:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 288b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
289:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 289b
.base64 "SIuPsAAAAEiD6QFIiY+wAAAA"
jne 286b
285:
.base64 "SIu/gAAAAEiLn4AAAABMi7+wAAAATItnMEiLd0BFMfY="
290:
.base64 "SosE9kwh+EqJBPNJg8YBTTnm"
jne 290b
.base64 "TIngSAHASAHASAHASAHDTItnMEiLd2BFMfY="
291:
.base64 "SosE9kwh+EqJBPNJg8YBTTnm"
jne 291b
.base64 "TIngSAHASAHASAHASAHDSIu/6AAAAEyLZzBIi3dwRTH2"
292:
.base64 "SosE9kwh+EqJBPNJg8YBTTnm"
jne 292b
.base64 "TIngSAHASAHASAHASAHDSIu/gAAAAEiLv/AAAABMi2cwSIt3cEUx9g=="
293:
.base64 "SosE9kwh+EqJBPNJg8YBTTnm"
jne 293b
.base64 "TIngSAHASAHASAHASAHDSIu/gAAAAEiLh7AAAABIg+ABSIsfSItvCEyLZxBMi28YTIt3IEyLfyg="
jmp 22f
21:
.base64 "SIu3gAAAAEiLj5AAAAAxwA=="
294:
.base64 "iAZIg8YBSIPpAQ=="
jne 294b
.base64 "SIsfSItvCEyLZxBMi28YTIt3IEyLfyg="
22:
.base64 "Zg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJAiJ"
.base64 "wDHJMdIx9jH/RTHARTHJRTHSww=="
.size vg_rsa_private_precompute, . - vg_rsa_private_precompute

# src/rsa.rs  vg_rsa_check_key
.p2align 6
.globl vg_rsa_check_key
.hidden vg_rsa_check_key
.type vg_rsa_check_key, @function
vg_rsa_check_key:
.base64 "TItcJFhJiRtJiWsITYljEE2JaxhNiXMgTYl7KEmJu4gAAABJibOQAAAASYmTmAAAAEmJi6AAAABNiYOAAAAATYmLqAAAAEiLRCQISYmDuAAAAEiLRCQQSYmD"
.base64 "wAAAAEiLRCQYSYmDyAAAAEiLRCQgSYmD0AAAAEiLRCQoSYmD2AAAAEiLRCQ4SYmD+AAAAEiLRCRISYmD6AAAAEyJ30mJ0EmJyUUx20Ux0g=="
20:
.base64 "ScHLOEMPtgQQSQHDTInYSMHoIUiD+AFIGcBJIcNIg/D/SMHoHkkJw0mDwgFNOco="
jne 20b
.base64 "TInYSMHoIU2J2kmD4gFJg/IBTAnQSYP7A00Z0kwJ0EiFwA=="
jne 21f
.base64 "TImf8AAAAEiLl4gAAABIi4+QAAAAD7YCSIP4AUgZ7Q+2RAr/SIPgAUiD+AFIGfZICfVIic5Ig+5ASMHOOA+2AkgBxkiB/oAAAABIGfZICfVIhe0="
jne 23f
.base64 "SIuPkAAAAEmJzEmDxAdJwewDTIlnMEyJ4EiDwAJIAcBIAcBIAcBIifpIgcIAAQAASIlXQEgBwkiJV0hIAcJIiVdQSAHCSIlXWEgBwkiJV2BIAcJIiVdoSAHC"
.base64 "SIlXcEgBwkiJV3hIAcJIi7eIAAAASItfQA=="
call rattle_vg_rsa__vg_rsa_load_be
.base64 "ugEAAAAxyUyLR3gxwEUx9g=="
25:
.base64 "S4kE8EmDxgFNOeY="
jne 25b
.base64 "S4kE4EuJROAISYkUyEiLRzBIg8ACSAHASAHASAHASImH4AAAADHASIPoAUiJh7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3gAAAAEiLj6gAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dAMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3uAAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "SIu3yAAAAEiLj9AAAABIi19w"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItHUEiLXzAxwEiJ2UgByUiDwQJFMfY="
26:
.base64 "S4kE8EmDxgFJOc4="
jne 26b
.base64 "TItfSEyLl8AAAABJg8IHScHqA0yLT3BMi6fQAAAASYPEB0nB7ANMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_rows
.base64 "TItnMEiLX1BMi1dAMe1FMfY="
27:
.base64 "SosE80szBPJICcVJg8YBTTnm"
jne 27b
.base64 "TIngSAHASAHASAHASAHDSYPEAkUx9g=="
28:
.base64 "SosE80gJxUmDxgFNOeY="
jne 28b
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAATItnMEiLl4gAAABMieBIg+ABTInhSMHhA0gzj5AAAABICchIi4/AAAAASNHhSDOPkAAAAEgJyEiLj8AAAABIM4/QAAAA"
.base64 "SAnID7YKSMHpB0iD8QFICcg="
je 29f
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3uAAAAEiLj8AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX2Ax7UiD7QE="
call rattle_vg_rsa__vg_rsa_dec_words
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu32AAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3gAAAAEiLj6gAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_zero_arr_3
.base64 "TItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "TIunwAAAAEmDxAdJwewDTIuv0AAAAEmDxQdJwe0DSYPFAUyJ6EgBwEgBwEgBwEiLd1BIAcZIi19w"
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "SItfcEyLV2BMi0dISIt3aEyLT1A="
call rattle_vg_rsa__vg_rsa_check_reduce
.base64 "TItnMEiLX3BMi1d4Me0="
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu32AAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "TIunwAAAAEmDxAdJwewDQb0BAAAATInoSAHASAHASAHASIt3UEgBxkiLX3A="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "SItfcEyLV2BMi0dISIt3aEyLT1A="
call rattle_vg_rsa__vg_rsa_check_reduce
.base64 "TItnMEiLX3BMi1d4Me0="
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3yAAAAEiLj9AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX2Ax7UiD7QE="
call rattle_vg_rsa__vg_rsa_dec_words
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3+AAAAEiLj9AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3gAAAAEiLj6gAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_zero_arr_3
.base64 "TItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "TIun0AAAAEmDxAdJwewDTIuvwAAAAEmDxQdJwe0DSYPFAUyJ6EgBwEgBwEgBwEiLd1BIAcZIi19w"
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "SItfcEyLV2BMi0dISIt3aEyLT1A="
call rattle_vg_rsa__vg_rsa_check_reduce
.base64 "TItnMEiLX3BMi1d4Me0="
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3+AAAAEiLj9AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "TIun0AAAAEmDxAdJwewDQb0BAAAATInoSAHASAHASAHASIt3UEgBxkiLX3A="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "SItfcEyLV2BMi0dISIt3aEyLT1A="
call rattle_vg_rsa__vg_rsa_check_reduce
.base64 "TItnMEiLX3BMi1d4Me0="
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3uAAAAEiLj8AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu36AAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "SIu3yAAAAEiLj9AAAABIi19w"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItHUEiLXzAxwEiJ2UgByUiDwQJFMfY="
211:
.base64 "S4kE8EmDxgFJOc4="
jne 211b
.base64 "TItfSEyLl8AAAABJg8IHScHqA0yLT3BMi6fQAAAASYPEB0nB7ANMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_rows
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "TIunwAAAAEmDxAdJwewDTIuv0AAAAEmDxQdJwe0DTInoSAHASAHASAHASIt3UEgBxkiLX3A="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "SItfcEyLV2BMi0dISIt3aEyLT1A="
call rattle_vg_rsa__vg_rsa_check_reduce
.base64 "TItnMEiLX3BMi1d4Me0="
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
jmp 210f
29:
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3uAAAAEiLj8AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX2Ax7UiD7QE="
call rattle_vg_rsa__vg_rsa_dec_words
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu32AAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAABMi2cwTIuP4AAAAEyJzkgB9kgB9kgB/kiBxgABAABMictIAdtIAdtIAdtMActIAftIgcMAAQAA"
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_zero_arr_5
.base64 "SIu3gAAAAEiLj6gAAABIi19o"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_normalize
call rattle_vg_rsa__vg_rsa_zero_3
.base64 "TItnMEyLj+AAAABMieBJ0exMKeBIg8ABSMHgA0yJzkgB9kgB9kwBzkgB/kiBxgABAABIAcZMictIAdtMActIAftIgcMAAQAASYPsAQ=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_recip_setup
call rattle_vg_rsa__vg_rsa_recip
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAATIngSdHsTCngSIPAAUiJRRA="
call rattle_vg_rsa__vg_rsa_divide_words
.base64 "TItnMEyLj+AAAABMictIAdtMActIAftIgcMAAQAATYnKSQH6SYHCAAEAADHt"
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAATItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
.base64 "TItnMEyLj+AAAABMic5IAfZIAf5IgcYAAQAATInLSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "TItnMEyLj+AAAABMic5IAfZIAfZIAf5IgcYAAQAATInLSAHbSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_normalize
call rattle_vg_rsa__vg_rsa_zero_3
.base64 "TItnMEyLj+AAAAC4AgAAAEnR7EjB4ANMic5IAfZIAfZMAc5IAf5IgcYAAQAASAHGTInLSAHbTAHLSAH7SIHDAAEAAEmD7AE="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_recip_setup
call rattle_vg_rsa__vg_rsa_recip
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAAuAIAAABJ0exIiUUQ"
call rattle_vg_rsa__vg_rsa_divide_words
.base64 "TItnMEyLj+AAAABMictIAdtMActIAftIgcMAAQAATYnKTQHSTQHKTQHSTQHKSQH6SYHCAAEAADHt"
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3yAAAAEiLj9AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX2Ax7UiD7QE="
call rattle_vg_rsa__vg_rsa_dec_words
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu3+AAAAEiLj9AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAABMi2cwTIuP4AAAAEyJzkgB9kgB9kgB/kiBxgABAABMictIAdtIAdtIAdtMActIAftIgcMAAQAA"
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_zero_arr_5
.base64 "SIu3gAAAAEiLj6gAAABIi19o"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_normalize
call rattle_vg_rsa__vg_rsa_zero_3
.base64 "TItnMEyLj+AAAABMieBJ0exMKeBIg8ABSMHgA0yJzkgB9kgB9kwBzkgB/kiBxgABAABIAcZMictIAdtMActIAftIgcMAAQAASYPsAQ=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_recip_setup
call rattle_vg_rsa__vg_rsa_recip
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAATIngSdHsTCngSIPAAUiJRRA="
call rattle_vg_rsa__vg_rsa_divide_words
.base64 "TItnMEyLj+AAAABMictIAdtMActIAftIgcMAAQAATYnKSQH6SYHCAAEAADHt"
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAATItHUEyLZzA="
call rattle_vg_rsa__vg_rsa_zero_words
.base64 "SIuP8AAAAEyLT0hMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_add_row
.base64 "TItnMEyLj+AAAABMic5IAfZIAf5IgcYAAQAATInLSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "TItnMEyLj+AAAABMic5IAfZIAfZIAf5IgcYAAQAATInLSAHbSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_normalize
call rattle_vg_rsa__vg_rsa_zero_3
.base64 "TItnMEyLj+AAAAC4AgAAAEnR7EjB4ANMic5IAfZIAfZMAc5IAf5IgcYAAQAASAHGTInLSAHbTAHLSAH7SIHDAAEAAEmD7AE="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_recip_setup
call rattle_vg_rsa__vg_rsa_recip
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAAuAIAAABJ0exIiUUQ"
call rattle_vg_rsa__vg_rsa_divide_words
.base64 "TItnMEyLj+AAAABMictIAdtMActIAftIgcMAAQAATYnKTQHSTQHKTQHSTQHKSQH6SYHCAAEAADHt"
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
call rattle_vg_rsa__vg_rsa_zero_arr_4
.base64 "SIu3uAAAAEiLj8AAAABIi19g"
call rattle_vg_rsa__vg_rsa_load_be
call rattle_vg_rsa__vg_rsa_zero_arr_1
.base64 "SIu36AAAAEiLj8AAAABIi19I"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItnMEiLX0hMi1dgMe0="
call rattle_vg_rsa__vg_rsa_lt_words
.base64 "SCOvsAAAAEiJr7AAAAA="
call rattle_vg_rsa__vg_rsa_zero_arr_6
.base64 "SIu3yAAAAEiLj9AAAABIi19w"
call rattle_vg_rsa__vg_rsa_load_be
.base64 "TItHUEiLXzAxwEiJ2UgByUiDwQJFMfY="
212:
.base64 "S4kE8EmDxgFJOc4="
jne 212b
.base64 "TItfSEyLl8AAAABJg8IHScHqA0yLT3BMi6fQAAAASYPEB0nB7ANMi0dQ"
call rattle_vg_rsa__vg_rsa_mul_rows
.base64 "TItnMEyLj+AAAABMic5IAfZIAf5IgcYAAQAATInLSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
.base64 "TItnMEyLj+AAAABMic5IAfZIAfZIAf5IgcYAAQAATInLSAHbSAHbSAHbTAHLSAH7SIHDAAEAAA=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_normalize
call rattle_vg_rsa__vg_rsa_zero_3
.base64 "TItnMEyLj+AAAABMieBJ0exMKeBIg8ABSMHgA0yJzkgB9kgB9kwBzkgB/kiBxgABAABIAcZMictIAdtMActIAftIgcMAAQAASYPsAQ=="
call rattle_vg_rsa__vg_rsa_copy_words
call rattle_vg_rsa__vg_rsa_recip_setup
call rattle_vg_rsa__vg_rsa_recip
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAATIngSdHsTCngSIPAAUiJRRA="
call rattle_vg_rsa__vg_rsa_divide_words
.base64 "TItnMEyLj+AAAABMictIAdtMActIAftIgcMAAQAATYnKTQHSTQHKTQHSTQHKSQH6SYHCAAEAADHt"
call rattle_vg_rsa__vg_rsa_xor_words
.base64 "SIP9AUgZ7Ugjr7AAAABIia+wAAAA"
210:
.base64 "SIuHsAAAAEiD4AFIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
jmp 24f
23:
.base64 "McBIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
24:
jmp 22f
21:
.base64 "McBIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
22:
.base64 "Zg/vwGYP78lmD+/SZg/v22YP7+RmD+/tZg/v9mYP7/9mRQ/vwGZFD+/JZkUP79JmRQ/v22ZFD+/kZkUP7+1mRQ/v9mZFD+//RTHbSI1kJPhMiRwkSI1kJAiJ"
.base64 "wDHJMdIx9jH/RTHARTHJRTHSww=="
.size vg_rsa_check_key, . - vg_rsa_check_key

# src/rsa_pkcs1_sig.rs  vg_rsa_pkcs1_sign_precomputed
.p2align 6
.globl vg_rsa_pkcs1_sign_precomputed
.hidden vg_rsa_pkcs1_sign_precomputed
.type vg_rsa_pkcs1_sign_precomputed, @function
vg_rsa_pkcs1_sign_precomputed:
.base64 "SI2kJGj///9Ii4QkoAAAAEiJBCRIi4QkqAAAAEiJRCQISIuEJLAAAABIiUQkEEiLhCS4AAAASIlEJBhIi4QkwAAAAEiJRCQgSIuEJMgAAABIiUQkKEiLhCTQ"
.base64 "AAAASIlEJDBIi4Qk2AAAAEiJRCQ4SIuEJOAAAABIiUQkQEiLhCToAAAASIlEJEhIi4Qk8AAAAEiJRCRQSIuEJPgAAABIiUQkWEiLhCQAAQAASIlEJGBIi4Qk"
.base64 "CAEAAEiJRCRoSIuEJBABAABIiUQkcEiLhCQYAQAASIlEJHhIi4QkIAEAAEiJhCSAAAAA"
lea rax, [rip + rattle_vg_rsa__vg_rsa_private_checked_precomputed]
.base64 "SImEJIgAAAA="
call rattle_vg_rsa__vg_rsa_pkcs1_sign_precomputed_shared
.base64 "SI2kJJgAAABmD+/AZg/vyWYP79JmD+/bZg/v5GYP7+1mD+/2Zg/v/2ZFD+/AZkUP78lmRQ/v0mZFD+/bZkUP7+RmRQ/v7WZFD+/2ZkUP7/9FMdtIjWQk+EyJ"
.base64 "HCRIjaQkEPD//7nADwAA"
20:
.base64 "8w9/RAwg8w9/RAwQ8w9/BAzzD39EDPCD6UA="
jne 20b
.base64 "8w9/RCQg8w9/RCQQ8w9/BCRIjaQk8P3///MPf4QkAAIAAPMPf4Qk8AEAAPMPf4Qk4AEAAPMPf4Qk0AEAAPMPf4QkwAEAAPMPf4QksAEAAPMPf4QkoAEAAPMP"
.base64 "f4QkkAEAAPMPf4QkgAEAAPMPf4QkcAEAAPMPf4QkYAEAAPMPf4QkUAEAAPMPf4QkQAEAAPMPf4QkMAEAAPMPf4QkIAEAAPMPf4QkEAEAAPMPf4QkAAEAAPMP"
.base64 "f4Qk8AAAAPMPf4Qk4AAAAPMPf4Qk0AAAAPMPf4QkwAAAAPMPf4QksAAAAPMPf4QkoAAAAPMPf4QkkAAAAPMPf4QkgAAAAPMPf0QkcPMPf0QkYPMPf0QkUPMP"
.base64 "f0QkQPMPf0QkMPMPf0QkIPMPf0QkEPMPfwQkSI2kJBACAABIjaQk8A8AAEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_rsa_pkcs1_sign_precomputed, . - vg_rsa_pkcs1_sign_precomputed

# src/rsa_pkcs1_sig.rs  vg_rsa_pkcs1_verify_precomputed
.p2align 6
.globl vg_rsa_pkcs1_verify_precomputed
.hidden vg_rsa_pkcs1_verify_precomputed
.type vg_rsa_pkcs1_verify_precomputed, @function
vg_rsa_pkcs1_verify_precomputed:
.base64 "SI1kJLhIi0QkUEiJBCRIi0QkWEiJRCQISItEJGBIiUQkEEiLRCRoSIlEJBhIi0QkcEiJRCQgSItEJHhIiUQkKEiLhCSAAAAASIlEJDA="
lea rax, [rip + rattle_vg_rsa__vg_rsa_public_precomputed_checked]
.base64 "SIlEJDg="
call rattle_vg_rsa__vg_rsa_pkcs1_verify_precomputed_shared
.base64 "SI1kJEhmD+/AZg/vyWYP79JmD+/bZg/v5GYP7+1mD+/2Zg/v/2ZFD+/AZkUP78lmRQ/v0mZFD+/bZkUP7+RmRQ/v7WZFD+/2ZkUP7/9FMdtIjWQk+EyJHCRI"
.base64 "jaQkUPf//7mACAAA"
20:
.base64 "8w9/RAwg8w9/RAwQ8w9/BAzzD39EDPCD6UA="
jne 20b
.base64 "8w9/RCQg8w9/RCQQ8w9/BCRIjaQksAgAAEiNZCQIicAxyTHSMfYx/0UxwEUxyUUx0sM="
.size vg_rsa_pkcs1_verify_precomputed, . - vg_rsa_pkcs1_verify_precomputed

# src/rsa_pss.rs  vg_rsa_pss_sign_precomputed
.p2align 6
.globl vg_rsa_pss_sign_precomputed
.hidden vg_rsa_pss_sign_precomputed
.type vg_rsa_pss_sign_precomputed, @function
vg_rsa_pss_sign_precomputed:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJlCSQAAAASImMJIgAAABMiYQkmAAAAEyJjCSgAAAASIuEJOABAABIiYQkKAEAAEiL"
.base64 "hCTwAQAASImEJDgBAABIi4Qk+AEAAEiJhCRAAQAASIuEJAACAABIiYQkqAAAAEiLhCQIAgAASImEJLAAAABIi7QkkAAAAA+2BkiFwEyLnCQQAgAATYtbKEyJ"
.base64 "nCR4AQAA"
je 20f
.base64 "SIuUJIgAAABIweIDSIPqAUiD+AJIg9oASIP4BEiD2gBIg/gISIPaAEiD+BBIg9oASIP4IEiD2gBIg/hASIPaAEg9gAAAAEiD2gBIiZQk2AAAAEiJ0EiDwAdI"
.base64 "wegDSImEJOAAAABMi4QkiAAAAEkpwEyJhCTQAAAASIu8JKgAAABIgccACgAAMcCIB0gDvCTQAAAASIu0JOAAAABIi5QkKAEAAEiLjCQ4AQAATIuEJEABAABM"
.base64 "i4wk2AAAAEiLhCSoAAAASAUAEAAASIkEJEiLhCSwAAAASC0AAgAASIlEJAhIi4QkEAIAAEiJRCQQSIuEJBgCAABIiUQkGEyLnCR4AQAASYP7AA=="
je 22f
.base64 "SYP7AQ=="
je 24f
.base64 "SYP7Ag=="
je 26f
.base64 "SYP7Aw=="
je 28f
.base64 "SYP7BA=="
je 210f
.base64 "SYP7BQ=="
je 212f
.base64 "SYP7Bg=="
je 214f
call rattle_vg_rsa__vg_rsa_pss_sha512_256_encode
jmp 215f
214:
call rattle_vg_rsa__vg_rsa_pss_sha512_224_encode
215:
jmp 213f
212:
call rattle_vg_rsa__vg_rsa_pss_sha512_encode
213:
jmp 211f
210:
call rattle_vg_rsa__vg_rsa_pss_sha384_encode
211:
jmp 29f
28:
call rattle_vg_rsa__vg_rsa_pss_sha256_encode
29:
jmp 27f
26:
call rattle_vg_rsa__vg_rsa_pss_sha224_encode
27:
jmp 25f
24:
call rattle_vg_rsa__vg_rsa_pss_sha1_encode
25:
jmp 23f
22:
call rattle_vg_rsa__vg_rsa_pss_md5_encode
23:
.base64 "hcA="
je 216f
.base64 "SIuEJJABAABIiUQkEEiLhCSYAQAASIlEJBhIi4QkoAEAAEiJRCQgSIuEJKgBAABIiUQkKEiLhCSwAQAASIlEJDBIi4QkuAEAAEiJRCQ4SIuEJMABAABIiUQk"
.base64 "QEiLhCTIAQAASIlEJEhIi4Qk0AEAAEiJRCRQSIuEJNgBAABIiUQkWEiLhCSoAAAASAUACgAASIkEJEiLhCSIAAAASIlEJAhIi4QkqAAAAEgFACAAAEiJRCRg"
.base64 "SIuEJLAAAABILQAEAABIiUQkaEiLvCSAAAAASIu0JIgAAABIi5QkkAAAAEiLjCSIAAAATIuEJJgAAABMi4wkoAAAAEiLhCQgAgAASIlEJHBIi4QkKAIAAEiJ"
.base64 "RCR4"
call rattle_vg_rsa__vg_rsa_private_checked_precomputed
jmp 217f
216:
.base64 "SIu8JIAAAABMi5QkiAAAADHARTHA"
218:
.base64 "QogEB0mDwAFNOdA="
jne 218b
217:
jmp 21f
20:
.base64 "SIu8JIAAAABMi5QkiAAAADHARTHA"
219:
.base64 "QogEB0mDwAFNOdA="
jne 219b
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAABmD+/AZg/vyWYP79JmD+/bZg/v5GYP7+1mD+/2Zg/v/2ZFD+/AZkUP78lmRQ/v0mZFD+/bZkUP7+Rm"
.base64 "RQ/v7WZFD+/2ZkUP7/9FMdtIjWQk+EyJHCRIjaQkwPH//7lADgAA"
220:
.base64 "8w9/RAzw8w9/RAzg8w9/RAzQ8w9/RAzAg+lA"
jne 220b
.base64 "SI2kJEAOAABIjWQkCInAMckx0jH2Mf9FMcBFMclFMdLD"
.size vg_rsa_pss_sign_precomputed, . - vg_rsa_pss_sign_precomputed

# src/rsa_pss.rs  vg_rsa_pss_verify_precomputed
.p2align 6
.globl vg_rsa_pss_verify_precomputed
.hidden vg_rsa_pss_verify_precomputed
.type vg_rsa_pss_verify_precomputed, @function
vg_rsa_pss_verify_precomputed:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkkAAAAEiJtCSIAAAASImUJJgAAABIiYwkoAAAAEyJhCQoAQAASIuEJJABAABIiYQkMAEAAEiL"
.base64 "hCSwAQAASImEJKgAAABIi4QkuAEAAEiJhCSwAAAASIu0JJAAAAAPtgZIhcBMi5wk0AEAAE2LWyhMiZwkeAEAAA=="
je 20f
.base64 "SIuUJIgAAABIweIDSIPqAUiD+AJIg9oASIP4BEiD2gBIg/gISIPaAEiD+BBIg9oASIP4IEiD2gBIg/hASIPaAEg9gAAAAEiD2gBIiZQk2AAAAEiJ0EiDwAdI"
.base64 "wegDSImEJOAAAABMi4QkiAAAAEkpwEyJhCTQAAAASIuEJDABAABIiQQkSIuEJIgAAABIiUQkCEiLhCSoAAAASAUAIAAASIlEJBBIi4QksAAAAEgtAAQAAEiJ"
.base64 "RCQYSIu8JKgAAABIi7QkiAAAAEiLlCTAAQAASIuMJMgBAABMi4QkmAAAAEyLjCSgAAAA"
call rattle_vg_rsa__vg_rsa_public_precomputed_checked
.base64 "SIuMJKgAAABED7YJTIuUJNAAAABFMdtNKdNNIdlJg/kBTRnJTImMJAgBAABIi7wkKAEAAEiJzkwB1kiLlCTgAAAATIuEJKABAABMi4wkqAEAAEiLhCSIAAAA"
.base64 "SIPAB0jB6ANMi5QksAAAAEkpwkyJVCQISMHgA0gByEiJBCRIi4Qk0AEAAEiJRCQQSIuEJNgBAABIiUQkGEiLjCTYAAAATIucJHgBAABJg/sA"
je 22f
.base64 "SYP7AQ=="
je 24f
.base64 "SYP7Ag=="
je 26f
.base64 "SYP7Aw=="
je 28f
.base64 "SYP7BA=="
je 210f
.base64 "SYP7BQ=="
je 212f
.base64 "SYP7Bg=="
je 214f
call rattle_vg_rsa__vg_rsa_pss_sha512_256_check_encoding
jmp 215f
214:
call rattle_vg_rsa__vg_rsa_pss_sha512_224_check_encoding
215:
jmp 213f
212:
call rattle_vg_rsa__vg_rsa_pss_sha512_check_encoding
213:
jmp 211f
210:
call rattle_vg_rsa__vg_rsa_pss_sha384_check_encoding
211:
jmp 29f
28:
call rattle_vg_rsa__vg_rsa_pss_sha256_check_encoding
29:
jmp 27f
26:
call rattle_vg_rsa__vg_rsa_pss_sha224_check_encoding
27:
jmp 25f
24:
call rattle_vg_rsa__vg_rsa_pss_sha1_check_encoding
25:
jmp 23f
22:
call rattle_vg_rsa__vg_rsa_pss_md5_check_encoding
23:
.base64 "SCOEJAgBAAA="
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAABmD+/AZg/vyWYP79JmD+/bZg/v5GYP7+1mD+/2Zg/v/2ZFD+/AZkUP78lmRQ/v0mZFD+/bZkUP7+Rm"
.base64 "RQ/v7WZFD+/2ZkUP7/9FMdtIjWQk+EyJHCRIjaQk4Pz///MPf4QkEAMAAPMPf4QkAAMAAPMPf4Qk8AIAAPMPf4Qk4AIAAPMPf4Qk0AIAAPMPf4QkwAIAAPMP"
.base64 "f4QksAIAAPMPf4QkoAIAAPMPf4QkkAIAAPMPf4QkgAIAAPMPf4QkcAIAAPMPf4QkYAIAAPMPf4QkUAIAAPMPf4QkQAIAAPMPf4QkMAIAAPMPf4QkIAIAAPMP"
.base64 "f4QkEAIAAPMPf4QkAAIAAPMPf4Qk8AEAAPMPf4Qk4AEAAPMPf4Qk0AEAAPMPf4QkwAEAAPMPf4QksAEAAPMPf4QkoAEAAPMPf4QkkAEAAPMPf4QkgAEAAPMP"
.base64 "f4QkcAEAAPMPf4QkYAEAAPMPf4QkUAEAAPMPf4QkQAEAAPMPf4QkMAEAAPMPf4QkIAEAAPMPf4QkEAEAAPMPf4QkAAEAAPMPf4Qk8AAAAPMPf4Qk4AAAAPMP"
.base64 "f4Qk0AAAAPMPf4QkwAAAAPMPf4QksAAAAPMPf4QkoAAAAPMPf4QkkAAAAPMPf4QkgAAAAPMPf0QkcPMPf0QkYPMPf0QkUPMPf0QkQPMPf0QkMPMPf0QkIPMP"
.base64 "f0QkEPMPfwQkSI2kJCADAABIjWQkCInAMckx0jH2Mf9FMcBFMclFMdLD"
.size vg_rsa_pss_verify_precomputed, . - vg_rsa_pss_verify_precomputed

# src/internal/vg_sha256_init_core.rs  vg_sha256_init_core
.p2align 6
.type rattle_vg_rsa__vg_sha256_init_core, @function
rattle_vg_rsa__vg_sha256_init_core:
.base64 "SLhn5glqha5nu2ZID27ASLhy8248OvVPpWZID27IZg9swfMPfwdIuH9SDlGMaAWbZkgPbsBIuKvZgx8ZzeBbZkgPbshmD2zB8w9/RxDD"
.size rattle_vg_rsa__vg_sha256_init_core, . - rattle_vg_rsa__vg_sha256_init_core

# src/internal/vg_sha256_update_scratch_avx2.rs  vg_sha256_update_scratch_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha256_update_scratch_avx2, @function
rattle_vg_rsa__vg_sha256_update_scratch_avx2:
.base64 "SYmYMAIAAEmJqDgCAABNiaBAAgAATYmoSAIAAE2JsFACAABNibhYAgAASIn7TYnHSInVSYnMSYn1SYPlPw=="
20:
.base64 "TYXt"
je 21f
.base64 "uEAAAABMKehJOcQ="
jb 23f
jmp 24f
23:
.base64 "TIng"
24:
.base64 "SSnESIP4CA=="
jb 25f
26:
.base64 "TItNAEG6OAAAAE051U0PQtVOiUwTIEiDxQhJg8UISIPoCEiD+Ag="
jae 26b
25:
.base64 "SIXA"
je 27f
28:
.base64 "RA+2TQBBuj8AAABNOdVND0LVRohMEyBIg8UBSYPFAUiD6AE="
jne 28b
27:
.base64 "RTH2SYP9QA=="
je 29f
jmp 210f
29:
.base64 "SIneSIPGIEUx7UG+AQAAAA=="
210:
jmp 22f
21:
.base64 "SYP8QA=="
jae 211f
.base64 "uEAAAABMKehJOcQ="
jb 213f
jmp 214f
213:
.base64 "TIng"
214:
.base64 "SSnESIP4CA=="
jb 215f
216:
.base64 "TItNAEG6OAAAAE051U0PQtVOiUwTIEiDxQhJg8UISIPoCEiD+Ag="
jae 216b
215:
.base64 "SIXA"
je 217f
218:
.base64 "RA+2TQBBuj8AAABNOdVND0LVRohMEyBIg8UBSYPFAUiD6AE="
jne 218b
217:
.base64 "RTH2SYP9QA=="
je 219f
jmp 220f
219:
.base64 "SIneSIPGIEUx7UG+AQAAAA=="
220:
jmp 212f
211:
.base64 "SInuTIngSIPgP02J5kkpxkwB9UmJxEnB7gY="
212:
22:
.base64 "TYX2"
jne 221f
jmp 222f
221:
.base64 "SInfTInyTIn5"
call rattle_vg_rsa__vg_sha256_compress_avx2
.base64 "SIn7SYnP"
222:
.base64 "TYX2"
jne 20b
.base64 "SYufMAIAAEmLrzgCAABNi6dAAgAATYuvSAIAAE2Lt1ACAABNi79YAgAAww=="
.size rattle_vg_rsa__vg_sha256_update_scratch_avx2, . - rattle_vg_rsa__vg_sha256_update_scratch_avx2

# src/internal/vg_sha256_compress_avx2.rs  vg_sha256_compress_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha256_compress_avx2, @function
rattle_vg_rsa__vg_sha256_compress_avx2:
.base64 "SImZAAIAAEiJqQgCAABMiaEQAgAATImpGAIAAEyJsSACAABMibkoAgAASLgDAgEABwYFBMRh+W7QSLgLCgkIDw4NDMRh+W7YxEEpbNPEQy040gFIuAABAgMI"
.base64 "CQoLxGH5bsBIx8D/////xGH5btjEQTlsw8RDPTjAAUjHwP/////EYfluyEi4AAECAwgJCgvEYflu2MRBMWzLxEM1OMkBSIXS"
je 20f
21:
.base64 "SYn3SIP6AQ=="
je 22f
.base64 "SYPHQA=="
22:
.base64 "xfpvBsRBem8fxMN9OMMBxMJ9AMLF/n8BxfpvThDEQXpvXxDEw3U4ywHEwnUAysX+f0kgxfpvViDEQXpvXyDEw2040wHEwm0A0sX+f1FAxfpvXjDEQXpvXzDE"
.base64 "w2U42wHEwmUA2sX+f1lgiweLXwSLbwhEi0cMRItPEESLVxREi18YRItnHEGJ3UEx7cTjdQ/gBMTjZQ/6BMXNctQHxf3+x8XFctQDxdVy9A7Fxe/mxf1w+/rF"
.base64 "zXLWC8Xd7+XF1XL1C8Xd7+bFzXLXCsXd7+XFxXPXEcX9/sTFze/3xcVz1wLFze/3xMJNAPDF/f7Gxf1w+FDFzXLXCsXFc9cRxc3v98XFc9cCxc3v98TCTQDx"
.base64 "xf3+xsX+f4GAAAAAQYHEmC+KQkQDIcRCMPL7RQH8RYnORSHWRQH0xEN78PEGxEN78PkLRTH+xEN78PkZRTH+RQH0RQHgxGN78PACxGN78PgNRTH+xGN78PgW"
.base64 "RTH+RQH0QYnGQTHeRSH1QTHdRQHsQYHDkUQ3cUQDWQTEQjjy+kUB+0WJxUUhzUUB68RDe/DoBsRDe/D4C0Ux/cRDe/D4GUUx/UUB60QB3cRDe/DsAsRDe/D8"
.base64 "DUUx/cRDe/D8FkUx/UUB60WJ5UExxUUh7kExxkUB80GBws/7wLVEA1EIxEJQ8vlFAfpBie5FIcZFAfLEY3vw9QbEY3vw/QtFMf7EY3vw/RlFMf5FAfJEAdPE"
.base64 "Q3vw8wLEQ3vw+w1FMf7EQ3vw+xZFMf5FAfJFid5FMeZFIfVFMeVFAepBgcGl27XpRANJDMRCYPL4RQH5QYndQSHtRQHpxGN78OsGxGN78PsLRTH9xGN78PsZ"
.base64 "RTH9RQHpRAHIxEN78OoCxEN78PoNRTH9xEN78PoWRTH9RQHpRYnVRTHdRSHuRTHeRQHxxONtD+EExON9D/sExc1y1AfF9f7PxcVy1APF1XL0DsXF7+bF/XD4"
.base64 "+sXNctYLxd3v5cXVcvULxd3v5sXNctcKxd3v5cXFc9cRxfX+zMXN7/fFxXPXAsXN7/fEwk0A8MX1/s7F/XD5UMXNctcKxcVz1xHFze/3xcVz1wLFze/3xMJN"
.base64 "APHF9f7Oxf5/iaAAAABBgcBbwlY5RANBIMRiePL9RQH4QYnGQSHeRQHwxGN78PAGxGN78PgLRTH+xGN78PgZRTH+RQHwRQHExEN78PECxEN78PkNRTH+xEN7"
.base64 "8PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcXxEfFZA2kkxGIY8vtEAf1FieVBIcVEAe3EQ3vw7AbEQ3vw/AtFMf3EQ3vw/BlFMf1EAe1BAevEQ3vw6ALEQ3vw"
.base64 "+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBw6SCP5IDWSjEYiDy+EQB+0WJ3kUh5kQB88RDe/DzBsRDe/D7C0Ux/sRDe/D7GUUx/kQB80EB2sRj"
.base64 "e/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUxxUQB6wXVXhyrA0EsxEIo8vxEAfhFidVFId1EAejEQ3vw6gbEQ3vw+gtFMf3EQ3vw+hlFMf1E"
.base64 "AehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehBid1BMe1FIe5BMe5EAfDE42UP4gTE43UP+ATFzXLUB8Xt/tfFxXLUA8XVcvQOxcXv5sX9cPn6xc1y"
.base64 "1gvF3e/lxdVy9QvF3e/mxc1y1wrF3e/lxcVz1xHF7f7Uxc3v98XFc9cCxc3v98TCTQDwxe3+1sX9cPpQxc1y1wrFxXPXEcXN7/fFxXPXAsXN7/fEwk0A8cXt"
.base64 "/tbF/n+RwAAAAEGBxJiqB9hEA2FAxEIw8vtFAfxFic5FIdZFAfTEQ3vw8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZF"
.base64 "Mf5FAfRBicZBMd5FIfVBMd1FAexBgcMBW4MSRANZRMRCOPL6RQH7RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN78PwN"
.base64 "RTH9xEN78PwWRTH9RQHrRYnlQTHFRSHuQTHGRQHzQYHCvoUxJEQDUUjEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB8kQB08RD"
.base64 "e/DzAsRDe/D7DUUx/sRDe/D7FkUx/kUB8kWJ3kUx5kUh9UUx5UUB6kGBwcN9DFVEA0lMxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtFMf3EY3vw+xlF"
.base64 "Mf1FAelEAcjEQ3vw6gLEQ3vw+g1FMf3EQ3vw+hZFMf1FAelFidVFMd1FIe5FMd5FAfHE430P4wTE420P+QTFzXLUB8Xl/t/FxXLUA8XVcvQOxcXv5sX9cPr6"
.base64 "xc1y1gvF3e/lxdVy9QvF3e/mxc1y1wrF3e/lxcVz1xHF5f7cxc3v98XFc9cCxc3v98TCTQDwxeX+3sX9cPtQxc1y1wrFxXPXEcXN7/fFxXPXAsXN7/fEwk0A"
.base64 "8cXl/t7F/n+Z4AAAAEGBwHRdvnJEA0FgxGJ48v1FAfhBicZBId5FAfDEY3vw8AbEY3vw+AtFMf7EY3vw+BlFMf5FAfBFAcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw"
.base64 "+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxf6x3oADaWTEYhjy+0QB/UWJ5UEhxUQB7cRDe/DsBsRDe/D8C0Ux/cRDe/D8GUUx/UQB7UEB68RDe/DoAsRDe/D4"
.base64 "DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUxzkQB9YHDpwbcmwNZaMRiIPL4RAH7RYneRSHmRAHzxEN78PMGxEN78PsLRTH+xEN78PsZRTH+RAHzQQHaxGN7"
.base64 "8PUCxGN78P0NRTH+xGN78P0WRTH+RAHzQYnuRTHGRSH1RTHFRAHrBXTxm8EDQWzEQijy/EQB+EWJ1UUh3UQB6MRDe/DqBsRDe/D6C0Ux/cRDe/D6GUUx/UQB"
.base64 "6EEBwcRje/DrAsRje/D7DUUx/cRje/D7FkUx/UQB6EGJ3UEx7UUh7kEx7kQB8MTjdQ/gBMTjZQ/6BMXNctQHxf3+x8XFctQDxdVy9A7Fxe/mxf1w+/rFzXLW"
.base64 "C8Xd7+XF1XL1C8Xd7+bFzXLXCsXd7+XFxXPXEcX9/sTFze/3xcVz1wLFze/3xMJNAPDF/f7Gxf1w+FDFzXLXCsXFc9cRxc3v98XFc9cCxc3v98TCTQDxxf3+"
.base64 "xsX+f4EAAQAAQYHEwWmb5EQDoYAAAADEQjDy+0UB/EWJzkUh1kUB9MRDe/DxBsRDe/D5C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4"
.base64 "FkUx/kUB9EGJxkEx3kUh9UEx3UUB7EGBw4ZHvu9EA5mEAAAAxEI48vpFAftFicVFIc1FAevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALE"
.base64 "Q3vw/A1FMf3EQ3vw/BZFMf1FAetFieVBMcVFIe5BMcZFAfNBgcLGncEPRAORiAAAAMRCUPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+"
.base64 "RQHyRAHTxEN78PMCxEN78PsNRTH+xEN78PsWRTH+RQHyRYneRTHmRSH1RTHlRQHqQYHBzKEMJEQDiYwAAADEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7"
.base64 "C0Ux/cRje/D7GUUx/UUB6UQByMRDe/DqAsRDe/D6DUUx/cRDe/D6FkUx/UUB6UWJ1UUx3UUh7kUx3kUB8cTjbQ/hBMTjfQ/7BMXNctQHxfX+z8XFctQDxdVy"
.base64 "9A7Fxe/mxf1w+PrFzXLWC8Xd7+XF1XL1C8Xd7+bFzXLXCsXd7+XFxXPXEcX1/szFze/3xcVz1wLFze/3xMJNAPDF9f7Oxf1w+VDFzXLXCsXFc9cRxc3v98XF"
.base64 "c9cCxc3v98TCTQDxxfX+zsX+f4kgAQAAQYHAbyzpLUQDgaAAAADEYnjy/UUB+EGJxkEh3kUB8MRje/DwBsRje/D4C0Ux/sRje/D4GUUx/kUB8EUBxMRDe/Dx"
.base64 "AsRDe/D5DUUx/sRDe/D5FkUx/kUB8EWJzkUx1kUh9UUx1UUB6IHFqoR0SgOppAAAAMRiGPL7RAH9RYnlQSHFRAHtxEN78OwGxEN78PwLRTH9xEN78PwZRTH9"
.base64 "RAHtQQHrxEN78OgCxEN78PgNRTH9xEN78PgWRTH9RAHtRYnFRTHNRSHuRTHORAH1gcPcqbBcA5moAAAAxGIg8vhEAftFid5FIeZEAfPEQ3vw8wbEQ3vw+wtF"
.base64 "Mf7EQ3vw+xlFMf5EAfNBAdrEY3vw9QLEY3vw/Q1FMf7EY3vw/RZFMf5EAfNBie5FMcZFIfVFMcVEAesF2oj5dgOBrAAAAMRCKPL8RAH4RYnVRSHdRAHoxEN7"
.base64 "8OoGxEN78PoLRTH9xEN78PoZRTH9RAHoQQHBxGN78OsCxGN78PsNRTH9xGN78PsWRTH9RAHoQYndQTHtRSHuQTHuRAHwxONlD+IExON1D/gExc1y1AfF7f7X"
.base64 "xcVy1APF1XL0DsXF7+bF/XD5+sXNctYLxd3v5cXVcvULxd3v5sXNctcKxd3v5cXFc9cRxe3+1MXN7/fFxXPXAsXN7/fEwk0A8MXt/tbF/XD6UMXNctcKxcVz"
.base64 "1xHFze/3xcVz1wLFze/3xMJNAPHF7f7Wxf5/kUABAABBgcRSUT6YRAOhwAAAAMRCMPL7RQH8RYnORSHWRQH0xEN78PEGxEN78PkLRTH+xEN78PkZRTH+RQH0"
.base64 "RQHgxGN78PACxGN78PgNRTH+xGN78PgWRTH+RQH0QYnGQTHeRSH1QTHdRQHsQYHDbcYxqEQDmcQAAADEQjjy+kUB+0WJxUUhzUUB68RDe/DoBsRDe/D4C0Ux"
.base64 "/cRDe/D4GUUx/UUB60QB3cRDe/DsAsRDe/D8DUUx/cRDe/D8FkUx/UUB60WJ5UExxUUh7kExxkUB80GBwsgnA7BEA5HIAAAAxEJQ8vlFAfpBie5FIcZFAfLE"
.base64 "Y3vw9QbEY3vw/QtFMf7EY3vw/RlFMf5FAfJEAdPEQ3vw8wLEQ3vw+w1FMf7EQ3vw+xZFMf5FAfJFid5FMeZFIfVFMeVFAepBgcHHf1m/RAOJzAAAAMRCYPL4"
.base64 "RQH5QYndQSHtRQHpxGN78OsGxGN78PsLRTH9xGN78PsZRTH9RQHpRAHIxEN78OoCxEN78PoNRTH9xEN78PoWRTH9RQHpRYnVRTHdRSHuRTHeRQHxxON9D+ME"
.base64 "xONtD/kExc1y1AfF5f7fxcVy1APF1XL0DsXF7+bF/XD6+sXNctYLxd3v5cXVcvULxd3v5sXNctcKxd3v5cXFc9cRxeX+3MXN7/fFxXPXAsXN7/fEwk0A8MXl"
.base64 "/t7F/XD7UMXNctcKxcVz1xHFze/3xcVz1wLFze/3xMJNAPHF5f7exf5/mWABAABBgcDzC+DGRAOB4AAAAMRiePL9RQH4QYnGQSHeRQHwxGN78PAGxGN78PgL"
.base64 "RTH+xGN78PgZRTH+RQHwRQHExEN78PECxEN78PkNRTH+xEN78PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcVHkafVA6nkAAAAxGIY8vtEAf1FieVBIcVEAe3E"
.base64 "Q3vw7AbEQ3vw/AtFMf3EQ3vw/BlFMf1EAe1BAevEQ3vw6ALEQ3vw+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBw1FjygYDmegAAADEYiDy+EQB"
.base64 "+0WJ3kUh5kQB88RDe/DzBsRDe/D7C0Ux/sRDe/D7GUUx/kQB80EB2sRje/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUxxUQB6wVnKSkUA4Hs"
.base64 "AAAAxEIo8vxEAfhFidVFId1EAejEQ3vw6gbEQ3vw+gtFMf3EQ3vw+hlFMf1EAehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehBid1BMe1FIe5BMe5E"
.base64 "AfDE43UP4ATE42UP+gTFzXLUB8X9/sfFxXLUA8XVcvQOxcXv5sX9cPv6xc1y1gvF3e/lxdVy9QvF3e/mxc1y1wrF3e/lxcVz1xHF/f7Exc3v98XFc9cCxc3v"
.base64 "98TCTQDwxf3+xsX9cPhQxc1y1wrFxXPXEcXN7/fFxXPXAsXN7/fEwk0A8cX9/sbF/n+BgAEAAEGBxIUKtydEA6EAAQAAxEIw8vtFAfxFic5FIdZFAfTEQ3vw"
.base64 "8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZFMf5FAfRBicZBMd5FIfVBMd1FAexBgcM4IRsuRAOZBAEAAMRCOPL6RQH7"
.base64 "RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN78PwNRTH9xEN78PwWRTH9RQHrRYnlQTHFRSHuQTHGRQHzQYHC/G0sTUQD"
.base64 "kQgBAADEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB8kQB08RDe/DzAsRDe/D7DUUx/sRDe/D7FkUx/kUB8kWJ3kUx5kUh9UUx"
.base64 "5UUB6kGBwRMNOFNEA4kMAQAAxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtFMf3EY3vw+xlFMf1FAelEAcjEQ3vw6gLEQ3vw+g1FMf3EQ3vw+hZFMf1F"
.base64 "AelFidVFMd1FIe5FMd5FAfHE420P4QTE430P+wTFzXLUB8X1/s/FxXLUA8XVcvQOxcXv5sX9cPj6xc1y1gvF3e/lxdVy9QvF3e/mxc1y1wrF3e/lxcVz1xHF"
.base64 "9f7Mxc3v98XFc9cCxc3v98TCTQDwxfX+zsX9cPlQxc1y1wrFxXPXEcXN7/fFxXPXAsXN7/fEwk0A8cX1/s7F/n+JoAEAAEGBwFRzCmVEA4EgAQAAxGJ48v1F"
.base64 "AfhBicZBId5FAfDEY3vw8AbEY3vw+AtFMf7EY3vw+BlFMf5FAfBFAcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxbsKanYD"
.base64 "qSQBAADEYhjy+0QB/UWJ5UEhxUQB7cRDe/DsBsRDe/D8C0Ux/cRDe/D8GUUx/UQB7UEB68RDe/DoAsRDe/D4DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUx"
.base64 "zkQB9YHDLsnCgQOZKAEAAMRiIPL4RAH7RYneRSHmRAHzxEN78PMGxEN78PsLRTH+xEN78PsZRTH+RAHzQQHaxGN78PUCxGN78P0NRTH+xGN78P0WRTH+RAHz"
.base64 "QYnuRTHGRSH1RTHFRAHrBYUscpIDgSwBAADEQijy/EQB+EWJ1UUh3UQB6MRDe/DqBsRDe/D6C0Ux/cRDe/D6GUUx/UQB6EEBwcRje/DrAsRje/D7DUUx/cRj"
.base64 "e/D7FkUx/UQB6EGJ3UEx7UUh7kEx7kQB8MTjZQ/iBMTjdQ/4BMXNctQHxe3+18XFctQDxdVy9A7Fxe/mxf1w+frFzXLWC8Xd7+XF1XL1C8Xd7+bFzXLXCsXd"
.base64 "7+XFxXPXEcXt/tTFze/3xcVz1wLFze/3xMJNAPDF7f7Wxf1w+lDFzXLXCsXFc9cRxc3v98XFc9cCxc3v98TCTQDxxe3+1sX+f5HAAQAAQYHEoei/okQDoUAB"
.base64 "AADEQjDy+0UB/EWJzkUh1kUB9MRDe/DxBsRDe/D5C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4FkUx/kUB9EGJxkEx3kUh9UEx3UUB"
.base64 "7EGBw0tmGqhEA5lEAQAAxEI48vpFAftFicVFIc1FAevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALEQ3vw/A1FMf3EQ3vw/BZFMf1FAetF"
.base64 "ieVBMcVFIe5BMcZFAfNBgcJwi0vCRAORSAEAAMRCUPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+RQHyRAHTxEN78PMCxEN78PsNRTH+"
.base64 "xEN78PsWRTH+RQHyRYneRTHmRSH1RTHlRQHqQYHBo1Fsx0QDiUwBAADEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7C0Ux/cRje/D7GUUx/UUB6UQByMRD"
.base64 "e/DqAsRDe/D6DUUx/cRDe/D6FkUx/UUB6UWJ1UUx3UUh7kUx3kUB8cTjfQ/jBMTjbQ/5BMXNctQHxeX+38XFctQDxdVy9A7Fxe/mxf1w+vrFzXLWC8Xd7+XF"
.base64 "1XL1C8Xd7+bFzXLXCsXd7+XFxXPXEcXl/tzFze/3xcVz1wLFze/3xMJNAPDF5f7exf1w+1DFzXLXCsXFc9cRxc3v98XFc9cCxc3v98TCTQDxxeX+3sX+f5ng"
.base64 "AQAAQYHAGeiS0UQDgWABAADEYnjy/UUB+EGJxkEh3kUB8MRje/DwBsRje/D4C0Ux/sRje/D4GUUx/kUB8EUBxMRDe/DxAsRDe/D5DUUx/sRDe/D5FkUx/kUB"
.base64 "8EWJzkUx1kUh9UUx1UUB6IHFJAaZ1gOpZAEAAMRiGPL7RAH9RYnlQSHFRAHtxEN78OwGxEN78PwLRTH9xEN78PwZRTH9RAHtQQHrxEN78OgCxEN78PgNRTH9"
.base64 "xEN78PgWRTH9RAHtRYnFRTHNRSHuRTHORAH1gcOFNQ70A5loAQAAxGIg8vhEAftFid5FIeZEAfPEQ3vw8wbEQ3vw+wtFMf7EQ3vw+xlFMf5EAfNBAdrEY3vw"
.base64 "9QLEY3vw/Q1FMf7EY3vw/RZFMf5EAfNBie5FMcZFIfVFMcVEAesFcKBqEAOBbAEAAMRCKPL8RAH4RYnVRSHdRAHoxEN78OoGxEN78PoLRTH9xEN78PoZRTH9"
.base64 "RAHoQQHBxGN78OsCxGN78PsNRTH9xGN78PsWRTH9RAHoQYndQTHtRSHuQTHuRAHwQYHEFsGkGUQDoYABAADEQjDy+0UB/EWJzkUh1kUB9MRDe/DxBsRDe/D5"
.base64 "C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4FkUx/kUB9EGJxkEx3kUh9UEx3UUB7EGBwwhsNx5EA5mEAQAAxEI48vpFAftFicVFIc1F"
.base64 "AevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALEQ3vw/A1FMf3EQ3vw/BZFMf1FAetFieVBMcVFIe5BMcZFAfNBgcJMd0gnRAORiAEAAMRC"
.base64 "UPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+RQHyRAHTxEN78PMCxEN78PsNRTH+xEN78PsWRTH+RQHyRYneRTHmRSH1RTHlRQHqQYHB"
.base64 "tbywNEQDiYwBAADEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7C0Ux/cRje/D7GUUx/UUB6UQByMRDe/DqAsRDe/D6DUUx/cRDe/D6FkUx/UUB6UWJ1UUx"
.base64 "3UUh7kUx3kUB8UGBwLMMHDlEA4GgAQAAxGJ48v1FAfhBicZBId5FAfDEY3vw8AbEY3vw+AtFMf7EY3vw+BlFMf5FAfBFAcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw"
.base64 "+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxUqq2E4DqaQBAADEYhjy+0QB/UWJ5UEhxUQB7cRDe/DsBsRDe/D8C0Ux/cRDe/D8GUUx/UQB7UEB68RDe/DoAsRD"
.base64 "e/D4DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUxzkQB9YHDT8qcWwOZqAEAAMRiIPL4RAH7RYneRSHmRAHzxEN78PMGxEN78PsLRTH+xEN78PsZRTH+RAHz"
.base64 "QQHaxGN78PUCxGN78P0NRTH+xGN78P0WRTH+RAHzQYnuRTHGRSH1RTHFRAHrBfNvLmgDgawBAADEQijy/EQB+EWJ1UUh3UQB6MRDe/DqBsRDe/D6C0Ux/cRD"
.base64 "e/D6GUUx/UQB6EEBwcRje/DrAsRje/D7DUUx/cRje/D7FkUx/UQB6EGJ3UEx7UUh7kEx7kQB8EGBxO6Cj3REA6HAAQAAxEIw8vtFAfxFic5FIdZFAfTEQ3vw"
.base64 "8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZFMf5FAfRBicZBMd5FIfVBMd1FAexBgcNvY6V4RAOZxAEAAMRCOPL6RQH7"
.base64 "RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN78PwNRTH9xEN78PwWRTH9RQHrRYnlQTHFRSHuQTHGRQHzQYHCFHjIhEQD"
.base64 "kcgBAADEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB8kQB08RDe/DzAsRDe/D7DUUx/sRDe/D7FkUx/kUB8kWJ3kUx5kUh9UUx"
.base64 "5UUB6kGBwQgCx4xEA4nMAQAAxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtFMf3EY3vw+xlFMf1FAelEAcjEQ3vw6gLEQ3vw+g1FMf3EQ3vw+hZFMf1F"
.base64 "AelFidVFMd1FIe5FMd5FAfFBgcD6/76QRAOB4AEAAMRiePL9RQH4QYnGQSHeRQHwxGN78PAGxGN78PgLRTH+xGN78PgZRTH+RQHwRQHExEN78PECxEN78PkN"
.base64 "RTH+xEN78PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcXrbFCkA6nkAQAAxGIY8vtEAf1FieVBIcVEAe3EQ3vw7AbEQ3vw/AtFMf3EQ3vw/BlFMf1EAe1BAevE"
.base64 "Q3vw6ALEQ3vw+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBw/ej+b4DmegBAADEYiDy+EQB+0WJ3kUh5kQB88RDe/DzBsRDe/D7C0Ux/sRDe/D7"
.base64 "GUUx/kQB80EB2sRje/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUxxUQB6wXyeHHGA4HsAQAAxEIo8vxEAfhFidVFId1EAejEQ3vw6gbEQ3vw"
.base64 "+gtFMf3EQ3vw+hlFMf1EAehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehBid1BMe1FIe5BMe5EAfADBwNfBANvCEQDRwxEA08QRANXFEQDXxhEA2cc"
.base64 "iQeJXwSJbwhEiUcMRIlPEESJVxREiV8YRIlnHEiD+gE="
je 23f
.base64 "QYndQTHtQYHEmC+KQkQDYRDEQjDy+0UB/EWJzkUh1kUB9MRDe/DxBsRDe/D5C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4FkUx/kUB"
.base64 "9EGJxkEx3kUh9UEx3UUB7EGBw5FEN3FEA1kUxEI48vpFAftFicVFIc1FAevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALEQ3vw/A1FMf3E"
.base64 "Q3vw/BZFMf1FAetFieVBMcVFIe5BMcZFAfNBgcLP+8C1RANRGMRCUPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+RQHyRAHTxEN78PMC"
.base64 "xEN78PsNRTH+xEN78PsWRTH+RQHyRYneRTHmRSH1RTHlRQHqQYHBpdu16UQDSRzEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7C0Ux/cRje/D7GUUx/UUB"
.base64 "6UQByMRDe/DqAsRDe/D6DUUx/cRDe/D6FkUx/UUB6UWJ1UUx3UUh7kUx3kUB8UGBwFvCVjlEA0EwxGJ48v1FAfhBicZBId5FAfDEY3vw8AbEY3vw+AtFMf7E"
.base64 "Y3vw+BlFMf5FAfBFAcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxfER8VkDaTTEYhjy+0QB/UWJ5UEhxUQB7cRDe/DsBsRD"
.base64 "e/D8C0Ux/cRDe/D8GUUx/UQB7UEB68RDe/DoAsRDe/D4DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUxzkQB9YHDpII/kgNZOMRiIPL4RAH7RYneRSHmRAHz"
.base64 "xEN78PMGxEN78PsLRTH+xEN78PsZRTH+RAHzQQHaxGN78PUCxGN78P0NRTH+xGN78P0WRTH+RAHzQYnuRTHGRSH1RTHFRAHrBdVeHKsDQTzEQijy/EQB+EWJ"
.base64 "1UUh3UQB6MRDe/DqBsRDe/D6C0Ux/cRDe/D6GUUx/UQB6EEBwcRje/DrAsRje/D7DUUx/cRje/D7FkUx/UQB6EGJ3UEx7UUh7kEx7kQB8EGBxJiqB9hEA2FQ"
.base64 "xEIw8vtFAfxFic5FIdZFAfTEQ3vw8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZFMf5FAfRBicZBMd5FIfVBMd1FAexB"
.base64 "gcMBW4MSRANZVMRCOPL6RQH7RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN78PwNRTH9xEN78PwWRTH9RQHrRYnlQTHF"
.base64 "RSHuQTHGRQHzQYHCvoUxJEQDUVjEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB8kQB08RDe/DzAsRDe/D7DUUx/sRDe/D7FkUx"
.base64 "/kUB8kWJ3kUx5kUh9UUx5UUB6kGBwcN9DFVEA0lcxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtFMf3EY3vw+xlFMf1FAelEAcjEQ3vw6gLEQ3vw+g1F"
.base64 "Mf3EQ3vw+hZFMf1FAelFidVFMd1FIe5FMd5FAfFBgcB0Xb5yRANBcMRiePL9RQH4QYnGQSHeRQHwxGN78PAGxGN78PgLRTH+xGN78PgZRTH+RQHwRQHExEN7"
.base64 "8PECxEN78PkNRTH+xEN78PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcX+sd6AA2l0xGIY8vtEAf1FieVBIcVEAe3EQ3vw7AbEQ3vw/AtFMf3EQ3vw/BlFMf1E"
.base64 "Ae1BAevEQ3vw6ALEQ3vw+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBw6cG3JsDWXjEYiDy+EQB+0WJ3kUh5kQB88RDe/DzBsRDe/D7C0Ux/sRD"
.base64 "e/D7GUUx/kQB80EB2sRje/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUxxUQB6wV08ZvBA0F8xEIo8vxEAfhFidVFId1EAejEQ3vw6gbEQ3vw"
.base64 "+gtFMf3EQ3vw+hlFMf1EAehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehBid1BMe1FIe5BMe5EAfBBgcTBaZvkRAOhkAAAAMRCMPL7RQH8RYnORSHW"
.base64 "RQH0xEN78PEGxEN78PkLRTH+xEN78PkZRTH+RQH0RQHgxGN78PACxGN78PgNRTH+xGN78PgWRTH+RQH0QYnGQTHeRSH1QTHdRQHsQYHDhke+70QDmZQAAADE"
.base64 "Qjjy+kUB+0WJxUUhzUUB68RDe/DoBsRDe/D4C0Ux/cRDe/D4GUUx/UUB60QB3cRDe/DsAsRDe/D8DUUx/cRDe/D8FkUx/UUB60WJ5UExxUUh7kExxkUB80GB"
.base64 "wsadwQ9EA5GYAAAAxEJQ8vlFAfpBie5FIcZFAfLEY3vw9QbEY3vw/QtFMf7EY3vw/RlFMf5FAfJEAdPEQ3vw8wLEQ3vw+w1FMf7EQ3vw+xZFMf5FAfJFid5F"
.base64 "MeZFIfVFMeVFAepBgcHMoQwkRAOJnAAAAMRCYPL4RQH5QYndQSHtRQHpxGN78OsGxGN78PsLRTH9xGN78PsZRTH9RQHpRAHIxEN78OoCxEN78PoNRTH9xEN7"
.base64 "8PoWRTH9RQHpRYnVRTHdRSHuRTHeRQHxQYHAbyzpLUQDgbAAAADEYnjy/UUB+EGJxkEh3kUB8MRje/DwBsRje/D4C0Ux/sRje/D4GUUx/kUB8EUBxMRDe/Dx"
.base64 "AsRDe/D5DUUx/sRDe/D5FkUx/kUB8EWJzkUx1kUh9UUx1UUB6IHFqoR0SgOptAAAAMRiGPL7RAH9RYnlQSHFRAHtxEN78OwGxEN78PwLRTH9xEN78PwZRTH9"
.base64 "RAHtQQHrxEN78OgCxEN78PgNRTH9xEN78PgWRTH9RAHtRYnFRTHNRSHuRTHORAH1gcPcqbBcA5m4AAAAxGIg8vhEAftFid5FIeZEAfPEQ3vw8wbEQ3vw+wtF"
.base64 "Mf7EQ3vw+xlFMf5EAfNBAdrEY3vw9QLEY3vw/Q1FMf7EY3vw/RZFMf5EAfNBie5FMcZFIfVFMcVEAesF2oj5dgOBvAAAAMRCKPL8RAH4RYnVRSHdRAHoxEN7"
.base64 "8OoGxEN78PoLRTH9xEN78PoZRTH9RAHoQQHBxGN78OsCxGN78PsNRTH9xGN78PsWRTH9RAHoQYndQTHtRSHuQTHuRAHwQYHEUlE+mEQDodAAAADEQjDy+0UB"
.base64 "/EWJzkUh1kUB9MRDe/DxBsRDe/D5C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4FkUx/kUB9EGJxkEx3kUh9UEx3UUB7EGBw23GMahE"
.base64 "A5nUAAAAxEI48vpFAftFicVFIc1FAevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALEQ3vw/A1FMf3EQ3vw/BZFMf1FAetFieVBMcVFIe5B"
.base64 "McZFAfNBgcLIJwOwRAOR2AAAAMRCUPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+RQHyRAHTxEN78PMCxEN78PsNRTH+xEN78PsWRTH+"
.base64 "RQHyRYneRTHmRSH1RTHlRQHqQYHBx39Zv0QDidwAAADEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7C0Ux/cRje/D7GUUx/UUB6UQByMRDe/DqAsRDe/D6"
.base64 "DUUx/cRDe/D6FkUx/UUB6UWJ1UUx3UUh7kUx3kUB8UGBwPML4MZEA4HwAAAAxGJ48v1FAfhBicZBId5FAfDEY3vw8AbEY3vw+AtFMf7EY3vw+BlFMf5FAfBF"
.base64 "AcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxUeRp9UDqfQAAADEYhjy+0QB/UWJ5UEhxUQB7cRDe/DsBsRDe/D8C0Ux/cRD"
.base64 "e/D8GUUx/UQB7UEB68RDe/DoAsRDe/D4DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUxzkQB9YHDUWPKBgOZ+AAAAMRiIPL4RAH7RYneRSHmRAHzxEN78PMG"
.base64 "xEN78PsLRTH+xEN78PsZRTH+RAHzQQHaxGN78PUCxGN78P0NRTH+xGN78P0WRTH+RAHzQYnuRTHGRSH1RTHFRAHrBWcpKRQDgfwAAADEQijy/EQB+EWJ1UUh"
.base64 "3UQB6MRDe/DqBsRDe/D6C0Ux/cRDe/D6GUUx/UQB6EEBwcRje/DrAsRje/D7DUUx/cRje/D7FkUx/UQB6EGJ3UEx7UUh7kEx7kQB8EGBxIUKtydEA6EQAQAA"
.base64 "xEIw8vtFAfxFic5FIdZFAfTEQ3vw8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZFMf5FAfRBicZBMd5FIfVBMd1FAexB"
.base64 "gcM4IRsuRAOZFAEAAMRCOPL6RQH7RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN78PwNRTH9xEN78PwWRTH9RQHrRYnl"
.base64 "QTHFRSHuQTHGRQHzQYHC/G0sTUQDkRgBAADEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB8kQB08RDe/DzAsRDe/D7DUUx/sRD"
.base64 "e/D7FkUx/kUB8kWJ3kUx5kUh9UUx5UUB6kGBwRMNOFNEA4kcAQAAxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtFMf3EY3vw+xlFMf1FAelEAcjEQ3vw"
.base64 "6gLEQ3vw+g1FMf3EQ3vw+hZFMf1FAelFidVFMd1FIe5FMd5FAfFBgcBUcwplRAOBMAEAAMRiePL9RQH4QYnGQSHeRQHwxGN78PAGxGN78PgLRTH+xGN78PgZ"
.base64 "RTH+RQHwRQHExEN78PECxEN78PkNRTH+xEN78PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcW7Cmp2A6k0AQAAxGIY8vtEAf1FieVBIcVEAe3EQ3vw7AbEQ3vw"
.base64 "/AtFMf3EQ3vw/BlFMf1EAe1BAevEQ3vw6ALEQ3vw+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBwy7JwoEDmTgBAADEYiDy+EQB+0WJ3kUh5kQB"
.base64 "88RDe/DzBsRDe/D7C0Ux/sRDe/D7GUUx/kQB80EB2sRje/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUxxUQB6wWFLHKSA4E8AQAAxEIo8vxE"
.base64 "AfhFidVFId1EAejEQ3vw6gbEQ3vw+gtFMf3EQ3vw+hlFMf1EAehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehBid1BMe1FIe5BMe5EAfBBgcSh6L+i"
.base64 "RAOhUAEAAMRCMPL7RQH8RYnORSHWRQH0xEN78PEGxEN78PkLRTH+xEN78PkZRTH+RQH0RQHgxGN78PACxGN78PgNRTH+xGN78PgWRTH+RQH0QYnGQTHeRSH1"
.base64 "QTHdRQHsQYHDS2YaqEQDmVQBAADEQjjy+kUB+0WJxUUhzUUB68RDe/DoBsRDe/D4C0Ux/cRDe/D4GUUx/UUB60QB3cRDe/DsAsRDe/D8DUUx/cRDe/D8FkUx"
.base64 "/UUB60WJ5UExxUUh7kExxkUB80GBwnCLS8JEA5FYAQAAxEJQ8vlFAfpBie5FIcZFAfLEY3vw9QbEY3vw/QtFMf7EY3vw/RlFMf5FAfJEAdPEQ3vw8wLEQ3vw"
.base64 "+w1FMf7EQ3vw+xZFMf5FAfJFid5FMeZFIfVFMeVFAepBgcGjUWzHRAOJXAEAAMRCYPL4RQH5QYndQSHtRQHpxGN78OsGxGN78PsLRTH9xGN78PsZRTH9RQHp"
.base64 "RAHIxEN78OoCxEN78PoNRTH9xEN78PoWRTH9RQHpRYnVRTHdRSHuRTHeRQHxQYHAGeiS0UQDgXABAADEYnjy/UUB+EGJxkEh3kUB8MRje/DwBsRje/D4C0Ux"
.base64 "/sRje/D4GUUx/kUB8EUBxMRDe/DxAsRDe/D5DUUx/sRDe/D5FkUx/kUB8EWJzkUx1kUh9UUx1UUB6IHFJAaZ1gOpdAEAAMRiGPL7RAH9RYnlQSHFRAHtxEN7"
.base64 "8OwGxEN78PwLRTH9xEN78PwZRTH9RAHtQQHrxEN78OgCxEN78PgNRTH9xEN78PgWRTH9RAHtRYnFRTHNRSHuRTHORAH1gcOFNQ70A5l4AQAAxGIg8vhEAftF"
.base64 "id5FIeZEAfPEQ3vw8wbEQ3vw+wtFMf7EQ3vw+xlFMf5EAfNBAdrEY3vw9QLEY3vw/Q1FMf7EY3vw/RZFMf5EAfNBie5FMcZFIfVFMcVEAesFcKBqEAOBfAEA"
.base64 "AMRCKPL8RAH4RYnVRSHdRAHoxEN78OoGxEN78PoLRTH9xEN78PoZRTH9RAHoQQHBxGN78OsCxGN78PsNRTH9xGN78PsWRTH9RAHoQYndQTHtRSHuQTHuRAHw"
.base64 "QYHEFsGkGUQDoZABAADEQjDy+0UB/EWJzkUh1kUB9MRDe/DxBsRDe/D5C0Ux/sRDe/D5GUUx/kUB9EUB4MRje/DwAsRje/D4DUUx/sRje/D4FkUx/kUB9EGJ"
.base64 "xkEx3kUh9UEx3UUB7EGBwwhsNx5EA5mUAQAAxEI48vpFAftFicVFIc1FAevEQ3vw6AbEQ3vw+AtFMf3EQ3vw+BlFMf1FAetEAd3EQ3vw7ALEQ3vw/A1FMf3E"
.base64 "Q3vw/BZFMf1FAetFieVBMcVFIe5BMcZFAfNBgcJMd0gnRAORmAEAAMRCUPL5RQH6QYnuRSHGRQHyxGN78PUGxGN78P0LRTH+xGN78P0ZRTH+RQHyRAHTxEN7"
.base64 "8PMCxEN78PsNRTH+xEN78PsWRTH+RQHyRYneRTHmRSH1RTHlRQHqQYHBtbywNEQDiZwBAADEQmDy+EUB+UGJ3UEh7UUB6cRje/DrBsRje/D7C0Ux/cRje/D7"
.base64 "GUUx/UUB6UQByMRDe/DqAsRDe/D6DUUx/cRDe/D6FkUx/UUB6UWJ1UUx3UUh7kUx3kUB8UGBwLMMHDlEA4GwAQAAxGJ48v1FAfhBicZBId5FAfDEY3vw8AbE"
.base64 "Y3vw+AtFMf7EY3vw+BlFMf5FAfBFAcTEQ3vw8QLEQ3vw+Q1FMf7EQ3vw+RZFMf5FAfBFic5FMdZFIfVFMdVFAeiBxUqq2E4DqbQBAADEYhjy+0QB/UWJ5UEh"
.base64 "xUQB7cRDe/DsBsRDe/D8C0Ux/cRDe/D8GUUx/UQB7UEB68RDe/DoAsRDe/D4DUUx/cRDe/D4FkUx/UQB7UWJxUUxzUUh7kUxzkQB9YHDT8qcWwOZuAEAAMRi"
.base64 "IPL4RAH7RYneRSHmRAHzxEN78PMGxEN78PsLRTH+xEN78PsZRTH+RAHzQQHaxGN78PUCxGN78P0NRTH+xGN78P0WRTH+RAHzQYnuRTHGRSH1RTHFRAHrBfNv"
.base64 "LmgDgbwBAADEQijy/EQB+EWJ1UUh3UQB6MRDe/DqBsRDe/D6C0Ux/cRDe/D6GUUx/UQB6EEBwcRje/DrAsRje/D7DUUx/cRje/D7FkUx/UQB6EGJ3UEx7UUh"
.base64 "7kEx7kQB8EGBxO6Cj3REA6HQAQAAxEIw8vtFAfxFic5FIdZFAfTEQ3vw8QbEQ3vw+QtFMf7EQ3vw+RlFMf5FAfRFAeDEY3vw8ALEY3vw+A1FMf7EY3vw+BZF"
.base64 "Mf5FAfRBicZBMd5FIfVBMd1FAexBgcNvY6V4RAOZ1AEAAMRCOPL6RQH7RYnFRSHNRQHrxEN78OgGxEN78PgLRTH9xEN78PgZRTH9RQHrRAHdxEN78OwCxEN7"
.base64 "8PwNRTH9xEN78PwWRTH9RQHrRYnlQTHFRSHuQTHGRQHzQYHCFHjIhEQDkdgBAADEQlDy+UUB+kGJ7kUhxkUB8sRje/D1BsRje/D9C0Ux/sRje/D9GUUx/kUB"
.base64 "8kQB08RDe/DzAsRDe/D7DUUx/sRDe/D7FkUx/kUB8kWJ3kUx5kUh9UUx5UUB6kGBwQgCx4xEA4ncAQAAxEJg8vhFAflBid1BIe1FAenEY3vw6wbEY3vw+wtF"
.base64 "Mf3EY3vw+xlFMf1FAelEAcjEQ3vw6gLEQ3vw+g1FMf3EQ3vw+hZFMf1FAelFidVFMd1FIe5FMd5FAfFBgcD6/76QRAOB8AEAAMRiePL9RQH4QYnGQSHeRQHw"
.base64 "xGN78PAGxGN78PgLRTH+xGN78PgZRTH+RQHwRQHExEN78PECxEN78PkNRTH+xEN78PkWRTH+RQHwRYnORTHWRSH1RTHVRQHogcXrbFCkA6n0AQAAxGIY8vtE"
.base64 "Af1FieVBIcVEAe3EQ3vw7AbEQ3vw/AtFMf3EQ3vw/BlFMf1EAe1BAevEQ3vw6ALEQ3vw+A1FMf3EQ3vw+BZFMf1EAe1FicVFMc1FIe5FMc5EAfWBw/ej+b4D"
.base64 "mfgBAADEYiDy+EQB+0WJ3kUh5kQB88RDe/DzBsRDe/D7C0Ux/sRDe/D7GUUx/kQB80EB2sRje/D1AsRje/D9DUUx/sRje/D9FkUx/kQB80GJ7kUxxkUh9UUx"
.base64 "xUQB6wXyeHHGA4H8AQAAxEIo8vxEAfhFidVFId1EAejEQ3vw6gbEQ3vw+gtFMf3EQ3vw+hlFMf1EAehBAcHEY3vw6wLEY3vw+w1FMf3EY3vw+xZFMf1EAehB"
.base64 "id1BMe1FIe5BMe5EAfADBwNfBANvCEQDRwxEA08QRANXFEQDXxhEA2cciQeJXwSJbwhEiUcMRIlPEESJVxREiV8YRIlnHEiBxoAAAABIg+oC"
jmp 24f
23:
.base64 "SIPGQEiD6gE="
24:
jne 21b
20:
.base64 "SIuZAAIAAEiLqQgCAABMi6EQAgAATIupGAIAAEyLsSACAABMi7koAgAAxfh3ww=="
.size rattle_vg_rsa__vg_sha256_compress_avx2, . - rattle_vg_rsa__vg_sha256_compress_avx2

# src/internal/vg_sha256_finalize_scratch_avx2.rs  vg_sha256_finalize_scratch_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha256_finalize_scratch_avx2, @function
rattle_vg_rsa__vg_sha256_finalize_scratch_avx2:
.base64 "SImZMAIAAEiJqTgCAABMiaFAAgAATImpSAIAAEyJsVACAABMiblYAgAASIn7SYnPSInVSYn0SYn1SYPlP0G5gAAAAEUx9kmD/Tg="
jae 20f
jmp 21f
20:
.base64 "Qb4BAAAA"
21:
22:
.base64 "TInoSIPgDw=="
je 23f
.base64 "Qbo/AAAATTnVTQ9C1UaITBMgSYPFAbhAAAAATYX2"
je 25f
jmp 26f
25:
.base64 "uDgAAAA="
26:
.base64 "RTHJTCnoSIP4CA=="
jb 27f
28:
.base64 "Qbo4AAAATTnVTQ9C1U6JTBMgSYPFCEiD6AhIg/gI"
jae 28b
27:
.base64 "SIXA"
je 29f
210:
.base64 "Qbo/AAAATTnVTQ9C1UaITBMgSYPFAUiD6AE="
jne 210b
29:
.base64 "TYX2"
je 211f
jmp 212f
211:
.base64 "TIngSAHASAHASAHASA/ISIlDWA=="
212:
jmp 24f
23:
.base64 "ZkkPbsFJg/0w"
jae 213f
214:
.base64 "QbowAAAATTnVTQ9C1fNCD39EEyBmD+/ASYPFEEmD/TA="
jb 214b
213:
.base64 "TYX2"
je 215f
jmp 216f
215:
.base64 "TIngSAHASAHASAHASA/IZkgPbvhmD3P/CGYP68c="
216:
.base64 "8w9/Q1A="
24:
.base64 "SIneSIPGIEiJ37oBAAAATIn5"
call rattle_vg_rsa__vg_sha256_compress_avx2
.base64 "SIn7SYnPRTHtRTHJSYPuAQ=="
je 22b
.base64 "iwMPyIlFAItDBA/IiUUEi0MID8iJRQiLQwwPyIlFDItDEA/IiUUQi0MUD8iJRRSLQxgPyIlFGItDHA/IiUUcSYufMAIAAEmLrzgCAABNi6dAAgAATYuvSAIA"
.base64 "AE2Lt1ACAABNi79YAgAAww=="
.size rattle_vg_rsa__vg_sha256_finalize_scratch_avx2, . - rattle_vg_rsa__vg_sha256_finalize_scratch_avx2

# src/internal/vg_sha256_state_digest.rs  vg_sha256_state_digest
.p2align 6
.type rattle_vg_rsa__vg_sha256_state_digest, @function
rattle_vg_rsa__vg_sha256_state_digest:
.base64 "SYnYSYnpSIn7SIn1iwMPyIlFAItDBA/IiUUEi0MID8iJRQiLQwwPyIlFDItDEA/IiUUQi0MUD8iJRRSLQxgPyIlFGItDHA/IiUUcTInDTInNww=="
.size rattle_vg_rsa__vg_sha256_state_digest, . - rattle_vg_rsa__vg_sha256_state_digest

# table address  rattle_crypto_vg_md_hash_sha256_avx2
.p2align 6
.globl rattle_crypto_vg_md_hash_sha256_avx2
.hidden rattle_crypto_vg_md_hash_sha256_avx2
.type rattle_crypto_vg_md_hash_sha256_avx2, @function
rattle_crypto_vg_md_hash_sha256_avx2:
lea rax, [rip + rattle_vg_rsa__VG_MD_HASH_SHA256_AVX2]
ret
.size rattle_crypto_vg_md_hash_sha256_avx2, . - rattle_crypto_vg_md_hash_sha256_avx2

# src/internal/vg_sha384_init_core.rs  vg_sha384_init_core
.p2align 6
.type rattle_vg_rsa__vg_sha384_init_core, @function
rattle_vg_rsa__vg_sha384_init_core:
.base64 "SLjYngXBXZ27y0iJB0i4B9V8NiopmmJIiUcISLgX3XAwWgFZkUiJRxBIuDlZDvfY7C8VSIlHGEi4MQvA/2cmM2dIiUcgSLgRFVhoh0q0jkiJRyhIuKeP+WQN"
.base64 "LgzbSIlHMEi4pE/6vh1ItUdIiUc4ww=="
.size rattle_vg_rsa__vg_sha384_init_core, . - rattle_vg_rsa__vg_sha384_init_core

# src/internal/vg_sha512_update_scratch_avx2.rs  vg_sha512_update_scratch_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha512_update_scratch_avx2, @function
rattle_vg_rsa__vg_sha512_update_scratch_avx2:
.base64 "SYmYMAUAAEmJqDgFAABNiaBABQAATYmoSAUAAE2JsFAFAABNibhYBQAASIn7TYnHSInVSYnMSYn1SYPlfw=="
20:
.base64 "TYXt"
je 21f
.base64 "uIAAAABMKehJOcQ="
jb 23f
jmp 24f
23:
.base64 "TIng"
24:
.base64 "SSnESIP4CA=="
jb 25f
26:
.base64 "TItNAEG6eAAAAE051U0PQtVOiUwTQEiDxQhJg8UISIPoCEiD+Ag="
jae 26b
25:
.base64 "SIXA"
je 27f
28:
.base64 "RA+2TQBBun8AAABNOdVND0LVRohME0BIg8UBSYPFAUiD6AE="
jne 28b
27:
.base64 "RTH2SYH9gAAAAA=="
je 29f
jmp 210f
29:
.base64 "SIneSIPGQEUx7UG+AQAAAA=="
210:
jmp 22f
21:
.base64 "SYH8gAAAAA=="
jae 211f
.base64 "uIAAAABMKehJOcQ="
jb 213f
jmp 214f
213:
.base64 "TIng"
214:
.base64 "SSnESIP4CA=="
jb 215f
216:
.base64 "TItNAEG6eAAAAE051U0PQtVOiUwTQEiDxQhJg8UISIPoCEiD+Ag="
jae 216b
215:
.base64 "SIXA"
je 217f
218:
.base64 "RA+2TQBBun8AAABNOdVND0LVRohME0BIg8UBSYPFAUiD6AE="
jne 218b
217:
.base64 "RTH2SYH9gAAAAA=="
je 219f
jmp 220f
219:
.base64 "SIneSIPGQEUx7UG+AQAAAA=="
220:
jmp 212f
211:
.base64 "SInuTIngSIPgf02J5kkpxkwB9UmJxEnB7gc="
212:
22:
.base64 "TYX2"
jne 221f
jmp 222f
221:
.base64 "SInfTInyTIn5"
call rattle_vg_rsa__vg_sha512_compress_avx2
.base64 "SIn7SYnP"
222:
.base64 "TYX2"
jne 20b
.base64 "SYufMAUAAEmLrzgFAABNi6dABQAATYuvSAUAAE2Lt1AFAABNi79YBQAAww=="
.size rattle_vg_rsa__vg_sha512_update_scratch_avx2, . - rattle_vg_rsa__vg_sha512_update_scratch_avx2

# src/internal/vg_sha512_compress_avx2.rs  vg_sha512_compress_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha512_compress_avx2, @function
rattle_vg_rsa__vg_sha512_compress_avx2:
.base64 "SImZAAUAAEiJqQgFAABMiaEQBQAATImpGAUAAEyJsegEAABMibnwBAAASLgHBgUEAwIBAMRh+W7gSLgPDg0MCwoJCMRh+W7oxEEZbOXEQx045AFI98IBAAAA"
jne 20f
jmp 21f
20:
.base64 "SYn3xMF6bwfFem8uxMN9OMUBxMJ9AMTF/n8BxMF6b08QxXpvbhDEw3U4zQHEwnUAzMX+f0kgxMF6b1cgxXpvbiDEw2041QHEwm0A1MX+f1FAxMF6b18wxXpv"
.base64 "bjDEw2U43QHEwmUA3MX+f1lgxMF6b2dAxXpvbkDEw1045QHEwl0A5MX+f6GAAAAAxMF6b29QxXpvblDEw1U47QHEwlUA7MX+f6mgAAAAxMF6b3dgxXpvbmDE"
.base64 "w0049QHEwk0A9MX+f7HAAAAAxMF6b39wxXpvbnDEw0U4/QHEwkUA/MX+f7ngAAAASIsHSItfCEiLbxBMi0cYTItPIEyLVyhMi18wTItnOEmJ3Ukx7UiJsSAF"
.base64 "AABIiZEoBQAA"
lea rsi, [rip + rattle_vg_rsa__VG_SHA512_K]
.base64 "MdI="
22:
.base64 "xGN1D8AITAMkFkwDYRBNic7EY1UPzAhNIdbEQrDy+8W11MBNAf5NAfTEwS1z0AHEQ/vw8Q7EQ/vw+RLEwSVz8D9NMf7EQ/vw+SnEQS3v000x/k0B9E0B4MTB"
.base64 "JXPQCMRj+/DwHMRj+/D4IsRBLe/TTTH+xGP78PgnxMElc/A4TTH+TQH0xEEt79NJicZJMd7EwSVz0AdNIfVJMd3EQS3v000B7EwDXBYITANZGMWt1MBNicVN"
.base64 "Ic3FrXPXE8RCuPL6TQH9xaVz9y1NAevEQ/vw6A7EQS3v08RD+/D4Ek0x/cWlc9c9xEP78PgpTTH9xEEt79NNAetMAd3EQ/vw7BzFpXP3A8RD+/D8Ik0x/cRB"
.base64 "Le/TxEP78PwnTTH9xaVz1wZNAetNieXEQS3v00kxxU0h7sWt1MBJMcZNAfPF/n8BxGNtD8EITANUFhBMA1EwSYnuxGNND80ITSHGxELQ8vnFtdTJTQH+TQHy"
.base64 "xMEtc9ABxGP78PUOxGP78P0SxMElc/A/TTH+xGP78P0pxEEt79NNMf5NAfJMAdPEwSVz0AjEQ/vw8xzEQ/vw+yLEQS3v000x/sRD+/D7J8TBJXPwOE0x/k0B"
.base64 "8sRBLe/TTYneTTHmxMElc9AHTSH1TTHlxEEt79NNAepMA0wWGEwDSTjFrdTJSYndSSHtxa1z0BPEQuDy+E0B/cWlc/AtTQHpxGP78OsOxEEt79PEY/vw+xJN"
.base64 "Mf3FpXPQPcRj+/D7KU0x/cRBLe/TTQHpTAHIxEP78OocxaVz8APEQ/vw+iJNMf3EQS3v08RD+/D6J00x/cWlc9AGTQHpTYnVxEEt79NNMd1NIe7FrdTJTTHe"
.base64 "TQHxxf5/SSDEY2UPwghMA0QWIEwDQVBJicbEY0UPzghJId7EYvjy/cW11NJNAf5NAfDEwS1z0AHEY/vw8A7EY/vw+BLEwSVz8D9NMf7EY/vw+CnEQS3v000x"
.base64 "/k0B8E0BxMTBJXPQCMRD+/DxHMRD+/D5IsRBLe/TTTH+xEP78PknxMElc/A4TTH+TQHwxEEt79NNic5NMdbEwSVz0AdNIfVNMdXEQS3v000B6EgDbBYoSANp"
.base64 "WMWt1NJNieVJIcXFrXPRE8RimPL7TQH9xaVz8S1MAe3EQ/vw7A7EQS3v08RD+/D8Ek0x/cWlc9E9xEP78PwpTTH9xEEt79NMAe1JAevEQ/vw6BzFpXPxA8RD"
.base64 "+/D4Ik0x/cRBLe/TxEP78PgnTTH9xaVz0QZMAe1NicXEQS3v000xzU0h7sWt1NJNMc5MAfXF/n9RQMRjXQ/DCEgDXBYwSANZcE2J3sRjfQ/PCE0h5sRioPL4"
.base64 "xbXU200B/kwB88TBLXPQAcRD+/DzDsRD+/D7EsTBJXPwP00x/sRD+/D7KcRBLe/TTTH+TAHzSQHaxMElc9AIxGP78PUcxGP78P0ixEEt79NNMf7EY/vw/SfE"
.base64 "wSVz8DhNMf5MAfPEQS3v00mJ7k0xxsTBJXPQB00h9U0xxcRBLe/TTAHrSANEFjhIA0F4xa3U202J1U0h3cWtc9ITxEKo8vxNAf3FpXPyLUwB6MRD+/DqDsRB"
.base64 "Le/TxEP78PoSTTH9xaVz0j3EQ/vw+ilNMf3EQS3v00wB6EkBwcRj+/DrHMWlc/IDxGP78PsiTTH9xEEt79PEY/vw+ydNMf3FpXPSBkwB6EmJ3cRBLe/TSTHt"
.base64 "TSHuxa3U20kx7kwB8MX+f1lgxGNVD8QITANkFkBMA6GQAAAATYnOxGN1D8gITSHWxEKw8vvFtdTkTQH+TQH0xMEtc9ABxEP78PEOxEP78PkSxMElc/A/TTH+"
.base64 "xEP78PkpxEEt79NNMf5NAfRNAeDEwSVz0AjEY/vw8BzEY/vw+CLEQS3v000x/sRj+/D4J8TBJXPwOE0x/k0B9MRBLe/TSYnGSTHexMElc9AHTSH1STHdxEEt"
.base64 "79NNAexMA1wWSEwDmZgAAADFrdTkTYnFTSHNxa1z0xPEQrjy+k0B/cWlc/MtTQHrxEP78OgOxEEt79PEQ/vw+BJNMf3FpXPTPcRD+/D4KU0x/cRBLe/TTQHr"
.base64 "TAHdxEP78OwcxaVz8wPEQ/vw/CJNMf3EQS3v08RD+/D8J00x/cWlc9MGTQHrTYnlxEEt79NJMcVNIe7FrdTkSTHGTQHzxf5/oYAAAADEY00PxQhMA1QWUEwD"
.base64 "kbAAAABJie7EY20PyQhNIcbEQtDy+cW11O1NAf5NAfLEwS1z0AHEY/vw9Q7EY/vw/RLEwSVz8D9NMf7EY/vw/SnEQS3v000x/k0B8kwB08TBJXPQCMRD+/Dz"
.base64 "HMRD+/D7IsRBLe/TTTH+xEP78PsnxMElc/A4TTH+TQHyxEEt79NNid5NMebEwSVz0AdNIfVNMeXEQS3v000B6kwDTBZYTAOJuAAAAMWt1O1Jid1JIe3FrXPU"
.base64 "E8RC4PL4TQH9xaVz9C1NAenEY/vw6w7EQS3v08Rj+/D7Ek0x/cWlc9Q9xGP78PspTTH9xEEt79NNAelMAcjEQ/vw6hzFpXP0A8RD+/D6Ik0x/cRBLe/TxEP7"
.base64 "8PonTTH9xaVz1AZNAelNidXEQS3v000x3U0h7sWt1O1NMd5NAfHF/n+poAAAAMRjRQ/GCEwDRBZgTAOB0AAAAEmJxsRjZQ/KCEkh3sRi+PL9xbXU9k0B/k0B"
.base64 "8MTBLXPQAcRj+/DwDsRj+/D4EsTBJXPwP00x/sRj+/D4KcRBLe/TTTH+TQHwTQHExMElc9AIxEP78PEcxEP78PkixEEt79NNMf7EQ/vw+SfEwSVz8DhNMf5N"
.base64 "AfDEQS3v002Jzk0x1sTBJXPQB00h9U0x1cRBLe/TTQHoSANsFmhIA6nYAAAAxa3U9k2J5UkhxcWtc9UTxGKY8vtNAf3FpXP1LUwB7cRD+/DsDsRBLe/TxEP7"
.base64 "8PwSTTH9xaVz1T3EQ/vw/ClNMf3EQS3v00wB7UkB68RD+/DoHMWlc/UDxEP78PgiTTH9xEEt79PEQ/vw+CdNMf3FpXPVBkwB7U2JxcRBLe/TTTHNTSHuxa3U"
.base64 "9k0xzkwB9cX+f7HAAAAAxGN9D8cISANcFnBIA5nwAAAATYnexGNdD8sITSHmxGKg8vjFtdT/TQH+TAHzxMEtc9ABxEP78PMOxEP78PsSxMElc/A/TTH+xEP7"
.base64 "8PspxEEt79NNMf5MAfNJAdrEwSVz0AjEY/vw9RzEY/vw/SLEQS3v000x/sRj+/D9J8TBJXPwOE0x/kwB88RBLe/TSYnuTTHGxMElc9AHTSH1TTHFxEEt79NM"
.base64 "AetIA0QWeEgDgfgAAADFrdT/TYnVTSHdxa1z1hPEQqjy/E0B/cWlc/YtTAHoxEP78OoOxEEt79PEQ/vw+hJNMf3FpXPWPcRD+/D6KU0x/cRBLe/TTAHoSQHB"
.base64 "xGP78OscxaVz9gPEY/vw+yJNMf3EQS3v08Rj+/D7J00x/cWlc9YGTAHoSYndxEEt79NJMe1NIe7FrdT/STHuTAHwxf5/ueAAAABIgcKAAAAASIH6gAIAAA=="
jne 22b
.base64 "SIuxIAUAAEiLkSgFAABIAwdIA18ISANvEEwDRxhMA08gTANXKEwDXzBMA2c4SIkHSIlfCEiJbxBMiUcYTIlPIEyJVyhMiV8wTIlnOEiBxoAAAABIg+oB"
21:
.base64 "SIXS"
je 23f
24:
.base64 "SYn3SYHHgAAAAMTBem8HxXpvLsTDfTjFAcTCfQDExf5/AcTBem9PEMV6b24QxMN1OM0BxMJ1AMzF/n9JIMTBem9XIMV6b24gxMNtONUBxMJtANTF/n9RQMTB"
.base64 "em9fMMV6b24wxMNlON0BxMJlANzF/n9ZYMTBem9nQMV6b25AxMNdOOUBxMJdAOTF/n+hgAAAAMTBem9vUMV6b25QxMNVOO0BxMJVAOzF/n+poAAAAMTBem93"
.base64 "YMV6b25gxMNNOPUBxMJNAPTF/n+xwAAAAMTBem9/cMV6b25wxMNFOP0BxMJFAPzF/n+54AAAAEiLB0iLXwhIi28QTItHGEyLTyBMi1coTItfMEyLZzhJid1J"
.base64 "Me1IibEgBQAASImRKAUAAA=="
lea rsi, [rip + rattle_vg_rsa__VG_SHA512_K]
.base64 "MdI="
25:
.base64 "ScfGAAIAAEw58kwPQvLEoXp/hDEAAQAAxKF6f4wxEAEAAMShen+UMSABAADEoXp/nDEwAQAAxKF6f6QxQAEAAMShen+sMVABAADEoXp/tDFgAQAAxKF6f7wx"
.base64 "cAEAAMRjdQ/ACEwDJBZMA2EQTYnOxGNVD8wITSHWxEKw8vvFtdTATQH+TQH0xMEtc9ABxEP78PEOxEP78PkSxMElc/A/TTH+xEP78PkpxEEt79NNMf5NAfRN"
.base64 "AeDEwSVz0AjEY/vw8BzEY/vw+CLEQS3v000x/sRj+/D4J8TBJXPwOE0x/k0B9MRBLe/TSYnGSTHexMElc9AHTSH1STHdxEEt79NNAexMA1wWCEwDWRjFrdTA"
.base64 "TYnFTSHNxa1z1xPEQrjy+k0B/cWlc/ctTQHrxEP78OgOxEEt79PEQ/vw+BJNMf3FpXPXPcRD+/D4KU0x/cRBLe/TTQHrTAHdxEP78OwcxaVz9wPEQ/vw/CJN"
.base64 "Mf3EQS3v08RD+/D8J00x/cWlc9cGTQHrTYnlxEEt79NJMcVNIe7FrdTASTHGTQHzxf5/AcRjbQ/BCEwDVBYQTANRMEmJ7sRjTQ/NCE0hxsRC0PL5xbXUyU0B"
.base64 "/k0B8sTBLXPQAcRj+/D1DsRj+/D9EsTBJXPwP00x/sRj+/D9KcRBLe/TTTH+TQHyTAHTxMElc9AIxEP78PMcxEP78PsixEEt79NNMf7EQ/vw+yfEwSVz8DhN"
.base64 "Mf5NAfLEQS3v002J3k0x5sTBJXPQB00h9U0x5cRBLe/TTQHqTANMFhhMA0k4xa3UyUmJ3Ukh7cWtc9ATxELg8vhNAf3FpXPwLU0B6cRj+/DrDsRBLe/TxGP7"
.base64 "8PsSTTH9xaVz0D3EY/vw+ylNMf3EQS3v000B6UwByMRD+/DqHMWlc/ADxEP78PoiTTH9xEEt79PEQ/vw+idNMf3FpXPQBk0B6U2J1cRBLe/TTTHdTSHuxa3U"
.base64 "yU0x3k0B8cX+f0kgxGNlD8IITANEFiBMA0FQSYnGxGNFD84ISSHexGL48v3FtdTSTQH+TQHwxMEtc9ABxGP78PAOxGP78PgSxMElc/A/TTH+xGP78PgpxEEt"
.base64 "79NNMf5NAfBNAcTEwSVz0AjEQ/vw8RzEQ/vw+SLEQS3v000x/sRD+/D5J8TBJXPwOE0x/k0B8MRBLe/TTYnOTTHWxMElc9AHTSH1TTHVxEEt79NNAehIA2wW"
.base64 "KEgDaVjFrdTSTYnlSSHFxa1z0RPEYpjy+00B/cWlc/EtTAHtxEP78OwOxEEt79PEQ/vw/BJNMf3FpXPRPcRD+/D8KU0x/cRBLe/TTAHtSQHrxEP78OgcxaVz"
.base64 "8QPEQ/vw+CJNMf3EQS3v08RD+/D4J00x/cWlc9EGTAHtTYnFxEEt79NNMc1NIe7FrdTSTTHOTAH1xf5/UUDEY10PwwhIA1wWMEgDWXBNid7EY30PzwhNIebE"
.base64 "YqDy+MW11NtNAf5MAfPEwS1z0AHEQ/vw8w7EQ/vw+xLEwSVz8D9NMf7EQ/vw+ynEQS3v000x/kwB80kB2sTBJXPQCMRj+/D1HMRj+/D9IsRBLe/TTTH+xGP7"
.base64 "8P0nxMElc/A4TTH+TAHzxEEt79NJie5NMcbEwSVz0AdNIfVNMcXEQS3v00wB60gDRBY4SANBeMWt1NtNidVNId3FrXPSE8RCqPL8TQH9xaVz8i1MAejEQ/vw"
.base64 "6g7EQS3v08RD+/D6Ek0x/cWlc9I9xEP78PopTTH9xEEt79NMAehJAcHEY/vw6xzFpXPyA8Rj+/D7Ik0x/cRBLe/TxGP78PsnTTH9xaVz0gZMAehJid3EQS3v"
.base64 "00kx7U0h7sWt1NtJMe5MAfDF/n9ZYMRjVQ/ECEwDZBZATAOhkAAAAE2JzsRjdQ/ICE0h1sRCsPL7xbXU5E0B/k0B9MTBLXPQAcRD+/DxDsRD+/D5EsTBJXPw"
.base64 "P00x/sRD+/D5KcRBLe/TTTH+TQH0TQHgxMElc9AIxGP78PAcxGP78PgixEEt79NNMf7EY/vw+CfEwSVz8DhNMf5NAfTEQS3v00mJxkkx3sTBJXPQB00h9Ukx"
.base64 "3cRBLe/TTQHsTANcFkhMA5mYAAAAxa3U5E2JxU0hzcWtc9MTxEK48vpNAf3FpXPzLU0B68RD+/DoDsRBLe/TxEP78PgSTTH9xaVz0z3EQ/vw+ClNMf3EQS3v"
.base64 "000B60wB3cRD+/DsHMWlc/MDxEP78PwiTTH9xEEt79PEQ/vw/CdNMf3FpXPTBk0B602J5cRBLe/TSTHFTSHuxa3U5Ekxxk0B88X+f6GAAAAAxGNND8UITANU"
.base64 "FlBMA5GwAAAASYnuxGNtD8kITSHGxELQ8vnFtdTtTQH+TQHyxMEtc9ABxGP78PUOxGP78P0SxMElc/A/TTH+xGP78P0pxEEt79NNMf5NAfJMAdPEwSVz0AjE"
.base64 "Q/vw8xzEQ/vw+yLEQS3v000x/sRD+/D7J8TBJXPwOE0x/k0B8sRBLe/TTYneTTHmxMElc9AHTSH1TTHlxEEt79NNAepMA0wWWEwDibgAAADFrdTtSYndSSHt"
.base64 "xa1z1BPEQuDy+E0B/cWlc/QtTQHpxGP78OsOxEEt79PEY/vw+xJNMf3FpXPUPcRj+/D7KU0x/cRBLe/TTQHpTAHIxEP78OocxaVz9APEQ/vw+iJNMf3EQS3v"
.base64 "08RD+/D6J00x/cWlc9QGTQHpTYnVxEEt79NNMd1NIe7FrdTtTTHeTQHxxf5/qaAAAADEY0UPxghMA0QWYEwDgdAAAABJicbEY2UPyghJId7EYvjy/cW11PZN"
.base64 "Af5NAfDEwS1z0AHEY/vw8A7EY/vw+BLEwSVz8D9NMf7EY/vw+CnEQS3v000x/k0B8E0BxMTBJXPQCMRD+/DxHMRD+/D5IsRBLe/TTTH+xEP78PknxMElc/A4"
.base64 "TTH+TQHwxEEt79NNic5NMdbEwSVz0AdNIfVNMdXEQS3v000B6EgDbBZoSAOp2AAAAMWt1PZNieVJIcXFrXPVE8RimPL7TQH9xaVz9S1MAe3EQ/vw7A7EQS3v"
.base64 "08RD+/D8Ek0x/cWlc9U9xEP78PwpTTH9xEEt79NMAe1JAevEQ/vw6BzFpXP1A8RD+/D4Ik0x/cRBLe/TxEP78PgnTTH9xaVz1QZMAe1NicXEQS3v000xzU0h"
.base64 "7sWt1PZNMc5MAfXF/n+xwAAAAMRjfQ/HCEgDXBZwSAOZ8AAAAE2J3sRjXQ/LCE0h5sRioPL4xbXU/00B/kwB88TBLXPQAcRD+/DzDsRD+/D7EsTBJXPwP00x"
.base64 "/sRD+/D7KcRBLe/TTTH+TAHzSQHaxMElc9AIxGP78PUcxGP78P0ixEEt79NNMf7EY/vw/SfEwSVz8DhNMf5MAfPEQS3v00mJ7k0xxsTBJXPQB00h9U0xxcRB"
.base64 "Le/TTAHrSANEFnhIA4H4AAAAxa3U/02J1U0h3cWtc9YTxEKo8vxNAf3FpXP2LUwB6MRD+/DqDsRBLe/TxEP78PoSTTH9xaVz1j3EQ/vw+ilNMf3EQS3v00wB"
.base64 "6EkBwcRj+/DrHMWlc/YDxGP78PsiTTH9xEEt79PEY/vw+ydNMf3FpXPWBkwB6EmJ3cRBLe/TSTHtTSHuxa3U/0kx7kwB8MX+f7ngAAAASIHCgAAAAEiB+oAC"
.base64 "AAA="
jne 25b
.base64 "SIuxIAUAAEiLkSgFAABIAwdIA18ISANvEEwDRxhMA08gTANXKEwDXzBMA2c4SIkHSIlfCEiJbxBMiUcYTIlPIEyJVyhMiV8wTIlnOEmJ3Ukx7UiJsSAFAABI"
.base64 "iZEoBQAA"
lea rsi, [rip + rattle_vg_rsa__VG_SHA512_K]
.base64 "MdI="
26:
.base64 "TAMkFkwDpBEAAQAATYnOTSHWxEKw8vtNAf5NAfTEQ/vw8Q7EQ/vw+RJNMf7EQ/vw+SlNMf5NAfRNAeDEY/vw8BzEY/vw+CJNMf7EY/vw+CdNMf5NAfRJicZJ"
.base64 "Md5NIfVJMd1NAexMA1wWCEwDnBEIAQAATYnFTSHNxEK48vpNAf1NAevEQ/vw6A7EQ/vw+BJNMf3EQ/vw+ClNMf1NAetMAd3EQ/vw7BzEQ/vw/CJNMf3EQ/vw"
.base64 "/CdNMf1NAetNieVJMcVNIe5JMcZNAfNMA1QWEEwDlBEQAQAASYnuTSHGxELQ8vlNAf5NAfLEY/vw9Q7EY/vw/RJNMf7EY/vw/SlNMf5NAfJMAdPEQ/vw8xzE"
.base64 "Q/vw+yJNMf7EQ/vw+ydNMf5NAfJNid5NMeZNIfVNMeVNAepMA0wWGEwDjBEYAQAASYndSSHtxELg8vhNAf1NAenEY/vw6w7EY/vw+xJNMf3EY/vw+ylNMf1N"
.base64 "AelMAcjEQ/vw6hzEQ/vw+iJNMf3EQ/vw+idNMf1NAelNidVNMd1NIe5NMd5NAfFMA0QWIEwDhBEgAQAASYnGSSHexGL48v1NAf5NAfDEY/vw8A7EY/vw+BJN"
.base64 "Mf7EY/vw+ClNMf5NAfBNAcTEQ/vw8RzEQ/vw+SJNMf7EQ/vw+SdNMf5NAfBNic5NMdZNIfVNMdVNAehIA2wWKEgDrBEoAQAATYnlSSHFxGKY8vtNAf1MAe3E"
.base64 "Q/vw7A7EQ/vw/BJNMf3EQ/vw/ClNMf1MAe1JAevEQ/vw6BzEQ/vw+CJNMf3EQ/vw+CdNMf1MAe1NicVNMc1NIe5NMc5MAfVIA1wWMEgDnBEwAQAATYneTSHm"
.base64 "xGKg8vhNAf5MAfPEQ/vw8w7EQ/vw+xJNMf7EQ/vw+ylNMf5MAfNJAdrEY/vw9RzEY/vw/SJNMf7EY/vw/SdNMf5MAfNJie5NMcZNIfVNMcVMAetIA0QWOEgD"
.base64 "hBE4AQAATYnVTSHdxEKo8vxNAf1MAejEQ/vw6g7EQ/vw+hJNMf3EQ/vw+ilNMf1MAehJAcHEY/vw6xzEY/vw+yJNMf3EY/vw+ydNMf1MAehJid1JMe1NIe5J"
.base64 "Me5MAfBMA2QWQEwDpBFAAQAATYnOTSHWxEKw8vtNAf5NAfTEQ/vw8Q7EQ/vw+RJNMf7EQ/vw+SlNMf5NAfRNAeDEY/vw8BzEY/vw+CJNMf7EY/vw+CdNMf5N"
.base64 "AfRJicZJMd5NIfVJMd1NAexMA1wWSEwDnBFIAQAATYnFTSHNxEK48vpNAf1NAevEQ/vw6A7EQ/vw+BJNMf3EQ/vw+ClNMf1NAetMAd3EQ/vw7BzEQ/vw/CJN"
.base64 "Mf3EQ/vw/CdNMf1NAetNieVJMcVNIe5JMcZNAfNMA1QWUEwDlBFQAQAASYnuTSHGxELQ8vlNAf5NAfLEY/vw9Q7EY/vw/RJNMf7EY/vw/SlNMf5NAfJMAdPE"
.base64 "Q/vw8xzEQ/vw+yJNMf7EQ/vw+ydNMf5NAfJNid5NMeZNIfVNMeVNAepMA0wWWEwDjBFYAQAASYndSSHtxELg8vhNAf1NAenEY/vw6w7EY/vw+xJNMf3EY/vw"
.base64 "+ylNMf1NAelMAcjEQ/vw6hzEQ/vw+iJNMf3EQ/vw+idNMf1NAelNidVNMd1NIe5NMd5NAfFMA0QWYEwDhBFgAQAASYnGSSHexGL48v1NAf5NAfDEY/vw8A7E"
.base64 "Y/vw+BJNMf7EY/vw+ClNMf5NAfBNAcTEQ/vw8RzEQ/vw+SJNMf7EQ/vw+SdNMf5NAfBNic5NMdZNIfVNMdVNAehIA2wWaEgDrBFoAQAATYnlSSHFxGKY8vtN"
.base64 "Af1MAe3EQ/vw7A7EQ/vw/BJNMf3EQ/vw/ClNMf1MAe1JAevEQ/vw6BzEQ/vw+CJNMf3EQ/vw+CdNMf1MAe1NicVNMc1NIe5NMc5MAfVIA1wWcEgDnBFwAQAA"
.base64 "TYneTSHmxGKg8vhNAf5MAfPEQ/vw8w7EQ/vw+xJNMf7EQ/vw+ylNMf5MAfNJAdrEY/vw9RzEY/vw/SJNMf7EY/vw/SdNMf5MAfNJie5NMcZNIfVNMcVMAetI"
.base64 "A0QWeEgDhBF4AQAATYnVTSHdxEKo8vxNAf1MAejEQ/vw6g7EQ/vw+hJNMf3EQ/vw+ilNMf1MAehJAcHEY/vw6xzEY/vw+yJNMf3EY/vw+ydNMf1MAehJid1J"
.base64 "Me1NIe5JMe5MAfBIgcKAAAAASIH6gAIAAA=="
jne 26b
.base64 "SIuxIAUAAEiLkSgFAABIAwdIA18ISANvEEwDRxhMA08gTANXKEwDXzBMA2c4SIkHSIlfCEiJbxBMiUcYTIlPIEyJVyhMiV8wTIlnOEiBxgABAABIg+oC"
jne 24b
.base64 "xfh3Zg/vwPMPf4EAAQAA8w9/gRABAADzD3+BIAEAAPMPf4EwAQAA8w9/gUABAADzD3+BUAEAAPMPf4FgAQAA8w9/gXABAADzD3+BgAEAAPMPf4GQAQAA8w9/"
.base64 "gaABAADzD3+BsAEAAPMPf4HAAQAA8w9/gdABAADzD3+B4AEAAPMPf4HwAQAA8w9/gQACAADzD3+BEAIAAPMPf4EgAgAA8w9/gTACAADzD3+BQAIAAPMPf4FQ"
.base64 "AgAA8w9/gWACAADzD3+BcAIAAPMPf4GAAgAA8w9/gZACAADzD3+BoAIAAPMPf4GwAgAA8w9/gcACAADzD3+B0AIAAPMPf4HgAgAA8w9/gfACAADzD3+BAAMA"
.base64 "APMPf4EQAwAA8w9/gSADAADzD3+BMAMAAPMPf4FAAwAA8w9/gVADAADzD3+BYAMAAPMPf4FwAwAA"
23:
.base64 "SIuZAAUAAEiLqQgFAABMi6EQBQAATIupGAUAAEyLsegEAABMi7nwBAAAxfh3ww=="
.size rattle_vg_rsa__vg_sha512_compress_avx2, . - rattle_vg_rsa__vg_sha512_compress_avx2

# src/internal/vg_sha512_finalize_scratch_avx2.rs  vg_sha512_finalize_scratch_avx2
.p2align 6
.type rattle_vg_rsa__vg_sha512_finalize_scratch_avx2, @function
rattle_vg_rsa__vg_sha512_finalize_scratch_avx2:
.base64 "SImZMAUAAEiJqTgFAABMiaFABQAATImpSAUAAEyJsVAFAABMiblYBQAASIn7SYnPSInVSYn0SYn1SYPlf0G5gAAAAEUx9kmD/XA="
jae 20f
jmp 21f
20:
.base64 "Qb4BAAAA"
21:
22:
.base64 "TInoSIPgDw=="
je 23f
.base64 "Qbp/AAAATTnVTQ9C1UaITBNASYPFAbiAAAAATYX2"
je 25f
jmp 26f
25:
.base64 "uHAAAAA="
26:
.base64 "RTHJTCnoSIP4CA=="
jb 27f
28:
.base64 "Qbp4AAAATTnVTQ9C1U6JTBNASYPFCEiD6AhIg/gI"
jae 28b
27:
.base64 "SIXA"
je 29f
210:
.base64 "Qbp/AAAATTnVTQ9C1UaITBNASYPFAUiD6AE="
jne 210b
29:
.base64 "TYX2"
je 211f
jmp 212f
211:
.base64 "TIngSMHoPUgPyEiJg7AAAABMieBIAcBIAcBIAcBID8hIiYO4AAAA"
212:
jmp 24f
23:
.base64 "ZkkPbsFJg/1w"
jae 213f
214:
.base64 "QbpwAAAATTnVTQ9C1fNCD39EE0BmD+/ASYPFEEmD/XA="
jb 214b
213:
.base64 "TYX2"
je 215f
jmp 216f
215:
.base64 "TIngSMHoPUgPyGZID274TIngSAHASAHASAHASA/IZkwPbsBmQQ9s+GYP68c="
216:
.base64 "8w9/g7AAAAA="
24:
.base64 "SIneSIPGQEiJ37oBAAAATIn5"
call rattle_vg_rsa__vg_sha512_compress_avx2
.base64 "SIn7SYnPRTHtRTHJSYPuAQ=="
je 22b
.base64 "SIsDSA/ISIlFAEiLQwhID8hIiUUISItDEEgPyEiJRRBIi0MYSA/ISIlFGEiLQyBID8hIiUUgSItDKEgPyEiJRShIi0MwSA/ISIlFMEiLQzhID8hIiUU4SYuf"
.base64 "MAUAAEmLrzgFAABNi6dABQAATYuvSAUAAE2Lt1AFAABNi79YBQAAww=="
.size rattle_vg_rsa__vg_sha512_finalize_scratch_avx2, . - rattle_vg_rsa__vg_sha512_finalize_scratch_avx2

# src/internal/vg_sha512_state_digest.rs  vg_sha512_state_digest
.p2align 6
.type rattle_vg_rsa__vg_sha512_state_digest, @function
rattle_vg_rsa__vg_sha512_state_digest:
.base64 "SYnYSYnpSIn7SIn1SIsDSA/ISIlFAEiLQwhID8hIiUUISItDEEgPyEiJRRBIi0MYSA/ISIlFGEiLQyBID8hIiUUgSItDKEgPyEiJRShIi0MwSA/ISIlFMEiL"
.base64 "QzhID8hIiUU4TInDTInNww=="
.size rattle_vg_rsa__vg_sha512_state_digest, . - rattle_vg_rsa__vg_sha512_state_digest

# table address  rattle_crypto_vg_md_hash_sha384_avx2
.p2align 6
.globl rattle_crypto_vg_md_hash_sha384_avx2
.hidden rattle_crypto_vg_md_hash_sha384_avx2
.type rattle_crypto_vg_md_hash_sha384_avx2, @function
rattle_crypto_vg_md_hash_sha384_avx2:
lea rax, [rip + rattle_vg_rsa__VG_MD_HASH_SHA384_AVX2]
ret
.size rattle_crypto_vg_md_hash_sha384_avx2, . - rattle_crypto_vg_md_hash_sha384_avx2

# src/internal/vg_sha512_init_core.rs  vg_sha512_init_core
.p2align 6
.type rattle_vg_rsa__vg_sha512_init_core, @function
rattle_vg_rsa__vg_sha512_init_core:
.base64 "SLgIybzzZ+YJakiJB0i4O6fKhIWuZ7tIiUcISLgr+JT+cvNuPEiJRxBIuPE2HV869U+lSIlHGEi40YLmrX9SDlFIiUcgSLgfbD4rjGgFm0iJRyhIuGu9Qfur"
.base64 "2YMfSIlHMEi4eSF+ExnN4FtIiUc4ww=="
.size rattle_vg_rsa__vg_sha512_init_core, . - rattle_vg_rsa__vg_sha512_init_core

# table address  rattle_crypto_vg_md_hash_sha512_avx2
.p2align 6
.globl rattle_crypto_vg_md_hash_sha512_avx2
.hidden rattle_crypto_vg_md_hash_sha512_avx2
.type rattle_crypto_vg_md_hash_sha512_avx2, @function
rattle_crypto_vg_md_hash_sha512_avx2:
lea rax, [rip + rattle_vg_rsa__VG_MD_HASH_SHA512_AVX2]
ret
.size rattle_crypto_vg_md_hash_sha512_avx2, . - rattle_crypto_vg_md_hash_sha512_avx2

# src/internal/vg_rsa_mont_mul.rs  vg_rsa_mont_mul
.p2align 6
.type rattle_vg_rsa__vg_rsa_mont_mul, @function
rattle_vg_rsa__vg_rsa_mont_mul:
.base64 "idKJyUWJwGZMD27DZkwPbs1mTQ9u1GZND27dZk0PbuZmTQ9u70iLXNdATItcz0BOi0zHQEyLV0BMi0dQTItnMEyLfzhIi3dYTTnL"
je 20f
.base64 "McBFMfY="
22:
.base64 "S4kE8EmDxgFNOeY="
jne 22b
.base64 "S4kE4EuJROAIRTHt"
23:
.base64 "S4sM6zHtRTH2"
24:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 24b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
25:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 25b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 23b
.base64 "Me1FMfY="
26:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 26b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
27:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 27b
jmp 21f
20:
.base64 "ZkwPbvNmTQ9u/2ZJD27EZkkPbshmSQ9u0mZID27eTInjSYPAEDHASInZSAHJSIPBAkUx9g=="
28:
.base64 "S4kE8EmDxgFJOc4="
jne 28b
.base64 "SYnavQEAAABJg8AI"
29:
.base64 "SYsU6UmJ1THJRTH2"
210:
.base64 "S4sE8Un35UsDBPBIg9IASAHISIPSAEuJBPBIidFJg8YBSTnu"
jne 210b
.base64 "TInqS4kM8EmDwAhIg8UBTDnV"
jne 29b
.base64 "ZkkPfshJg8AQZkkPfsJFMf8x7UUx9g=="
211:
.base64 "SYsU6U+LHPBPi2TwCEiJ0EiJ1kj35jHbTQHbTRHkSIPTAEkBw0kR1EiD0wBNAftJg9QASIPTAEiJ8k+JHPBPiWTwCEmJ30iDxQFJg8YCTDnV"
jne 211b
.base64 "ZkkPftFmSA9+xUUx0g=="
212:
.base64 "ZkwPfvhJixBID6/QSYnVMclFMfY="
213:
.base64 "S4sE8Un35UsDBPBIg9IASAHISIPSAEuJBPBIidFJg8YBSTnu"
jne 213b
.base64 "TInqS4sE8DH2SAHISIPWAEwB0EiD1gBLiQTwSYnySYPACGZID37YSTnA"
jne 212b
.base64 "TYkU6DHASYlE6AhmSQ9+xGZID37OZkkPftJmTA9+8zHtRTH2"
214:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 214b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
215:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 215b
21:
.base64 "ZkwPfsNmTA9+zWZND37UZk0Pft1mTQ9+5mZND37vww=="
.size rattle_vg_rsa__vg_rsa_mont_mul, . - rattle_vg_rsa__vg_rsa_mont_mul

# src/internal/vg_rsa_load_be.rs  vg_rsa_load_be
.p2align 6
.type rattle_vg_rsa__vg_rsa_load_be, @function
rattle_vg_rsa__vg_rsa_load_be:
.base64 "McBIicpJifY="
20:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 21f
jmp 22f
21:
.base64 "SInVSMHtA0iJBOsxwA=="
22:
.base64 "SIXS"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_load_be, . - rattle_vg_rsa__vg_rsa_load_be

# src/internal/vg_rsa_zero_arr_1.rs  vg_rsa_zero_arr_1
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_arr_1, @function
rattle_vg_rsa__vg_rsa_zero_arr_1:
.base64 "TItHSEyLZzAxwEUx9g=="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_arr_1, . - rattle_vg_rsa__vg_rsa_zero_arr_1

# src/internal/vg_rsa_lt_words.rs  vg_rsa_lt_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_lt_words, @function
rattle_vg_rsa__vg_rsa_lt_words:
.base64 "RTH2"
20:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_lt_words, . - rattle_vg_rsa__vg_rsa_lt_words

# src/internal/vg_rsa_zero_arr_6.rs  vg_rsa_zero_arr_6
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_arr_6, @function
rattle_vg_rsa__vg_rsa_zero_arr_6:
.base64 "TItHcEyLZzAxwEUx9g=="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_arr_6, . - rattle_vg_rsa__vg_rsa_zero_arr_6

# src/internal/vg_rsa_mul_rows.rs  vg_rsa_mul_rows
.p2align 6
.type rattle_vg_rsa__vg_rsa_mul_rows, @function
rattle_vg_rsa__vg_rsa_mul_rows:
.base64 "RTHt"
20:
.base64 "S4sM6zHtRTH2"
21:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 21b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmDwAhJg8UBTTnV"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_mul_rows, . - rattle_vg_rsa__vg_rsa_mul_rows

# src/internal/vg_rsa_zero_arr_4.rs  vg_rsa_zero_arr_4
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_arr_4, @function
rattle_vg_rsa__vg_rsa_zero_arr_4:
.base64 "TItHYEyLZzAxwEUx9g=="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_arr_4, . - rattle_vg_rsa__vg_rsa_zero_arr_4

# src/internal/vg_rsa_dec_words.rs  vg_rsa_dec_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_dec_words, @function
rattle_vg_rsa__vg_rsa_dec_words:
.base64 "RTH2"
20:
.base64 "SAHtSosE80iD2ABKiQTzSBntSYPGAU055g=="
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_dec_words, . - rattle_vg_rsa__vg_rsa_dec_words

# src/internal/vg_rsa_zero_arr_3.rs  vg_rsa_zero_arr_3
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_arr_3, @function
rattle_vg_rsa__vg_rsa_zero_arr_3:
.base64 "TItHWEyLZzAxwEUx9g=="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_arr_3, . - rattle_vg_rsa__vg_rsa_zero_arr_3

# src/internal/vg_rsa_zero_words.rs  vg_rsa_zero_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_words, @function
rattle_vg_rsa__vg_rsa_zero_words:
.base64 "McBFMfY="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_words, . - rattle_vg_rsa__vg_rsa_zero_words

# src/internal/vg_rsa_mul_add_row.rs  vg_rsa_mul_add_row
.p2align 6
.type rattle_vg_rsa__vg_rsa_mul_add_row, @function
rattle_vg_rsa__vg_rsa_mul_add_row:
.base64 "Me1FMfY="
20:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 20b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCMM="
.size rattle_vg_rsa__vg_rsa_mul_add_row, . - rattle_vg_rsa__vg_rsa_mul_add_row

# src/internal/vg_rsa_copy_words.rs  vg_rsa_copy_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_copy_words, @function
rattle_vg_rsa__vg_rsa_copy_words:
.base64 "RTH2"
20:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_copy_words, . - rattle_vg_rsa__vg_rsa_copy_words

# src/internal/vg_rsa_check_reduce.rs  vg_rsa_check_reduce
.p2align 6
.type rattle_vg_rsa__vg_rsa_check_reduce, @function
rattle_vg_rsa__vg_rsa_check_reduce:
20:
.base64 "SYPtAU+LPOlBu0AAAAA="
21:
.base64 "TIn4SAHASYnHSBntMdJFMfY="
22:
.base64 "SAHtSosE80gRwEuJBPBIGe1IAdJLGwTySokE9kgZ0kmDxgFNOeY="
jne 22b
.base64 "McBIAe1Ig9AAS4kE4EgB0kiD2ABIGe1FMfY="
23:
.base64 "S4sE8EiF7UoPRAT2SokE80mDxgFNOeY="
jne 23b
.base64 "SYPrAQ=="
jne 21b
.base64 "TYXt"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_check_reduce, . - rattle_vg_rsa__vg_rsa_check_reduce

# src/internal/vg_rsa_xor_words.rs  vg_rsa_xor_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_xor_words, @function
rattle_vg_rsa__vg_rsa_xor_words:
.base64 "RTH2"
20:
.base64 "SosE80szBPJICcVJg8YBTTnm"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_xor_words, . - rattle_vg_rsa__vg_rsa_xor_words

# src/internal/vg_rsa_zero_arr_5.rs  vg_rsa_zero_arr_5
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_arr_5, @function
rattle_vg_rsa__vg_rsa_zero_arr_5:
.base64 "TItHaEyLZzAxwEUx9g=="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_arr_5, . - rattle_vg_rsa__vg_rsa_zero_arr_5

# src/internal/vg_rsa_normalize.rs  vg_rsa_normalize
.p2align 6
.type rattle_vg_rsa__vg_rsa_normalize, @function
rattle_vg_rsa__vg_rsa_normalize:
.base64 "TItnMEyLj+AAAABNicpNAdJNAdJNAdJNAcpJAfpJgcIAAQAASdHsS4tE4vhIugAAAAAAAACASAnQS4lE4vjD"
.size rattle_vg_rsa__vg_rsa_normalize, . - rattle_vg_rsa__vg_rsa_normalize

# src/internal/vg_rsa_zero_3.rs  vg_rsa_zero_3
.p2align 6
.type rattle_vg_rsa__vg_rsa_zero_3, @function
rattle_vg_rsa__vg_rsa_zero_3:
.base64 "TItnMEyLj+AAAABNichNAcBNAchJAfhJgcAAAQAAMcBFMfY="
20:
.base64 "S4kE8EmDxgFNOeY="
jne 20b
.base64 "S4kE4EuJROAIww=="
.size rattle_vg_rsa__vg_rsa_zero_3, . - rattle_vg_rsa__vg_rsa_zero_3

# src/internal/vg_rsa_recip_setup.rs  vg_rsa_recip_setup
.p2align 6
.type rattle_vg_rsa__vg_rsa_recip_setup, @function
rattle_vg_rsa__vg_rsa_recip_setup:
.base64 "TItnMEyLj+AAAABNicpNAdJNAdJNAdJNAcpJAfpJgcIAAQAATYnITQHATQHATQHATQHASQH4SYHAAAEAAEnR7MM="
.size rattle_vg_rsa__vg_rsa_recip_setup, . - rattle_vg_rsa__vg_rsa_recip_setup

# src/internal/vg_rsa_recip.rs  vg_rsa_recip
.p2align 6
.type rattle_vg_rsa__vg_rsa_recip, @function
rattle_vg_rsa__vg_rsa_recip:
.base64 "S4t04vhIifJIg/L/SMfA/////zHJQb1AAAAA"
20:
.base64 "SAHASBHSTRnbSYnWSSn2TRn/SYP3/00J302F/0kPRdZIAclMKflJg+0B"
jne 20b
.base64 "SYkIww=="
.size rattle_vg_rsa__vg_rsa_recip, . - rattle_vg_rsa__vg_rsa_recip

# src/internal/vg_rsa_divide_words.rs  vg_rsa_divide_words
.p2align 6
.type rattle_vg_rsa__vg_rsa_divide_words, @function
rattle_vg_rsa__vg_rsa_divide_words:
20:
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAATYnLTQHbTQHbTQHLSQH7SYHDAAEAAEiLTRBIg+kBSYsUy0iJVQhMictIAdtMActIAftIgcMA"
.base64 "AQAATYnKTQHSTQHSTQHSTQHKSQH6SYHCAAEAAE2JyE0BwE0BwE0BwEkB+EmBwAABAABJ0exLi3Ti+EqLVOP4SotE4/BJifFJKdFJg/kBTRnJTYnLSYPz/0wh"
.base64 "2kmJxkmJ1UiLRQBJ9+VMAfBMEepIidFIg8EBSYnFSInISPfmSSnGTTn1TRn/TAH5SSH3TQH+SYn3SYPvAU0590iD0QBMCclLi0Ti8Ej34UmJwUmJ00uLROL4"
.base64 "SPfhTAHYSIPSAE6LbOPoTSnNTot04/BJGcZOi3zj+EkZ102J+00B200Z20wB2UuLROLwTCHYS4tU4vhMIdpJAcVJEdZJg9cATYn7TQHbTRnbTAHZS4tE4vBM"
.base64 "IdhLi1Ti+Ewh2kkBxUkR1kmD1wBJiwJI9+FJidFIi1UISCnCSYkQSBntQb4BAAAA"
21:
.base64 "S4sE8kj34UwByEiD0gBJidFKi1Tz+EgB7UgZwkgZ7UuJFPBJg8YBTTnm"
jne 21b
.base64 "SotU4/hIAe1MGcpLiRTgS4sE4EgBwE0Z2zHtRTH2"
22:
.base64 "S4sE8kwh2EgB7UsTBPBIGe1LiQTwSYPGAU055g=="
jne 22b
.base64 "S4sE4EgB7UiD0ABLiQTgTInGRTH2"
23:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 23b
.base64 "TItnMEyLj+AAAABMic1IAe1IAe1IAe1IAe1IAf1IgcUAAQAASItFEEiD6AFIiUUQ"
jne 20b
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_divide_words, . - rattle_vg_rsa__vg_rsa_divide_words

# src/internal/vg_rsa_private_checked_precomputed.rs  vg_rsa_private_checked_precomputed
.p2align 6
.type rattle_vg_rsa__vg_rsa_private_checked_precomputed, @function
rattle_vg_rsa__vg_rsa_private_checked_precomputed:
.base64 "SI2kJGjz//9IiXwkcEiJVCR4SImMJIAAAABMiYQkiAAAAEyJjCSQAAAASIuEJLAMAABIiQQkSIuEJLgMAABIiUQkCEiLhCTADAAASIlEJBBIi4QkyAwAAEiJ"
.base64 "RCQYSIuEJNAMAABIiUQkIEiLhCTYDAAASIlEJChIi4Qk4AwAAEiJRCQwSIuEJOgMAABIiUQkOEiLhCTwDAAASIlEJEBIi4Qk+AwAAEiJRCRISIuEJAANAABI"
.base64 "iUQkUEiLhCQIDQAASIlEJFhIiedIgceoAAAASInOTIuEJKAMAABJiclIi4QkEA0AAEiJRCRgSIuEJBgNAABIiUQkaA=="
call rattle_vg_rsa__vg_rsa_private_crt_precomputed
.base64 "SImEJJgAAAC4AQAAAEiJhCSgAAAASIt8JHBIi7QkgAAAAEiLlCQQDQAASIuMJIAAAABIg8EHSMHpA0gByUyLhCSIAAAATIuMJJAAAABIieBIBagAAABIiQQk"
.base64 "SIuEJIAAAABIiUQkCEiLhCQADQAASIlEJBBIi4QkCA0AAEiJRCQY"
call rattle_vg_rsa__vg_rsa_public_precomputed_checked
.base64 "SCOEJJgAAABII4QkoAAAAEiD4AFJicNIi3wkcEiLtCSgDAAASIuMJIAAAABFMdIx0g=="
20:
.base64 "Qg+2BBdGD7YMFkwxyEgJwkmDwgFJOco="
jne 20b
.base64 "SIP6AUgZ0kUxyU0p2UiJ0EiD4AFBuAIAAABJKcBNIchJIdFNicNFMdI="
21:
.base64 "Qg+2hBSoAAAATCHIQogEFzHAQoiEFKgAAABJg8IBSTnK"
jne 21b
.base64 "TInYSI2kJJgMAADD"
.size rattle_vg_rsa__vg_rsa_private_checked_precomputed, . - rattle_vg_rsa__vg_rsa_private_checked_precomputed

# src/internal/vg_rsa_private_crt_precomputed.rs  vg_rsa_private_crt_precomputed
.p2align 6
.type rattle_vg_rsa__vg_rsa_private_crt_precomputed, @function
rattle_vg_rsa__vg_rsa_private_crt_precomputed:
.base64 "TItcJFhJiRtJiWsITYljEE2JaxhNiXMgTYl7KEmJu4AAAABJiZOIAAAASYmLkAAAAE2Jg6gAAABIi0QkCEmJg5gAAABIi0QkEEmJg6AAAABIi0QkGEmJg7gA"
.base64 "AABIi0QkIEmJg8AAAABIi0QkKEmJg8gAAABIi0QkOEmJg9gAAABIi0QkSEmJg+AAAABMid9Ii5eIAAAASIuPkAAAAA+2AkiD+AFIGe0PtkQK/0iD4AFIg/gB"
.base64 "SBn2SAn1SInOSIPuQEjBzjgPtgJIAcZIgf6AAAAASBn2SAn1SIXt"
jne 20f
.base64 "SIuPkAAAAEmJzEmDxAdJwewDTIlnMEyJ4EiDwAJIAcBIAcBIAcBIifpIgcIAAQAASIlXQEgBwkiJV0hIAcJIiVdQSAHCSIlXWEgBwkiJV2BIAcJIiVdoSAHC"
.base64 "SIlXcEgBwkiJV3hIAcJIi7eIAAAASItfQDHASInKSYn2"
22:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 23f
jmp 24f
23:
.base64 "SInVSMHtA0iJBOsxwA=="
24:
.base64 "SIXS"
jne 22b
.base64 "SIu3qAAAAEiLj5AAAABIi19IMcBIicpJifY="
25:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 26f
jmp 27f
26:
.base64 "SInVSMHtA0iJBOsxwA=="
27:
.base64 "SIXS"
jne 25b
.base64 "TItnMEiLX0hMi1dAMe1FMfY="
28:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 28b
.base64 "SImvsAAAAEmLGkiJ2UiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4C"
.base64 "AAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFFMf9JKc9MiX84ugEAAAAxyUyLR3gxwEUx9g=="
29:
.base64 "S4kE8EmDxgFNOeY="
jne 29b
.base64 "S4kE4EuJROAISYkUyEiLdCRoTIngSAHASAHASAHASAHGSItfYEUx9g=="
210:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 210b
.base64 "ugUAAAC5AQAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIn6SItCeEiLUjBIg8ICSAHSSAHSSAHSSAHQSImH6AAAAEyLp6AAAABJg8QHScHsA0mD/AI="
jb 211f
jmp 212f
211:
.base64 "QbwCAAAA"
212:
.base64 "SIn+SInHSIm3gAAAAEyJZzBMieBIg8ACSAHASAHASAHASIn6SIHCAAEAAEiJV0BIAcJIiVdISAHCSIlXUEgBwkiJV1hIAcJIiVdgSAHCSIlXaEgBwkiJV3BI"
.base64 "AcJIiVd4SAHCSIn3SIuX6AAAAEiLQnhIi1IwSIPCAkgB0kgB0kgB0kgB0EgB0kgB0kgB0kgB0kgB0kgB0EiJh/AAAABMi6fAAAAASYPEB0nB7ANJg/wC"
jb 213f
jmp 214f
213:
.base64 "QbwCAAAA"
214:
.base64 "SIn+SInHSIm3gAAAAEyJZzBMieBIg8ACSAHASAHASAHASIn6SIHCAAEAAEiJV0BIAcJIiVdISAHCSIlXUEgBwkiJV1hIAcJIiVdgSAHCSIlXaEgBwkiJV3BI"
.base64 "AcJIiVd4SAHCSIn3SIu/6AAAAEyLR0BMi2cwMcBFMfY="
215:
.base64 "S4kE8EmDxgFNOeY="
jne 215b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsJgAAABIi4igAAAASItfQDHASInKSYn2"
216:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 217f
jmp 218f
217:
.base64 "SInVSMHtA0iJBOsxwA=="
218:
.base64 "SIXS"
jne 216b
.base64 "TItHSEyLZzAxwEUx9g=="
219:
.base64 "S4kE8EmDxgFNOeY="
jne 219b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsOAAAABIi4igAAAASItfSDHASInKSYn2"
220:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 221f
jmp 222f
221:
.base64 "SInVSMHtA0iJBOsxwA=="
222:
.base64 "SIXS"
jne 220b
.base64 "SIu/gAAAAEiLv/AAAABMi0dATItnMDHARTH2"
223:
.base64 "S4kE8EmDxgFNOeY="
jne 223b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsLgAAABIi4jAAAAASItfQDHASInKSYn2"
224:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 225f
jmp 226f
225:
.base64 "SInVSMHtA0iJBOsxwA=="
226:
.base64 "SIXS"
jne 224b
.base64 "SIu/gAAAAEiLv+gAAABMi2cwSItfSEyLV0Ax7UUx9g=="
227:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 227b
.base64 "SIuHgAAAAEgjqLAAAABIiaiwAAAASIuHgAAAAEiLgLAAAABIiYfAAAAATIu/wAAAAEyLZzBIi19ARTH2"
228:
.base64 "SosE80wh+EqJBPNJg8YBTTnm"
jne 228b
.base64 "TIn4SIPw/0iD4ANICwNIiQNIicNIidlIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZI"
.base64 "icFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBRTH/SSnPTIl/OLoBAAAAMclMi0d4McBFMfY="
229:
.base64 "S4kE8EmDxgFNOeY="
jne 229b
.base64 "S4kE4EuJROAISYkUyEiLv4AAAABIi7/wAAAASIuHgAAAAEiLgLAAAABIiYfAAAAATIu/wAAAAEyLZzBIi19ARTH2"
230:
.base64 "SosE80wh+EqJBPNJg8YBTTnm"
jne 230b
.base64 "TIn4SIPw/0iD4ANICwNIiQNIicNIidlIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZI"
.base64 "icFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4CAAAASCnGSInISPfmSInBRTH/SSnPTIl/OLoBAAAAMclMi0d4McBFMfY="
231:
.base64 "S4kE8EmDxgFNOeY="
jne 231b
.base64 "S4kE4EuJROAISYkUyEiLv4AAAABIi4fwAAAASItAMEyLZzAxyQ=="
232:
.base64 "SAHBTDnh"
jb 232b
.base64 "SAHBTCnhSAHJSAHJSAHJSAHJSAHJSAHJSImP+AAAAEiJyEyLZzBMi1dAS4tE4vhIhcA="
jne 233f
.base64 "SIuH+AAAALoBAAAAuUAAAABIg/gB"
je 235f
236:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 236b
235:
.base64 "SImX0AAAALoGAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
237:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH+AAAAEgjh9AAAAA="
jne 238f
jmp 239f
238:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
240:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 240b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
241:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 241b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
242:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 242b
239:
.base64 "SIuH0AAAAEjR6EiJh9AAAABIhcA="
jne 237b
jmp 234f
233:
.base64 "SIuP+AAAAEjB6QZMieJIg+oBSDnR"
jb 243f
.base64 "SIuH+AAAALoBAAAAuUAAAABIg/gB"
je 245f
246:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 246b
245:
.base64 "SImX0AAAALoGAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
247:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH+AAAAEgjh9AAAAA="
jne 248f
jmp 249f
248:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
250:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 250b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
251:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 251b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
252:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 252b
249:
.base64 "SIuH0AAAAEjR6EiJh9AAAABIhcA="
jne 247b
jmp 244f
243:
.base64 "ugEAAABMi0dwMcBFMfY="
253:
.base64 "S4kE8EmDxgFNOeY="
jne 253b
.base64 "S4kE4EuJROAISYkUyLoGAAAAuQQAAABBuAYAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
244:
234:
.base64 "SIu/8AAAAEyLR2BMi2cwMcBFMfY="
254:
.base64 "S4kE8EmDxgFNOeY="
jne 254b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUHBIiZe4AAAASItQMEiJl7AAAAA="
255:
.base64 "TItHSEyLZzAxwEUx9g=="
256:
.base64 "S4kE8EmDxgFNOeY="
jne 256b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 257f
.base64 "TItnMA=="
257:
.base64 "SIu3uAAAAEiLX0hFMfY="
258:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 258b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
259:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 259b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
260:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 260b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
261:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 261b
.base64 "SIuHsAAAAEiFwA=="
jne 255b
.base64 "TItnMEiLd2BIi19wRTH2"
262:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 262b
.base64 "SIu/gAAAALoGAAAAuQUAAABBuAYAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIu/8AAAAEyLR2BMi2cwMcBFMfY="
263:
.base64 "S4kE8EmDxgFNOeY="
jne 263b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUHBIiZe4AAAASItQMEiJl7AAAAA="
264:
.base64 "TItHSEyLZzAxwEUx9g=="
265:
.base64 "S4kE8EmDxgFNOeY="
jne 265b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 266f
.base64 "TItnMA=="
266:
.base64 "SIu3uAAAAEiLX0hFMfY="
267:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 267b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
268:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 268b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
269:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 269b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
270:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 270b
.base64 "SIuHsAAAAEiFwA=="
jne 264b
.base64 "SIuHgAAAAEiLkNgAAABIiZeIAAAASIuQwAAAAEiJl5AAAAAx0kiJl5gAAABIi0d4SItXMEiDwgJIAdJIAdJIAdJIAdBIiYfIAAAASImH0AAAAEyLZzBIi3dw"
.base64 "SIuf0AAAAEUx9g=="
271:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 271b
.base64 "SIuH0AAAAEiLVzBIg8ICSAHSSAHSSAHSSAHQSImH0AAAAEyLZzBIi3dgSIuf0AAAAEUx9g=="
272:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 272b
.base64 "TItnMEiLd2BIi19oRTH2"
273:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 273b
.base64 "uA4AAABIiYegAAAA"
274:
.base64 "ugUAAAC5BQAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiLVzBIg8ICSAHSSAHSSAHSSAHQSImH0AAAAEyLZzBIi3doSIuf0AAAAEUx9g=="
275:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 275b
.base64 "SIuHoAAAAEiD6AFIiYegAAAA"
jne 274b
276:
.base64 "SIuHiAAAAEiLj5gAAAAPtgQISImHqAAAALgCAAAASImHoAAAAA=="
277:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "SIuXqAAAAEiJ0EgBwEgBwEgBwEgBwEiJh6gAAABIweoESIPiD0iJl9gAAABIi4fIAAAASImH0AAAADHASImH4AAAAA=="
278:
.base64 "TIu/4AAAAEiLj9AAAABMi2cwTYnjSYPDAk0B200B200B202J5UmDxQFJ0e1NAe1Ii19oTYn+SYPGAEwzt9gAAABJg/4BTRn2Zk0PbsZmRQ9swE2J/kmDxgFM"
.base64 "M7fYAAAASYP+AU0Z9mZND27OZkUPbMlNif5Jg8YCTDO32AAAAEmD/gFNGfZmTQ9u1mZFD2zSTYn+SYPGA0wzt9gAAABJg/4BTRn2Zk0Pbt5mRQ9s202J/kmD"
.base64 "xgRMM7fYAAAASYP+AU0Z9mZND27mZkUPbORNif5Jg8YFTDO32AAAAEmD/gFNGfZmTQ9u7mZFD2ztTYn+SYPGBkwzt9gAAABJg/4BTRn2Zk0PbvZmRQ9s9k2J"
.base64 "/kmDxgdMM7fYAAAASYP+AU0Z9mZND27+ZkUPbP9Nif5Jg8YASYP2CEmD/gFNGfZmSQ9u/mYPbP9IicpMAdpIidZMAd5IifVMAd1JiehNAdhNicFNAdlNicpN"
.base64 "AdpMidBMAdhFMfY="
279:
.base64 "80IPbwTxZkEP28DzQg9vDPJmQQ/byWYP68HzQg9vDPZmQQ/bymYP68HzQg9vTPUAZkEP28tmD+vB80MPbwzwZkEP28xmD+vB80MPbwzxZkEP281mD+vB80MP"
.base64 "bwzyZkEP285mD+vB80IPbwzwZkEP289mD+vB80IPbwzzZg/bz2YP68HzQg9/BPNJg8YCTTnu"
jne 279b
.base64 "TAHYSImH0AAAAEyJ+EiDwAhIiYfgAAAASIP4EA=="
jne 278b
.base64 "ugYAAAC5BgAAAEG4BQAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuHoAAAAEiD6AFIiYegAAAA"
jne 277b
.base64 "SIuHmAAAAEiDwAFIiYeYAAAASDuHkAAAAA=="
jne 276b
.base64 "ugYAAAC5BgAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIu/gAAAAEiLh+gAAABIi0AwTItnMDHJ"
280:
.base64 "SAHBTDnh"
jb 280b
.base64 "SAHBTCnhSAHJSAHJSAHJSAHJSAHJSAHJSImP+AAAAEiJyEyLZzBMi1dAS4tE4vhIhcA="
jne 281f
.base64 "SIuH+AAAALoBAAAAuUAAAABIg/gB"
je 283f
284:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 284b
283:
.base64 "SImX0AAAALoGAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
285:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH+AAAAEgjh9AAAAA="
jne 286f
jmp 287f
286:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
288:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 288b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
289:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 289b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
290:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 290b
287:
.base64 "SIuH0AAAAEjR6EiJh9AAAABIhcA="
jne 285b
jmp 282f
281:
.base64 "SIuP+AAAAEjB6QZMieJIg+oBSDnR"
jb 291f
.base64 "SIuH+AAAALoBAAAAuUAAAABIg/gB"
je 293f
294:
.base64 "SNHoSAHSSIPpAUiD+AE="
jne 294b
293:
.base64 "SImX0AAAALoGAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
295:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH+AAAAEgjh9AAAAA="
jne 296f
jmp 297f
296:
.base64 "SItfcEyLV0BMi0dQTItnMEiLd1gx7UUx9g=="
298:
.base64 "SAHtSosE80gRwEuJBPBIGe1Jg8YBTTnm"
jne 298b
.base64 "McBIAe1Ig9AAS4kE4DHtRTH2"
299:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 299b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
2100:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 2100b
297:
.base64 "SIuH0AAAAEjR6EiJh9AAAABIhcA="
jne 295b
jmp 292f
291:
.base64 "ugEAAABMi0dwMcBFMfY="
2101:
.base64 "S4kE8EmDxgFNOeY="
jne 2101b
.base64 "S4kE4EuJROAISYkUyLoGAAAAuQQAAABBuAYAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
292:
282:
.base64 "SIu/6AAAAEyLR2BMi2cwMcBFMfY="
2102:
.base64 "S4kE8EmDxgFNOeY="
jne 2102b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUHBIiZe4AAAASItQMEiJl7AAAAA="
2103:
.base64 "TItHSEyLZzAxwEUx9g=="
2104:
.base64 "S4kE8EmDxgFNOeY="
jne 2104b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 2105f
.base64 "TItnMA=="
2105:
.base64 "SIu3uAAAAEiLX0hFMfY="
2106:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2106b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
2107:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 2107b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
2108:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 2108b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
2109:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 2109b
.base64 "SIuHsAAAAEiFwA=="
jne 2103b
.base64 "TItnMEiLd2BIi19wRTH2"
2110:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2110b
.base64 "SIu/gAAAAEyLR0hMi2cwMcBFMfY="
2111:
.base64 "S4kE8EmDxgFNOeY="
jne 2111b
.base64 "S4kE4EuJROAISIuH8AAAAEiLcHBMi2AwSItfSEUx9g=="
2112:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2112b
.base64 "ugEAAAC5AQAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugEAAAC5AQAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugYAAAC5BQAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIu/6AAAAEyLR2BMi2cwMcBFMfY="
2113:
.base64 "S4kE8EmDxgFNOeY="
jne 2113b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUHBIiZe4AAAASItQMEiJl7AAAAA="
2114:
.base64 "TItHSEyLZzAxwEUx9g=="
2115:
.base64 "S4kE8EmDxgFNOeY="
jne 2115b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 2116f
.base64 "TItnMA=="
2116:
.base64 "SIu3uAAAAEiLX0hFMfY="
2117:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2117b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
2118:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 2118b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
2119:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 2119b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
2120:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 2120b
.base64 "SIuHsAAAAEiFwA=="
jne 2114b
.base64 "SIuHgAAAAEiLkMgAAABIiZeIAAAASIuQoAAAAEiJl5AAAAAx0kiJl5gAAABIi0d4SItXMEiDwgJIAdJIAdJIAdJIAdBIiYfIAAAASImH0AAAAEyLZzBIi3dw"
.base64 "SIuf0AAAAEUx9g=="
2121:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2121b
.base64 "SIuH0AAAAEiLVzBIg8ICSAHSSAHSSAHSSAHQSImH0AAAAEyLZzBIi3dgSIuf0AAAAEUx9g=="
2122:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2122b
.base64 "TItnMEiLd2BIi19oRTH2"
2123:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2123b
.base64 "uA4AAABIiYegAAAA"
2124:
.base64 "ugUAAAC5BQAAAEG4BAAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuH0AAAAEiLVzBIg8ICSAHSSAHSSAHSSAHQSImH0AAAAEyLZzBIi3doSIuf0AAAAEUx9g=="
2125:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2125b
.base64 "SIuHoAAAAEiD6AFIiYegAAAA"
jne 2124b
2126:
.base64 "SIuHiAAAAEiLj5gAAAAPtgQISImHqAAAALgCAAAASImHoAAAAA=="
2127:
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "ugYAAAC5BgAAAEG4BgAAAA=="
call rattle_vg_rsa__vg_rsa_lazy_mont_mul
.base64 "SIuXqAAAAEiJ0EgBwEgBwEgBwEgBwEiJh6gAAABIweoESIPiD0iJl9gAAABIi4fIAAAASImH0AAAADHASImH4AAAAA=="
2128:
.base64 "TIu/4AAAAEiLj9AAAABMi2cwTYnjSYPDAk0B200B200B202J5UmDxQFJ0e1NAe1Ii19oTYn+SYPGAEwzt9gAAABJg/4BTRn2Zk0PbsZmRQ9swE2J/kmDxgFM"
.base64 "M7fYAAAASYP+AU0Z9mZND27OZkUPbMlNif5Jg8YCTDO32AAAAEmD/gFNGfZmTQ9u1mZFD2zSTYn+SYPGA0wzt9gAAABJg/4BTRn2Zk0Pbt5mRQ9s202J/kmD"
.base64 "xgRMM7fYAAAASYP+AU0Z9mZND27mZkUPbORNif5Jg8YFTDO32AAAAEmD/gFNGfZmTQ9u7mZFD2ztTYn+SYPGBkwzt9gAAABJg/4BTRn2Zk0PbvZmRQ9s9k2J"
.base64 "/kmDxgdMM7fYAAAASYP+AU0Z9mZND27+ZkUPbP9Nif5Jg8YASYP2CEmD/gFNGfZmSQ9u/mYPbP9IicpMAdpIidZMAd5IifVMAd1JiehNAdhNicFNAdlNicpN"
.base64 "AdpMidBMAdhFMfY="
2129:
.base64 "80IPbwTxZkEP28DzQg9vDPJmQQ/byWYP68HzQg9vDPZmQQ/bymYP68HzQg9vTPUAZkEP28tmD+vB80MPbwzwZkEP28xmD+vB80MPbwzxZkEP281mD+vB80MP"
.base64 "bwzyZkEP285mD+vB80IPbwzwZkEP289mD+vB80IPbwzzZg/bz2YP68HzQg9/BPNJg8YCTTnu"
jne 2129b
.base64 "TAHYSImH0AAAAEyJ+EiDwAhIiYfgAAAASIP4EA=="
jne 2128b
.base64 "ugYAAAC5BgAAAEG4BQAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIuHoAAAAEiD6AFIiYegAAAA"
jne 2127b
.base64 "SIuHmAAAAEiDwAFIiYeYAAAASDuHkAAAAA=="
jne 2126b
.base64 "SIu/gAAAAEiLv+gAAABMi0dgTItnMDHARTH2"
2130:
.base64 "S4kE8EmDxgFNOeY="
jne 2130b
.base64 "S4kE4EuJROAISIuHgAAAAEiLUEhIiZe4AAAASItQMEiJl7AAAAA="
2131:
.base64 "TItHSEyLZzAxwEUx9g=="
2132:
.base64 "S4kE8EmDxgFNOeY="
jne 2132b
.base64 "S4kE4EuJROAITIunsAAAAEw7ZzA="
jb 2133f
.base64 "TItnMA=="
2133:
.base64 "SIu3uAAAAEiLX0hFMfY="
2134:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2134b
.base64 "SIuHsAAAAEwp4EiJh7AAAABNAeRNAeRNAeRMA6e4AAAATImnuAAAALoEAAAAuQQAAABBuAcAAAA="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "ugUAAAC5AQAAAEG4BwAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SItfYEyLT2hMi1dATItHUEyLZzBIi3dYMe1FMfY="
2135:
.base64 "SAHtSosE80sTBPFLiQTwSBntSYPGAU055g=="
jne 2135b
.base64 "McBIAe1Ig9AAS4kE4EiLX2Ax7UUx9g=="
2136:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 2136b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
2137:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 2137b
.base64 "SIuHsAAAAEiFwA=="
jne 2131b
.base64 "TItHcEyLV2BIi3dQTItnMDHtRTH2"
2138:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 2138b
.base64 "SYnvMe1Mi1dATItHUEiLX2hFMfY="
2139:
.base64 "S4sE8kwh+EgB7UsTBPBKiQTzSBntSYPGAU055g=="
jne 2139b
.base64 "TItHSEyLZzAxwEUx9g=="
2140:
.base64 "S4kE8EmDxgFNOeY="
jne 2140b
.base64 "S4kE4EuJROAISIuHgAAAAEiLsOAAAABIi4igAAAASItfSDHASInKSYn2"
2141:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 2142f
jmp 2143f
2142:
.base64 "SInVSMHtA0iJBOsxwA=="
2143:
.base64 "SIXS"
jne 2141b
.base64 "TIu/wAAAAEyLZzBIi19IRTH2"
2144:
.base64 "SosE80wh+EqJBPNJg8YBTTnm"
jne 2144b
.base64 "ugYAAAC5BQAAAEG4AQAAAA=="
call rattle_vg_rsa__vg_rsa_mont_mul
.base64 "SIu/gAAAAEyLR1BIi18wMcBIidlIAclIg8ECRTH2"
2145:
.base64 "S4kE8EmDxgFJOc4="
jne 2145b
.base64 "SIuH8AAAAEiLcHBMi2AwSItfUEUx9g=="
2146:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 2146b
.base64 "SIuH6AAAAEyLWHBMi1AwSIuH8AAAAEyLSEBMi2AwTItHUEUx7Q=="
2147:
.base64 "S4sM6zHtRTH2"
2148:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 2148b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmDwAhJg8UBTTnV"
jne 2147b
.base64 "SItfUEiLt4AAAABIi4+QAAAATIu/sAAAADHSSYn2SQHO"
2149:
.base64 "SInVSIPlBw=="
je 2150f
jmp 2151f
2150:
.base64 "SInVSMHtA0iLBOtMIfg="
2151:
.base64 "SYPuAUGIBkjB6AhIg8IBSDnK"
jne 2149b
.base64 "SIuHsAAAAEiD4AFIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
jmp 21f
20:
.base64 "SIu3gAAAAEiLj5AAAAAxwA=="
2152:
.base64 "iAZIg8YBSIPpAQ=="
jne 2152b
.base64 "SIsfSItvCEyLZxBMi28YTIt3IEyLfyg="
21:
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_private_crt_precomputed, . - rattle_vg_rsa__vg_rsa_private_crt_precomputed

# src/internal/vg_rsa_lazy_mont_mul.rs  vg_rsa_lazy_mont_mul
.p2align 6
.type rattle_vg_rsa__vg_rsa_lazy_mont_mul, @function
rattle_vg_rsa__vg_rsa_lazy_mont_mul:
.base64 "idKJyUWJwGZMD27DZkwPbs1mTQ9u1GZND27dZk0PbuZmTQ9u70iLXNdATItcz0BOi0zHQEyLV0BMi0dQTItnMEyLfzhIi3dYTTnL"
je 20f
.base64 "McBFMfY="
22:
.base64 "S4kE8EmDxgFNOeY="
jne 22b
.base64 "S4kE4EuJROAIRTHt"
23:
.base64 "S4sM6zHtRTH2"
24:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 24b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
25:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 25b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 23b
.base64 "Me1FMfY="
26:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 26b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
27:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 27b
jmp 21f
20:
.base64 "ZkwPbvNmTQ9u/2ZJD27EZkkPbshmSQ9u0mZID27eTInjSYPAEDHASInZSAHJSIPBAkUx9g=="
28:
.base64 "S4kE8EmDxgFJOc4="
jne 28b
.base64 "SYnavQEAAABJg8AI"
29:
.base64 "SYsU6UmJ1THJRTH2"
210:
.base64 "S4sE8Un35UsDBPBIg9IASAHISIPSAEuJBPBIidFJg8YBSTnu"
jne 210b
.base64 "TInqS4kM8EmDwAhIg8UBTDnV"
jne 29b
.base64 "ZkkPfshJg8AQZkkPfsJFMf8x7UUx9g=="
211:
.base64 "SYsU6U+LHPBPi2TwCEiJ0EiJ1kj35jHbTQHbTRHkSIPTAEkBw0kR1EiD0wBNAftJg9QASIPTAEiJ8k+JHPBPiWTwCEmJ30iDxQFJg8YCTDnV"
jne 211b
.base64 "ZkkPftFmSA9+xUUx0g=="
212:
.base64 "ZkwPfvhJixBID6/QSYnVMclFMfY="
213:
.base64 "S4sE8Un35UsDBPBIg9IASAHISIPSAEuJBPBIidFJg8YBSTnu"
jne 213b
.base64 "TInqS4sE8DH2SAHISIPWAEwB0EiD1gBLiQTwSYnySYPACGZID37YSTnA"
jne 212b
.base64 "TYkU6DHASYlE6AhmSQ9+xGZID37OZkkPftJmTA9+8zHtRTH2"
214:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 214b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
215:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 215b
21:
.base64 "ZkwPfsNmTA9+zWZND37UZk0Pft1mTQ9+5mZND37vww=="
.size rattle_vg_rsa__vg_rsa_lazy_mont_mul, . - rattle_vg_rsa__vg_rsa_lazy_mont_mul

# src/internal/vg_rsa_public_precomputed_checked.rs  vg_rsa_public_precomputed_checked
.p2align 6
.type rattle_vg_rsa__vg_rsa_public_precomputed_checked, @function
rattle_vg_rsa__vg_rsa_public_precomputed_checked:
.base64 "RTHbRTHS"
20:
.base64 "ScHLOEMPtgQQSQHDTInYSMHoIUiD+AFIGcBJIcNIg/D/SMHoHkkJw0mDwgFNOco="
jne 20b
.base64 "TInYSMHoIU2J2kmD4gFJg/IBTAnQSYP7A00Z0kwJ0EiFwA=="
jne 21f
.base64 "TItcJBhJiRtJiWsITYljEE2JaxhNiXMgTYl7KEmJu4AAAABJiZOIAAAASYmzkAAAAE2Jg5gAAABNiYugAAAASItEJAhJiYOoAAAATInfSIuPkAAAAEmJzEmD"
.base64 "xAdJwewDTIlnMEyJ4EiDwAJIAcBIAcBIAcBIifpIgcIAAQAASIlXQEgBwkiJV0hIAcJIiVdQSAHCSIlXWEgBwkiJV2BIAcJIiVdoSAHCSIlXcEgBwkiJV3hI"
.base64 "AcJIi7eIAAAASItfQEUx9g=="
23:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 23b
.base64 "TIngSAHASAHASAHASAHGSItfYEUx9g=="
24:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 24b
.base64 "TItXQDHtTIngSIPgB0iD+AA="
je 25f
.base64 "RTH2"
27:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 27b
jmp 26f
25:
.base64 "RTH2"
28:
.base64 "SAHtSosE80sbBPJKi0TzCEsbRPIISotE8xBLG0TyEEqLRPMYSxtE8hhKi0TzIEsbRPIgSotE8yhLG0TyKEqLRPMwSxtE8jBKi0TzOEsbRPI4SBntSYPGCE05"
.base64 "5g=="
jne 28b
26:
.base64 "SYsCSIPgAUgh6EuLVOL4SIP6AUgZ0kiDwgFIIdBIhcA="
je 29f
.base64 "SIu3qAAAAEiLj5AAAABIi19ISInISIPgB0iD+AA="
je 211f
.base64 "McBIicpJifY="
213:
.base64 "SIPqAUjByDhBD7YuSAHoSYPGAUiJ1UiD5Qc="
je 214f
jmp 215f
214:
.base64 "SInVSMHtA0iJBOsxwA=="
215:
.base64 "SIXS"
jne 213b
jmp 212f
211:
.base64 "SYn2SQHOMdI="
216:
.base64 "SYPuCEmLBkgPyEiJBBNIg8IISDnK"
jne 216b
212:
.base64 "TItnMEiLX0hMi1dAMe1MieBIg+AHSIP4AA=="
je 217f
.base64 "RTH2"
219:
.base64 "SAHtSosE80sbBPJIGe1Jg8YBTTnm"
jne 219b
jmp 218f
217:
.base64 "RTH2"
220:
.base64 "SAHtSosE80sbBPJKi0TzCEsbRPIISotE8xBLG0TyEEqLRPMYSxtE8hhKi0TzIEsbRPIgSotE8yhLG0TyKEqLRPMwSxtE8jBKi0TzOEsbRPI4SBntSYPGCE05"
.base64 "5g=="
jne 220b
218:
.base64 "SImvsAAAAEmLGkiJ2UiJ2Ej34b4CAAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFIidhI9+G+AgAAAEgpxkiJyEj35kiJwUiJ2Ej34b4C"
.base64 "AAAASCnGSInISPfmSInBSInYSPfhvgIAAABIKcZIichI9+ZIicFFMf9JKc9MiX84ugEAAAAxyUyLR3gxwEUx9g=="
221:
.base64 "S4kE8EmDxgFNOeY="
jne 221b
.base64 "S4kE4EuJROAISYkUyEiLX2hMi19ITItPYEyLV0BMi0dQTItnMEyLfzhIi3dYMcBFMfY="
222:
.base64 "S4kE8EmDxgFNOeY="
jne 222b
.base64 "S4kE4EuJROAIRTHt"
223:
.base64 "S4sM6zHtRTH2"
224:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 224b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
225:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 225b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 223b
.base64 "Me1FMfY="
226:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 226b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
227:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 227b
.base64 "TIuHmAAAAEyLj6AAAABFMdtFMdI="
228:
.base64 "ScHLOEMPtgQQSQHDTInYSMHoIUiD+AFIGcBJIcNIg/D/SMHoHkkJw0mDwgFNOco="
jne 228b
.base64 "TInYSMHoIU2J2kmD4gFJg/IBTAnQSYP7A00Z0kwJ0EiFwEmB+wEAAQA="
je 229f
.base64 "McBIiYe4AAAASImH2AAAAA=="
231:
.base64 "SIuHmAAAAEiLj7gAAAAPtgQISIPBAUgrj6AAAABIg/kBSBnJSIPpAUghyEiJh8gAAAC4CAAAAEiJh8AAAAA="
232:
.base64 "SIuH2AAAAEiFwA=="
jne 233f
jmp 234f
233:
.base64 "SItfcEyLX3BMi09wTItXQEyLR1BMi2cwTIt/OEiLd1gxwEUx9g=="
235:
.base64 "S4kE8EmDxgFNOeY="
jne 235b
.base64 "S4kE4EuJROAIRTHt"
236:
.base64 "S4sM6zHtRTH2"
237:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 237b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
238:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 238b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 236b
.base64 "Me1FMfY="
239:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 239b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
240:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 240b
234:
.base64 "SIuHyAAAAEjB6AdIg+AB"
jne 241f
jmp 242f
241:
.base64 "SIuH2AAAAEiFwA=="
jne 243f
.base64 "TItnMEiLd2hIi19wRTH2"
245:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 245b
.base64 "uAEAAABIiYfYAAAA"
jmp 244f
243:
.base64 "SItfcEyLX3BMi09oTItXQEyLR1BMi2cwTIt/OEiLd1gxwEUx9g=="
246:
.base64 "S4kE8EmDxgFNOeY="
jne 246b
.base64 "S4kE4EuJROAIRTHt"
247:
.base64 "S4sM6zHtRTH2"
248:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 248b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
249:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 249b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 247b
.base64 "Me1FMfY="
250:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 250b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
251:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 251b
244:
242:
.base64 "SIuHyAAAAEgBwEiJh8gAAABIi4fAAAAASIPoAUiJh8AAAAA="
jne 232b
.base64 "SIuHuAAAAEiDwAFIiYe4AAAASDuHoAAAAA=="
jne 231b
jmp 230f
229:
.base64 "TItnMEiLd2hIi19wRTH2"
252:
.base64 "SosE9kqJBPNJg8YBTTnm"
jne 252b
.base64 "uAEAAABIiYfYAAAAuBAAAABIiYe4AAAA"
253:
.base64 "SItfcEyLX3BMi09wTItXQEyLR1BMi2cwTIt/OEiLd1gxwEUx9g=="
254:
.base64 "S4kE8EmDxgFNOeY="
jne 254b
.base64 "S4kE4EuJROAIRTHt"
255:
.base64 "S4sM6zHtRTH2"
256:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 256b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
257:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 257b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 255b
.base64 "Me1FMfY="
258:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 258b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
259:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 259b
.base64 "SIuHuAAAAEiD6AFIiYe4AAAA"
jne 253b
230:
.base64 "SItfcEyLX0hMi09wTItXQEyLR1BMi2cwTIt/OEiLd1gxwEUx9g=="
260:
.base64 "S4kE8EmDxgFNOeY="
jne 260b
.base64 "S4kE4EuJROAIRTHt"
261:
.base64 "S4sM6zHtRTH2"
262:
.base64 "S4sE8Uj34UsDBPBIg9IASAHoSIPSAEuJBPBIidVJg8YBTTnm"
jne 262b
.base64 "S4sE4EgB6EuJBOBLi0TgCEiD0ABLiUTgCEmLAEn350iJwUmLAkj34UkDAEiD0gBIidVBvgEAAAA="
263:
.base64 "S4sE8kj34UsDBPBIg9IASAHoSIPSAEuJRPD4SInVSYPGAU055g=="
jne 263b
.base64 "S4sE4EgB6EuJROD4S4tE4AhIg9AAS4kE4DHAS4lE4AhJg8UBTTnl"
jne 261b
.base64 "Me1FMfY="
264:
.base64 "SAHtS4sE8EsbBPJKiQT2SBntSYPGAU055g=="
jne 264b
.base64 "S4sE4EgB7UiD2ABIGe1FMfY="
265:
.base64 "S4sE8EqLFPZIMdBIIehIMdBKiQTzSYPGAU055g=="
jne 265b
.base64 "SItfcEiLt4AAAABIi4+QAAAATIu/sAAAAEiJyEiD4AdIg/gA"
je 266f
.base64 "MdJJifZJAc4="
268:
.base64 "SInVSIPlBw=="
je 269f
jmp 270f
269:
.base64 "SInVSMHtA0iLBOtMIfg="
270:
.base64 "SYPuAUGIBkjB6AhIg8IBSDnK"
jne 268b
jmp 267f
266:
.base64 "SYn2SQHOMdI="
271:
.base64 "SIsEE0wh+EgPyEmD7ghJiQZIg8IISDnK"
jne 271b
267:
.base64 "SIuHsAAAAEiD4AFIix9Ii28ITItnEEyLbxhMi3cgTIt/KA=="
jmp 210f
29:
.base64 "SIu3gAAAAEiLj5AAAAAxwA=="
272:
.base64 "iAZIg8YBSIPpAQ=="
jne 272b
.base64 "SIsfSItvCEyLZxBMi28YTIt3IEyLfyg="
210:
jmp 22f
21:
.base64 "McBJifpJifM="
273:
.base64 "QYgCSYPCAUmD6wE="
jne 273b
22:
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_public_precomputed_checked, . - rattle_vg_rsa__vg_rsa_public_precomputed_checked

# src/internal/vg_rsa_pkcs1_sign_precomputed_shared.rs  vg_rsa_pkcs1_sign_precomputed_shared
.p2align 6
.type rattle_vg_rsa__vg_rsa_pkcs1_sign_precomputed_shared, @function
rattle_vg_rsa__vg_rsa_pkcs1_sign_precomputed_shared:
.base64 "SI2kJFj7//9IiXwkcEiJdCR4SImUJIAAAABIiYwkiAAAAEyJhCSQAAAATImMJJgAAABJieBJgcCgAAAASIuUJLAEAACJ0kiLtCS4BAAATIuMJMAEAACD+gA="
je 20f
.base64 "g/oB"
je 22f
.base64 "g/oC"
je 24f
.base64 "g/oD"
je 26f
.base64 "g/oE"
je 28f
.base64 "g/oF"
je 210f
.base64 "g/oG"
je 212f
.base64 "g/oH"
je 214f
.base64 "g/oI"
je 216f
.base64 "g/oJ"
je 218f
.base64 "g/oK"
je 220f
.base64 "g/oL"
je 222f
.base64 "QboACAAARTHb"
jmp 223f
222:
.base64 "QbpTAAAAQbtAAAAA"
223:
jmp 221f
220:
.base64 "QbpDAAAAQbswAAAA"
221:
jmp 219f
218:
.base64 "QbozAAAAQbsgAAAA"
219:
jmp 217f
216:
.base64 "QbovAAAAQbscAAAA"
217:
jmp 215f
214:
.base64 "QbozAAAAQbsgAAAA"
215:
jmp 213f
212:
.base64 "QbovAAAAQbscAAAA"
213:
jmp 211f
210:
.base64 "QbpTAAAAQbtAAAAA"
211:
jmp 29f
28:
.base64 "QbpDAAAAQbswAAAA"
29:
jmp 27f
26:
.base64 "QbozAAAAQbsgAAAA"
27:
jmp 25f
24:
.base64 "QbovAAAAQbscAAAA"
25:
jmp 23f
22:
.base64 "QbojAAAAQbsUAAAA"
23:
jmp 21f
20:
.base64 "QboiAAAAQbsQAAAA"
21:
.base64 "TTnZ"
jne 224f
.base64 "TInQSIPAC0g5wQ=="
jb 226f
.base64 "TInHuAAAAACIB0iDxwG4AQAAAIgHSIPHAUiJyEwp0EiD6ANJicK4/wAAAA=="
228:
.base64 "iAdIg8cBSYPqAQ=="
jne 228b
.base64 "uAAAAACIB0iDxwGD+gA="
je 229f
.base64 "g/oB"
je 231f
.base64 "g/oC"
je 233f
.base64 "g/oD"
je 235f
.base64 "g/oE"
je 237f
.base64 "g/oF"
je 239f
.base64 "g/oG"
je 241f
.base64 "g/oH"
je 243f
.base64 "g/oI"
je 245f
.base64 "g/oJ"
je 247f
.base64 "g/oK"
je 249f
.base64 "g/oL"
je 251f
jmp 252f
251:
.base64 "SLgwUTANBglghkiJB0iDxwhIuEgBZQMEAgoFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4QAAAAIgHSIPHAQ=="
252:
jmp 250f
249:
.base64 "SLgwQTANBglghkiJB0iDxwhIuEgBZQMEAgkFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4MAAAAIgHSIPHAQ=="
250:
jmp 248f
247:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAggFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
248:
jmp 246f
245:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgcFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
246:
jmp 244f
243:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAgYFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
244:
jmp 242f
241:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgUFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
242:
jmp 240f
239:
.base64 "SLgwUTANBglghkiJB0iDxwhIuEgBZQMEAgMFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4QAAAAIgHSIPHAQ=="
240:
jmp 238f
237:
.base64 "SLgwQTANBglghkiJB0iDxwhIuEgBZQMEAgIFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4MAAAAIgHSIPHAQ=="
238:
jmp 236f
235:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAgEFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
236:
jmp 234f
233:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgQFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
234:
jmp 232f
231:
.base64 "SLgwITAJBgUrDkiJB0iDxwi4AwAAAIgHSIPHAbgCAAAAiAdIg8cBuBoAAACIB0iDxwG4BQAAAIgHSIPHAbgAAAAAiAdIg8cBuAQAAACIB0iDxwG4FAAAAIgH"
.base64 "SIPHAQ=="
232:
jmp 230f
229:
.base64 "SLgwIDAMBggqhkiJB0iDxwhIuEiG9w0CBQUASIkHSIPHCLgEAAAAiAdIg8cBuBAAAACIB0iDxwE="
230:
253:
.base64 "D7YGiAdIg8YBSIPHAUmD6QE="
jne 253b
.base64 "uAEAAAA="
jmp 227f
226:
.base64 "McA="
227:
jmp 225f
224:
.base64 "McA="
225:
.base64 "g/gA"
je 254f
.base64 "SIt8JHBIi3QkeEiLlCSAAAAASIuMJIgAAABMi4QkkAAAAEyLjCSYAAAASIngSAWgAAAASIkEJEiJTCQISIuEJMgEAABIiUQkEEiLhCTQBAAASIlEJBhIi4Qk"
.base64 "2AQAAEiJRCQgSIuEJOAEAABIiUQkKEiLhCToBAAASIlEJDBIi4Qk8AQAAEiJRCQ4SIuEJPgEAABIiUQkQEiLhCQABQAASIlEJEhIi4QkCAUAAEiJRCRQSIuE"
.base64 "JBAFAABIiUQkWEiLhCQYBQAASIlEJGBIi4QkIAUAAEiJRCRoSIuEJCgFAABIiUQkcEiLhCQwBQAASIlEJHj/lCQ4BQAATIucJIgAAAAx0kmJ4kmBwqAAAAA="
256:
.base64 "QYgSSYPCAUmD6wE="
jne 256b
jmp 255f
254:
.base64 "SIt8JHBIi3QkeEmJ+EmJ8jHA"
257:
.base64 "iAdIg8cBSYPqAQ=="
jne 257b
255:
.base64 "SI2kJKgEAADD"
.size rattle_vg_rsa__vg_rsa_pkcs1_sign_precomputed_shared, . - rattle_vg_rsa__vg_rsa_pkcs1_sign_precomputed_shared

# src/internal/vg_rsa_pkcs1_verify_precomputed_shared.rs  vg_rsa_pkcs1_verify_precomputed_shared
.p2align 6
.type rattle_vg_rsa__vg_rsa_pkcs1_verify_precomputed_shared, @function
rattle_vg_rsa__vg_rsa_pkcs1_verify_precomputed_shared:
.base64 "SItEJBhIOfA="
jne 20f
.base64 "SI2kJKj3//9IiXwkIEiJdCQoSIlUJDBIiUwkOEyJRCRATIlMJEhIi4QkaAgAAEyLlCR4CAAATIucJIAIAABIiQQkSIl0JAhMiVQkEEyJXCQYSYnQSYnJSIn6"
.base64 "SInxSInnSIPHUEiLlCSICAAASIuMJJAIAAD/lCSYCAAASIkEJLgBAAAAg/gA"
je 22f
.base64 "SYngSYHAUAQAAEiLTCQoSItUJECJ0kiLdCRITIuMJGAIAACD+gA="
je 24f
.base64 "g/oB"
je 26f
.base64 "g/oC"
je 28f
.base64 "g/oD"
je 210f
.base64 "g/oE"
je 212f
.base64 "g/oF"
je 214f
.base64 "g/oG"
je 216f
.base64 "g/oH"
je 218f
.base64 "g/oI"
je 220f
.base64 "g/oJ"
je 222f
.base64 "g/oK"
je 224f
.base64 "g/oL"
je 226f
.base64 "QboACAAARTHb"
jmp 227f
226:
.base64 "QbpTAAAAQbtAAAAA"
227:
jmp 225f
224:
.base64 "QbpDAAAAQbswAAAA"
225:
jmp 223f
222:
.base64 "QbozAAAAQbsgAAAA"
223:
jmp 221f
220:
.base64 "QbovAAAAQbscAAAA"
221:
jmp 219f
218:
.base64 "QbozAAAAQbsgAAAA"
219:
jmp 217f
216:
.base64 "QbovAAAAQbscAAAA"
217:
jmp 215f
214:
.base64 "QbpTAAAAQbtAAAAA"
215:
jmp 213f
212:
.base64 "QbpDAAAAQbswAAAA"
213:
jmp 211f
210:
.base64 "QbozAAAAQbsgAAAA"
211:
jmp 29f
28:
.base64 "QbovAAAAQbscAAAA"
29:
jmp 27f
26:
.base64 "QbojAAAAQbsUAAAA"
27:
jmp 25f
24:
.base64 "QboiAAAAQbsQAAAA"
25:
.base64 "TTnZ"
jne 228f
.base64 "TInQSIPAC0g5wQ=="
jb 230f
.base64 "TInHuAAAAACIB0iDxwG4AQAAAIgHSIPHAUiJyEwp0EiD6ANJicK4/wAAAA=="
232:
.base64 "iAdIg8cBSYPqAQ=="
jne 232b
.base64 "uAAAAACIB0iDxwGD+gA="
je 233f
.base64 "g/oB"
je 235f
.base64 "g/oC"
je 237f
.base64 "g/oD"
je 239f
.base64 "g/oE"
je 241f
.base64 "g/oF"
je 243f
.base64 "g/oG"
je 245f
.base64 "g/oH"
je 247f
.base64 "g/oI"
je 249f
.base64 "g/oJ"
je 251f
.base64 "g/oK"
je 253f
.base64 "g/oL"
je 255f
jmp 256f
255:
.base64 "SLgwUTANBglghkiJB0iDxwhIuEgBZQMEAgoFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4QAAAAIgHSIPHAQ=="
256:
jmp 254f
253:
.base64 "SLgwQTANBglghkiJB0iDxwhIuEgBZQMEAgkFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4MAAAAIgHSIPHAQ=="
254:
jmp 252f
251:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAggFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
252:
jmp 250f
249:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgcFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
250:
jmp 248f
247:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAgYFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
248:
jmp 246f
245:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgUFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
246:
jmp 244f
243:
.base64 "SLgwUTANBglghkiJB0iDxwhIuEgBZQMEAgMFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4QAAAAIgHSIPHAQ=="
244:
jmp 242f
241:
.base64 "SLgwQTANBglghkiJB0iDxwhIuEgBZQMEAgIFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4MAAAAIgHSIPHAQ=="
242:
jmp 240f
239:
.base64 "SLgwMTANBglghkiJB0iDxwhIuEgBZQMEAgEFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4IAAAAIgHSIPHAQ=="
240:
jmp 238f
237:
.base64 "SLgwLTANBglghkiJB0iDxwhIuEgBZQMEAgQFSIkHSIPHCLgAAAAAiAdIg8cBuAQAAACIB0iDxwG4HAAAAIgHSIPHAQ=="
238:
jmp 236f
235:
.base64 "SLgwITAJBgUrDkiJB0iDxwi4AwAAAIgHSIPHAbgCAAAAiAdIg8cBuBoAAACIB0iDxwG4BQAAAIgHSIPHAbgAAAAAiAdIg8cBuAQAAACIB0iDxwG4FAAAAIgH"
.base64 "SIPHAQ=="
236:
jmp 234f
233:
.base64 "SLgwIDAMBggqhkiJB0iDxwhIuEiG9w0CBQUASIkHSIPHCLgEAAAAiAdIg8cBuBAAAACIB0iDxwE="
234:
257:
.base64 "D7YGiAdIg8YBSIPHAUmD6QE="
jne 257b
.base64 "uAEAAAA="
jmp 231f
230:
.base64 "McA="
231:
jmp 229f
228:
.base64 "McA="
229:
.base64 "g/gA"
je 258f
.base64 "SInnSIPHUEiJ5kiBxlAEAABFMdsx0kiJyEiD4Ac="
je 260f
262:
.base64 "Qg+2BB9GD7YUHkwx0EgJwkmDwwFJOcs="
jne 262b
jmp 261f
260:
263:
.base64 "SosEH0ozBB5ICcJJg8MISTnL"
jne 263b
261:
.base64 "SIP6AUgZwEiD4AE="
jmp 259f
258:
.base64 "McA="
259:
jmp 23f
22:
.base64 "McA="
23:
.base64 "SIsMJCHISI2kJFgIAAA="
jmp 21f
20:
.base64 "McA="
21:
.base64 "ww=="
.size rattle_vg_rsa__vg_rsa_pkcs1_verify_precomputed_shared, . - rattle_vg_rsa__vg_rsa_pkcs1_verify_precomputed_shared

# src/internal/vg_rsa_pss_sha512_256_encode.rs  vg_rsa_pss_sha512_256_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_256_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha512_256_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+CI="
jb 20f
.base64 "SIuUJEABAABIg+giSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AoSImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjlFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 210b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+CA="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALggAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_256_encode, . - rattle_vg_rsa__vg_rsa_pss_sha512_256_encode

# src/internal/vg_rsa_pss_sha512_224_encode.rs  vg_rsa_pss_sha512_224_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_224_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha512_224_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+B4="
jb 20f
.base64 "SIuUJEABAABIg+geSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AkSImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjlFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 210b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+Bw="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALgcAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_224_encode, . - rattle_vg_rsa__vg_rsa_pss_sha512_224_encode

# src/internal/vg_rsa_pss_sha512_encode.rs  vg_rsa_pss_sha512_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha512_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+EI="
jb 20f
.base64 "SIuUJEABAABIg+hCSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/hA"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBSEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8BISImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjlFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 210b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+EA="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALhAAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_encode, . - rattle_vg_rsa__vg_rsa_pss_sha512_encode

# src/internal/vg_rsa_pss_sha384_encode.rs  vg_rsa_pss_sha384_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha384_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha384_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+DI="
jb 20f
.base64 "SIuUJEABAABIg+gySDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gw"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBOEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8A4SImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjlFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 210b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+DA="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALgwAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha384_encode, . - rattle_vg_rsa__vg_rsa_pss_sha384_encode

# src/internal/vg_rsa_pss_sha256_encode.rs  vg_rsa_pss_sha256_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha256_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha256_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+CI="
jb 20f
.base64 "SIuUJEABAABIg+giSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AoSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjpFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 210b
.base64 "SIPBQEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+CA="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALggAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha256_encode, . - rattle_vg_rsa__vg_rsa_pss_sha256_encode

# src/internal/vg_rsa_pss_sha224_encode.rs  vg_rsa_pss_sha224_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha224_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha224_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+B4="
jb 20f
.base64 "SIuUJEABAABIg+geSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AkSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjpFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 210b
.base64 "SIPBQEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+Bw="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALgcAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha224_encode, . - rattle_vg_rsa__vg_rsa_pss_sha224_encode

# src/internal/vg_rsa_pss_sha1_encode.rs  vg_rsa_pss_sha1_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha1_encode, @function
rattle_vg_rsa__vg_rsa_pss_sha1_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+BY="
jb 20f
.base64 "SIuUJEABAABIg+gWSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gU"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBHEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AcSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjpFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcP0CAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNMSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 210b
.base64 "SIPBQEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4FA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+BQ="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALgUAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha1_encode, . - rattle_vg_rsa__vg_rsa_pss_sha1_encode

# src/internal/vg_rsa_pss_md5_encode.rs  vg_rsa_pss_md5_encode
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_md5_encode, @function
rattle_vg_rsa__vg_rsa_pss_md5_encode:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkgAAAAEiJtCSIAAAASImUJCgBAABIiYwkOAEAAEyJhCRAAQAASIuEJJABAABIiYQkqAAAAEiL"
.base64 "hCSIAAAASMHgA0wpyEiJwbj/AAAASNPoSImEJMgAAAAxwEiJhCTQAAAATIucJKABAABJiwNIiUQkQEmLQxhIiUQkSEmLQyBIiUQkUEyLnCSoAQAASYsDSIlE"
.base64 "JFhJi0MISIlEJGBJi0MQSIlEJGhJi0MwSIlEJHBIi4QkiAAAAEiD+BI="
jb 20f
.base64 "SIuUJEABAABIg+gSSDnQ"
jb 22f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEADgAAMcBFMcA="
24:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 24b
.base64 "SIu0JCgBAABFMcA="
25:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gQ"
jne 25b
.base64 "SIu0JDgBAABMi5QkQAEAAEUxwE2F0g=="
je 26f
27:
.base64 "Qg+2BAZCiEQBGEmDwAFNOdA="
jne 27b
26:
.base64 "SIuEJEABAABIg8AYSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk"
.base64 "4AAAAEnByjpFMcA="
28:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 28b
.base64 "SIucJKgAAABIgcP4CAAATIukJNgAAABMieBIAcBIAcBIAcBIiUNISIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABIgcZA"
.base64 "CQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
29:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
210:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 210b
.base64 "SIPBQEmDwAFNOdA="
jne 29b
.base64 "McBIiYQk6AAAAA=="
211:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
212:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4EA=="
jne 212b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 211b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAKAABMi5QkiAAAADHARTHA"
213:
.base64 "QogEAUmDwAFNOdA="
jne 213b
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLhCRAAQAASCnHSIPvAbgBAAAAiAdIi7QkOAEAAEyLlCRAAQAARTHATYXS"
je 214f
215:
.base64 "Qg+2BAZCiEQHAUmDwAFNOdA="
jne 215b
214:
.base64 "SIu8JLgAAABIi4QkwAAAAEgBx0iLtCSoAAAASIHGAAkAAEUxwA=="
216:
.base64 "Qg+2BAZCiAQHSYPAAUmD+BA="
jne 216b
.base64 "SIu8JKgAAABIgccACgAASIuEJIgAAABIAcdIg+8BuLwAAACIB0iLhCS4AAAASAOEJMAAAABIiYQk6AAAALgQAAAASImEJPAAAAAxwEiJhCT4AAAASImEJAAB"
.base64 "AAA="
217:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 218f
jmp 219f
218:
.base64 "SYnC"
219:
.base64 "RTHA"
220:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 220b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 217b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIu0JKgAAABIgcYACgAASIu8JIAAAABMi5QkiAAAAEUxwA=="
221:
.base64 "Qg+2BAZCiAQHSYPAAU050A=="
jne 221b
.base64 "uAEAAAA="
jmp 23f
22:
.base64 "McA="
23:
jmp 21f
20:
.base64 "McA="
21:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_md5_encode, . - rattle_vg_rsa__vg_rsa_pss_md5_encode

# src/internal/vg_rsa_pss_sha512_256_check_encoding.rs  vg_rsa_pss_sha512_256_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_256_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha512_256_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/gi"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6CJIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4IAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EoSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EoSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AoSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEoDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8A3SMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 234b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEoDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8A3SMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 247b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AoSImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOTHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEEShIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHDkAgAAEyLpCTYAAAATIngSMHoPUgPyEiJ"
.base64 "g7AAAABMieBIAcBIAcBIAcBID8hIiYO4AAAASIuEJNgAAABIg8AQSMHoB0iJhCTwAAAASIu0JKgAAABIgcZACQAASIuMJKgAAABIi4Qk4AAAAEjByDlIAcFI"
.base64 "gcHwDQAASIsGSIkBSItGCEiJQQgxwEiJhCToAAAA"
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_256_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha512_256_check_encoding

# src/internal/vg_rsa_pss_sha512_224_check_encoding.rs  vg_rsa_pss_sha512_224_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_224_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha512_224_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/ge"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6B5IOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4HAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EkSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EkSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AkSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEkDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8AzSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 234b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEkDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8AzSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 247b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AkSImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOTHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEESRIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHDkAgAAEyLpCTYAAAATIngSMHoPUgPyEiJ"
.base64 "g7AAAABMieBIAcBIAcBIAcBID8hIiYO4AAAASIuEJNgAAABIg8AQSMHoB0iJhCTwAAAASIu0JKgAAABIgcZACQAASIuMJKgAAABIi4Qk4AAAAEjByDlIAcFI"
.base64 "gcHwDQAASIsGSIkBSItGCEiJQQgxwEiJhCToAAAA"
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_224_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha512_224_check_encoding

# src/internal/vg_rsa_pss_sha512_check_encoding.rs  vg_rsa_pss_sha512_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha512_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha512_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/hC"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6EJIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4QAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8FISImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8FISImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8BISImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/hA"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBSEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcFIDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8BXSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 234b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/hA"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/hA"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBSEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcFIDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8BXSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 247b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/hA"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8BISImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOTHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/hA"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBSEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEEUhIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHDkAgAAEyLpCTYAAAATIngSMHoPUgPyEiJ"
.base64 "g7AAAABMieBIAcBIAcBIAcBID8hIiYO4AAAASIuEJNgAAABIg8AQSMHoB0iJhCTwAAAASIu0JKgAAABIgcZACQAASIuMJKgAAABIi4Qk4AAAAEjByDlIAcFI"
.base64 "gcHwDQAASIsGSIkBSItGCEiJQQgxwEiJhCToAAAA"
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/hA"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha512_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha512_check_encoding

# src/internal/vg_rsa_pss_sha384_check_encoding.rs  vg_rsa_pss_sha384_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha384_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha384_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/gy"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6DJIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4MAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8E4SImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8E4SImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8A4SImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gw"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBOEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcE4DgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8BHSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 234b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gw"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gw"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBOEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcE4DgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8BHSMHoB0iDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjlFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcOQCAAATIukJNgAAABMieBIweg9SA/ISImDsAAAAEyJ4EgBwEgBwEgBwEgPyEiJg7gAAABIi4Qk2AAAAEiDwBBIwegHSImEJPAAAABIi4wk"
.base64 "qAAAAEiBwXAOAABIi7QkqAAAAEiBxkAJAABIi5Qk8AAAAEyLlCTgAAAARTHA"
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5EA=="
jne 247b
.base64 "SIHBgAAAAEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4QA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gw"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8A4SImEJNgAAABIg8AQSMHoB0iDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOTHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gw"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBOEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEEThIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHDkAgAAEyLpCTYAAAATIngSMHoPUgPyEiJ"
.base64 "g7AAAABMieBIAcBIAcBIAcBID8hIiYO4AAAASIuEJNgAAABIg8AQSMHoB0iJhCTwAAAASIu0JKgAAABIgcZACQAASIuMJKgAAABIi4Qk4AAAAEjByDlIAcFI"
.base64 "gcHwDQAASIsGSIkBSItGCEiJQQgxwEiJhCToAAAA"
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjlIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gw"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha384_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha384_check_encoding

# src/internal/vg_rsa_pss_sha256_check_encoding.rs  vg_rsa_pss_sha256_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha256_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha256_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/gi"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6CJIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4IAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EoSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EoSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AoSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEoDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8AvSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 234b
.base64 "SIPBQEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEoDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8AvSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 247b
.base64 "SIPBQEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AoSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOjHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gg"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBKEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEEShIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHD6AgAAEyLpCTYAAAATIngSAHASAHASAHA"
.base64 "SA/ISIlDWEiLhCTYAAAASIPACEjB6AZIiYQk8AAAAEiLtCSoAAAASIHGQAkAAEiLjCSoAAAASIuEJOAAAABIwcg6SAHBSIHB+A0AAEiLBkiJATHASImEJOgA"
.base64 "AAA="
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gg"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha256_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha256_check_encoding

# src/internal/vg_rsa_pss_sha224_check_encoding.rs  vg_rsa_pss_sha224_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha224_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha224_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/ge"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6B5IOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4HAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EkSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EkSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AkSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEkDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8ArSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 234b
.base64 "SIPBQEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEkDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8ArSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcPoCAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNYSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 247b
.base64 "SIPBQEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4IA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AkSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOjHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gc"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBJEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEESRIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHD6AgAAEyLpCTYAAAATIngSAHASAHASAHA"
.base64 "SA/ISIlDWEiLhCTYAAAASIPACEjB6AZIiYQk8AAAAEiLtCSoAAAASIHGQAkAAEiLjCSoAAAASIuEJOAAAABIwcg6SAHBSIHB+A0AAEiLBkiJATHASImEJOgA"
.base64 "AAA="
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gc"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha224_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha224_check_encoding

# src/internal/vg_rsa_pss_sha1_check_encoding.rs  vg_rsa_pss_sha1_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_sha1_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_sha1_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/gW"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6BZIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4FAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EcSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EcSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AcSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gU"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBHEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEcDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8AjSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcP0CAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNMSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 234b
.base64 "SIPBQEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4FA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gU"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gU"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBHEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEcDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8AjSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcP0CAAATIukJNgAAABMieBIAcBIAcBIAcBID8hIiUNMSIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABI"
.base64 "gcZACQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 247b
.base64 "SIPBQEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4FA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gU"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AcSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOjHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gU"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBHEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEERxIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHD9AgAAEyLpCTYAAAATIngSAHASAHASAHA"
.base64 "SA/ISIlDTEiLhCTYAAAASIPACEjB6AZIiYQk8AAAAEiLtCSoAAAASIHGQAkAAEiLjCSoAAAASIuEJOAAAABIwcg6SAHBSIHB+A0AAEiLBkiJATHASImEJOgA"
.base64 "AAA="
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gU"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_sha1_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_sha1_check_encoding

# src/internal/vg_rsa_pss_md5_check_encoding.rs  vg_rsa_pss_md5_check_encoding
.p2align 6
.type rattle_vg_rsa__vg_rsa_pss_md5_check_encoding, @function
rattle_vg_rsa__vg_rsa_pss_md5_check_encoding:
.base64 "SI2kJHj+//9IiZwkSAEAAEiJrCRQAQAATImkJFgBAABIibwkKAEAAEiJtCQwAQAASImUJIgAAABMiYQkIAEAAEiLhCSQAQAASImEJKgAAABIi4QkiAAAAEjB"
.base64 "4ANIKchIicG4/wAAAEjT6EiJhCTIAAAAMcBIiYQk0AAAAEyLnCSgAQAASYsDSIlEJEBJi0MYSIlEJEhJi0MgSIlEJFBMi5wkqAEAAEmLA0iJRCRYSYtDCEiJ"
.base64 "RCRgSYtDEEiJRCRoSYtDMEiJRCRwSIuMJKgAAABIgcEACgAASIu0JDABAABMi5QkiAAAAEUxwA=="
20:
.base64 "Qg+2BAZCiAQBSYPAAU050A=="
jne 20b
.base64 "RInISIXA"
je 21f
.base64 "uAEAAABIiYQkGAEAADHS"
jmp 22f
21:
.base64 "McBIiYQkGAEAAEiLlCQgAQAA"
22:
.base64 "SIuEJIgAAABIg/gS"
jb 23f
.base64 "SIuEJIgAAABMi4Qk0AAAAEwpwEiD6BJIOdA="
jb 25f
.base64 "SIPAAUiJhCTAAAAASIuEJKgAAABIBQAKAABIi5Qk0AAAAEgB0EiJhCS4AAAASIuMJKgAAABIgcEACgAASIu8JIgAAABIAc9Ig+8BD7YHSDW8AAAARA+2CUyL"
.base64 "lCTQAAAARTHbTSnTTSHZTAnISIu8JLgAAABED7YPTIucJMgAAABJgfP/AAAATSHZTAnISImEJAgBAABIi4QkuAAAAEgDhCTAAAAASImEJOgAAAC4EAAAAEiJ"
.base64 "hCTwAAAAMcBIiYQk+AAAAEiJhCQAAQAA"
27:
.base64 "SIu8JKgAAABIgccACAAATItcJFhB/9NIi7wkqAAAAEiBxwAIAAAx9kiLlCToAAAASIuMJPAAAABMi4QkqAAAAEmDwABMi1wkYEH/00iLlCSoAAAASIHCQAkA"
.base64 "AEiLhCT4AAAAiEIDSMHoCIhCAkjB6AiIQgFIwegIiAJIi7wkqAAAAEiBxwAIAABIi7Qk8AAAALkEAAAATIuEJKgAAABJg8AATItcJGBB/9NIi7wkqAAAAEiB"
.base64 "xwAIAABIi7Qk8AAAAEiDxgRIi5QkqAAAAEiBwgAJAABIi4wkqAAAAEiDwQBMi1wkaEH/00iLjCSoAAAASIHBAAkAAEiLlCQAAQAASIu8JLgAAABIAddIi4Qk"
.base64 "wAAAAEgp0EyLVCRwTDnQ"
jb 28f
jmp 29f
28:
.base64 "SYnC"
29:
.base64 "RTHA"
210:
.base64 "Qg+2BAFCD7YUB0gxwkKIFAdJg8ABTTnQ"
jne 210b
.base64 "SIuEJPgAAABIg8ABSImEJPgAAABIi4QkAAEAAEgDRCRwSImEJAABAABIO4QkwAAAAA=="
jb 27b
.base64 "SIu8JLgAAAAPtgdII4QkyAAAAIgHSIuEJBgBAABIhcA="
je 211f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
213:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 213b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 214f
jmp 215f
214:
.base64 "SYnJTDOMJCABAABMCcg="
215:
.base64 "SImEJAgBAABIg8EYSImMJNgAAAA="
jmp 212f
211:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 216f
.base64 "SIu8JLgAAABMi5QkwAAAAEUxwDHSMfZFMds="
218:
.base64 "Qg+2BAdJicFJg/kBTRnJSYPx/0iJ0UiD8f9JIclMicFMIclICc5MIchJCcNMCcpJg8ABTTnQ"
jne 218b
.base64 "SYPzAUiD8v9JCdNIi4QkCAEAAEwJ2EiJtCQQAQAASIuMJMAAAABIKfFIg+kBTIuMJBgBAABNhck="
je 219f
jmp 220f
219:
.base64 "SYnJTDOMJCABAABMCcg="
220:
.base64 "SImEJAgBAABIg8EYSImMJNgAAAA="
jmp 217f
216:
.base64 "SIu8JLgAAABIi7QkwAAAAEiLlCQgAQAASCnWSIPuAUiJ8UjB6QNIweEDSIuEJAgBAABFMcBIhck="
je 221f
222:
.base64 "SgsEB0mDwAhJOcg="
jne 222b
221:
.base64 "STnw"
je 223f
224:
.base64 "Qg+2FAdICdBJg8ABSTnw"
jne 224b
223:
.base64 "D7YUN0iD8gFICdBIibQkEAEAAEiJhCQIAQAASIuEJCABAABIg8AYSImEJNgAAAA="
217:
212:
.base64 "SIuEJBgBAABIhcA="
je 225f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
227:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 227b
.base64 "SIu0JCgBAABFMcA="
228:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gQ"
jne 228b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
229:
.base64 "Qg+2BAZCiEQBGEmDwAFNOdA="
jne 229b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
230:
.base64 "SIuMJKgAAABIgcEYDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
231:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 231b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 230b
.base64 "SIuEJMAAAABIg8AfSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
232:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 232b
.base64 "SIucJKgAAABIgcP4CAAATIukJNgAAABMieBIAcBIAcBIAcBIiUNISIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABIgcZA"
.base64 "CQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
233:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
234:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 234b
.base64 "SIPBQEmDwAFNOdA="
jne 233b
.base64 "McBIiYQk6AAAAA=="
235:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
236:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4EA=="
jne 236b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 235b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
237:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gQ"
jne 237b
.base64 "SIP6AUgZwEiD4AE="
jmp 226f
225:
.base64 "SIuEJCABAABIO4QkwAAAAA=="
jb 238f
.base64 "SIuMJKgAAABIgcEADgAAMcBFMcA="
240:
.base64 "SokEAUmDwAhJgfgACAAA"
jne 240b
.base64 "SIu0JCgBAABFMcA="
241:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gQ"
jne 241b
.base64 "SIu0JLgAAABMi5QkwAAAAEUxwA=="
242:
.base64 "Qg+2BAZCiEQBGEmDwAFNOdA="
jne 242b
.base64 "SIuEJBABAABIg8ABSImEJGgBAAC4AQAAAEiJhCRwAQAAuAoAAABIiYQkYAEAAA=="
243:
.base64 "SIuMJKgAAABIgcEYDgAASIu0JHABAABIAc5Mi5wkaAEAAEmD4wFFMclNKdlMi5QkwAAAAEUxwA=="
244:
.base64 "Qg+2BAFCD7Y8Bkgxx0whz0gx+EKIBAFJg8ABTTnQ"
jne 244b
.base64 "SIuEJGgBAABI0ehIiYQkaAEAAEiLhCRwAQAASAHASImEJHABAABIi4QkYAEAAEiD6AFIiYQkYAEAAA=="
jne 243b
.base64 "SIuEJMAAAABIg8AfSMHoBkiDwAFIiYQk4AAAAEiLvCSoAAAASIHHAAgAAEyLXCRAQf/TSIuMJKgAAABIgcEADgAASIuUJNgAAABMi5Qk4AAAAEnByjpFMcA="
245:
.base64 "TInASDHQSIP4AUgZwEglgAAAAEYPtgwBSQnBRogMAUmDwAFNOdA="
jne 245b
.base64 "SIucJKgAAABIgcP4CAAATIukJNgAAABMieBIAcBIAcBIAcBIiUNISIuEJNgAAABIg8AISMHoBkiJhCTwAAAASIuMJKgAAABIgcE4DgAASIu0JKgAAABIgcZA"
.base64 "CQAASIuUJPAAAABMi5Qk4AAAAEUxwA=="
246:
.base64 "TYnDSTHTSYP7AU0Z20UxyQ=="
247:
.base64 "Qg+2BA5MIdhCD7Y8CUgJx0KIPAlJg8EBSYP5CA=="
jne 247b
.base64 "SIPBQEmDwAFNOdA="
jne 246b
.base64 "McBIiYQk6AAAAA=="
248:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLjCSoAAAASIuEJOgAAABIM4Qk8AAAAEiD+AFNGdtF"
.base64 "McA="
249:
.base64 "Qg+2hAEACAAAQg+2lAHACAAASDHQTCHYSDHCQoiUAcAIAABJg8ABSYP4EA=="
jne 249b
.base64 "SIuEJOgAAABIg8ABSImEJOgAAABIi5Qk4AAAAEg50A=="
jne 248b
.base64 "SIu8JKgAAABIgcfACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
250:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gQ"
jne 250b
.base64 "SIP6AUgZwEiD4AE="
jmp 239f
238:
.base64 "SIuEJCABAABIg8AYSImEJNgAAABIg8AISMHoBkiDwAFIiYQk4AAAAEiLjCSoAAAASIHBAA4AAEyLlCTgAAAAScHKOjHARTHA"
251:
.base64 "SokEAUmDwAhNOdA="
jne 251b
.base64 "SIu0JCgBAABFMcA="
252:
.base64 "Qg+2BAZCiEQBCEmDwAFJg/gQ"
jne 252b
.base64 "SIu0JLgAAABIi4QkwAAAAEgBxkyLlCQgAQAATCnWRTHATYXS"
je 253f
254:
.base64 "Qg+2BAZCiEQBGEmDwAFNOdA="
jne 254b
253:
.base64 "SIuMJKgAAABIgcEADgAASIuUJCABAAC4gAAAAIhEERhIi7wkqAAAAEiBxwAIAABMi1wkQEH/00iLnCSoAAAASIHD+AgAAEyLpCTYAAAATIngSAHASAHASAHA"
.base64 "SIlDSEiLhCTYAAAASIPACEjB6AZIiYQk8AAAAEiLtCSoAAAASIHGQAkAAEiLjCSoAAAASIuEJOAAAABIwcg6SAHBSIHB+A0AAEiLBkiJATHASImEJOgAAAA="
255:
.base64 "SIu8JKgAAABIgccACAAASIuMJKgAAABIi7Qk6AAAAEjBzjpIAc5IgcYADgAAugEAAABMi1wkSEH/00iLhCToAAAASIPAAUiJhCToAAAASIuUJOAAAABIOdA="
jne 255b
.base64 "SIu8JKgAAABIgccACAAASIu0JKgAAABIgcYACQAATItcJFBB/9NIi4wkqAAAAEiBwQAJAABIi7wkuAAAAEiLlCTAAAAASAHXSIuUJAgBAABFMcA="
256:
.base64 "Qg+2BAFGD7YMB0wxyEgJwkmDwAFJg/gQ"
jne 256b
.base64 "SIP6AUgZwEiD4AE="
239:
226:
jmp 26f
25:
.base64 "McA="
26:
jmp 24f
23:
.base64 "McA="
24:
.base64 "SIucJEgBAABIi6wkUAEAAEyLpCRYAQAASI2kJIgBAADD"
.size rattle_vg_rsa__vg_rsa_pss_md5_check_encoding, . - rattle_vg_rsa__vg_rsa_pss_md5_check_encoding

.section .rodata
.p2align 6
.type rattle_vg_rsa__VG_SHA512_K, @object
rattle_vg_rsa__VG_SHA512_K:
.base64 "Iq4o15gvikLNZe8jkUQ3cS87TezP+8C1vNuJgaXbtek4tUjzW8JWORnQBbbxEfFZm08Zr6SCP5IYgW3a1V4cq0ICA6OYqgfYvm9wRQFbgxKMsuROvoUxJOK0"
.base64 "/9XDfQxVb4l78nRdvnKxlhY7/rHegDUSxyWnBtyblCZpz3Txm8HSSvGewWmb5OMlTziGR77vtdWMi8adwQ9lnKx3zKEMJHUCK1lvLOktg+SmbqqEdErU+0G9"
.base64 "3KmwXLVTEYPaiPl2q99m7lJRPpgQMrQtbcYxqD8h+5jIJwOw5A7vvsd/Wb/Cj6g98wvgxiWnCpNHkafVb4ID4FFjygZwbg4KZykpFPwv0kaFCrcnJskmXDgh"
.base64 "Gy7tKsRa/G0sTd+zlZ0TDThT3mOvi1RzCmWosnc8uwpqduau7UcuycKBOzWCFIUscpJkA/FMoei/ogEwQrxLZhqokZf40HCLS8IwvlQGo1FsxxhS79YZ6JLR"
.base64 "EKllVSQGmdYqIHFXhTUO9LjRuzJwoGoQyNDSuBbBpBlTq0FRCGw3Hpnrjt9Md0gnqEib4bW8sDRjWsnFswwcOcuKQeNKqthOc+Njd0/KnFujuLLW828uaPyy"
.base64 "713ugo90YC8XQ29jpXhyq/ChFHjIhOw5ZBoIAseMKB5jI/r/vpDpvYLe62xQpBV5xrL3o/m+K1Ny4/J4ccacYSbqzj4nygfCwCHHuIbRHuvgzdZ92up40W7u"
.base64 "f0999bpvF3KqZ/AGppjIosV9YwquDfm+BJg/ERtHHBM1C3EbhH0EI/V32yiTJMdAe6vKMry+yRUKvp48TA0QnMRnHUO2Qj7LvtTFTCp+ZfycKX9Z7PrWOqtv"
.base64 "y18XWEdKjBlEbA=="
.size rattle_vg_rsa__VG_SHA512_K, . - rattle_vg_rsa__VG_SHA512_K

.section .data.rel.ro,"aw",@progbits
.p2align 3
.type rattle_vg_rsa__VG_MD_HASH_SHA256_AVX2, @object
rattle_vg_rsa__VG_MD_HASH_SHA256_AVX2:
.quad rattle_vg_rsa__vg_sha256_init_core, rattle_vg_rsa__vg_sha256_update_scratch_avx2, rattle_vg_rsa__vg_sha256_finalize_scratch_avx2, rattle_vg_rsa__vg_sha256_compress_avx2, rattle_vg_rsa__vg_sha256_state_digest
.quad 3, 32, 64, 8, 96, 1
.size rattle_vg_rsa__VG_MD_HASH_SHA256_AVX2, . - rattle_vg_rsa__VG_MD_HASH_SHA256_AVX2
.p2align 3
.type rattle_vg_rsa__VG_MD_HASH_SHA384_AVX2, @object
rattle_vg_rsa__VG_MD_HASH_SHA384_AVX2:
.quad rattle_vg_rsa__vg_sha384_init_core, rattle_vg_rsa__vg_sha512_update_scratch_avx2, rattle_vg_rsa__vg_sha512_finalize_scratch_avx2, rattle_vg_rsa__vg_sha512_compress_avx2, rattle_vg_rsa__vg_sha512_state_digest
.quad 4, 48, 128, 16, 192, 1
.size rattle_vg_rsa__VG_MD_HASH_SHA384_AVX2, . - rattle_vg_rsa__VG_MD_HASH_SHA384_AVX2
.p2align 3
.type rattle_vg_rsa__VG_MD_HASH_SHA512_AVX2, @object
rattle_vg_rsa__VG_MD_HASH_SHA512_AVX2:
.quad rattle_vg_rsa__vg_sha512_init_core, rattle_vg_rsa__vg_sha512_update_scratch_avx2, rattle_vg_rsa__vg_sha512_finalize_scratch_avx2, rattle_vg_rsa__vg_sha512_compress_avx2, rattle_vg_rsa__vg_sha512_state_digest
.quad 5, 64, 128, 16, 192, 1
.size rattle_vg_rsa__VG_MD_HASH_SHA512_AVX2, . - rattle_vg_rsa__VG_MD_HASH_SHA512_AVX2

.section .note.GNU-stack,"",@progbits
