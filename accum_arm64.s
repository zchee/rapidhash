//go:build arm64

#include "textflag.h"

// Secret constants (must match rapidhash.go)
#define SECRET0 $0x2d358dccaa6c78a5
#define SECRET1 $0x8bb84b93962eacc9
#define SECRET2 $0x4b33a62ed433d4a3
#define SECRET3 $0x4d5a2da51de1aa47
#define SECRET4 $0xa0761d6478bd642f
#define SECRET5 $0xe7037ed1a0b428db
#define SECRET6 $0x90ed1765281c388c

// func accumBlocks(p unsafe.Pointer, length int, seed, see1, see2, see3, see4, see5, see6 uint64) (
//     newP unsafe.Pointer, remaining int, nseed, nsee1, nsee2, nsee3, nsee4, nsee5, nsee6 uint64)
//
// Processes multiple 112-byte blocks with loop unrolling (2 blocks = 224 bytes per iteration).
// Keeps all accumulators in registers throughout the loop.
TEXT ·accumBlocks(SB), NOSPLIT, $0-144
	// Load inputs.
	MOVD p+0(FP), R0       // R0 = data pointer
	MOVD length+8(FP), R1  // R1 = remaining length

	// Load accumulators.
	MOVD seed+16(FP), R2
	MOVD see1+24(FP), R3
	MOVD see2+32(FP), R4
	MOVD see3+40(FP), R5
	MOVD see4+48(FP), R6
	MOVD see5+56(FP), R7
	MOVD see6+64(FP), R8

	// Load constants once and keep them live across loops.
	MOVD SECRET0, R14
	MOVD SECRET1, R15
	MOVD SECRET2, R16
	MOVD SECRET3, R17
	MOVD SECRET4, R19
	MOVD SECRET5, R20
	MOVD SECRET6, R21

	// Check if we have at least 224 bytes for the unrolled loop.
	CMP $224, R1
	BLE single_block_loop

unrolled_loop:
	// Block 0, mix 0: seed = mix(p[0]^secret0, p[8]^seed)
	LDP 0(R0), (R9, R10)
	EOR R14, R9
	EOR R2, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R2

	// Block 0, mix 1: see1 = mix(p[16]^secret1, p[24]^see1)
	LDP 16(R0), (R9, R10)
	EOR R15, R9
	EOR R3, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R3

	// Block 0, mix 2: see2 = mix(p[32]^secret2, p[40]^see2)
	LDP 32(R0), (R9, R10)
	EOR R16, R9
	EOR R4, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R4

	// Block 0, mix 3: see3 = mix(p[48]^secret3, p[56]^see3)
	LDP 48(R0), (R9, R10)
	EOR R17, R9
	EOR R5, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R5

	// Block 0, mix 4: see4 = mix(p[64]^secret4, p[72]^see4)
	LDP 64(R0), (R9, R10)
	EOR R19, R9
	EOR R6, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R6

	// Block 0, mix 5: see5 = mix(p[80]^secret5, p[88]^see5)
	LDP 80(R0), (R9, R10)
	EOR R20, R9
	EOR R7, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R7

	// Block 0, mix 6: see6 = mix(p[96]^secret6, p[104]^see6)
	LDP 96(R0), (R9, R10)
	EOR R21, R9
	EOR R8, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R8

	// Block 1, mix 0: seed = mix(p[112]^secret0, p[120]^seed)
	LDP 112(R0), (R9, R10)
	EOR R14, R9
	EOR R2, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R2

	// Block 1, mix 1: see1 = mix(p[128]^secret1, p[136]^see1)
	LDP 128(R0), (R9, R10)
	EOR R15, R9
	EOR R3, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R3

	// Block 1, mix 2: see2 = mix(p[144]^secret2, p[152]^see2)
	LDP 144(R0), (R9, R10)
	EOR R16, R9
	EOR R4, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R4

	// Block 1, mix 3: see3 = mix(p[160]^secret3, p[168]^see3)
	LDP 160(R0), (R9, R10)
	EOR R17, R9
	EOR R5, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R5

	// Block 1, mix 4: see4 = mix(p[176]^secret4, p[184]^see4)
	LDP 176(R0), (R9, R10)
	EOR R19, R9
	EOR R6, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R6

	// Block 1, mix 5: see5 = mix(p[192]^secret5, p[200]^see5)
	LDP 192(R0), (R9, R10)
	EOR R20, R9
	EOR R7, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R7

	// Block 1, mix 6: see6 = mix(p[208]^secret6, p[216]^see6)
	LDP 208(R0), (R9, R10)
	EOR R21, R9
	EOR R8, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R8

	// Advance pointer and decrement length.
	ADD $224, R0
	SUB $224, R1

	// Continue if we still have length > 224.
	CMP $224, R1
	BGT unrolled_loop

single_block_loop:
	// Process remaining 112-byte blocks one at a time while length > 112.
	CMP $112, R1
	BLE done

	// Mix 0
	LDP 0(R0), (R9, R10)
	EOR R14, R9
	EOR R2, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R2

	// Mix 1
	LDP 16(R0), (R9, R10)
	EOR R15, R9
	EOR R3, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R3

	// Mix 2
	LDP 32(R0), (R9, R10)
	EOR R16, R9
	EOR R4, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R4

	// Mix 3
	LDP 48(R0), (R9, R10)
	EOR R17, R9
	EOR R5, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R5

	// Mix 4
	LDP 64(R0), (R9, R10)
	EOR R19, R9
	EOR R6, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R6

	// Mix 5
	LDP 80(R0), (R9, R10)
	EOR R20, R9
	EOR R7, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R7

	// Mix 6
	LDP 96(R0), (R9, R10)
	EOR R21, R9
	EOR R8, R10
	UMULH R9, R10, R13
	MUL R9, R10, R12
	EOR R13, R12
	MOVD R12, R8

	ADD $112, R0
	SUB $112, R1
	B single_block_loop

done:
	// Store results.
	MOVD R0, newP+72(FP)
	MOVD R1, remaining+80(FP)
	MOVD R2, nseed+88(FP)
	MOVD R3, nsee1+96(FP)
	MOVD R4, nsee2+104(FP)
	MOVD R5, nsee3+112(FP)
	MOVD R6, nsee4+120(FP)
	MOVD R7, nsee5+128(FP)
	MOVD R8, nsee6+136(FP)
	RET
