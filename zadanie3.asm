.data
newline: .asciiz "\n"

.text
main:
	#t6 - rejestr kontrolny
	li $t6, 0
	loop:
		jal generate_seed
		#t7 - rejestr kontrolny
		li $t7, 0
		_loop:
			jal generate_character
			li $v0, 11
			syscall
			addi $t7, $t7, 1
			blt $t7, 10, _loop
		li $v0, 4
		la $a0, newline
		syscall
		addi $t6, $t6, 1
		blt $t6, 10, loop
	j koniec

generate_seed:
	li $v0, 30
	syscall
	li $v0, 40
	move $a1, $a0
	li $a0, 0
	syscall
	jr $ra
	
generate_character:
	#t5 - rejestr dla znaku
	li $v0, 42
	li $a0, 0
	li $a1, 36
	syscall
	ble $a0, 9, generate_number
	generate_letter:
		addi $a0, $a0, 87
		jr $ra
	generate_number:
		addi $a0, $a0, 48
		jr $ra 
	
koniec:
	li $v0, 10
	syscall
