# Rattle targets x86-64-v3. Return CPUID.1:ECX in the upper word
# and CPUID.7.0:EBX in the lower word to select optional extensions.
.intel_syntax noprefix
.text
.globl rattle_crypto_cpu_features
.hidden rattle_crypto_cpu_features
.type rattle_crypto_cpu_features, @function
rattle_crypto_cpu_features:
    push rbx
    mov eax, 1
    cpuid
    mov r8d, ecx
    shl r8, 32
    mov eax, 7
    xor ecx, ecx
    cpuid
    mov eax, ebx
    or rax, r8
    pop rbx
    ret
.size rattle_crypto_cpu_features, . - rattle_crypto_cpu_features
.section .note.GNU-stack,"",@progbits
