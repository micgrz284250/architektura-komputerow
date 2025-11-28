.data
prompt1: .asciiz "Ile ciagow tekstowych chcesz podac?\n"
prompt2: .asciiz "Podaj ciag tekstowy nr "
prompt3: .asciiz "Wypisuje ciagi: \n"
prompt4: .asciiz "Podaj liczbe z zakresu 1-10!\n"
newline: .asciiz "\n"
input: .space 1024

# t0 - liczba podawancych ciągów

.text
main:
	li $v0, 4
	la $a0, prompt1
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	bgt, $t0, 10, zly_zakres
	blt $t0, 1, zly_zakres
	jal pobierz_ciagi
	li $v0, 4
	la $a0, newline
	syscall
	li $v0, 4
	la $a0, prompt3
	syscall
	jal wypisz_ciagi
	j exit
	
pobierz_ciagi:
	#t1 - rejestr kontroli pętli
	li $t1, 1
	_loop_1:
	li $v0, 4
	la $a0, prompt2
	syscall
	li $v0, 1
	move $a0, $t1
	syscall
	li $v0, 4
	la $a0, newline
	syscall
	li $v0, 8
	la $a0, input
	li $a1, 1024
	syscall
	move $t9, $ra
	jal save_to_stack
	move $ra, $t9
	addi $t1, $t1, 1
	ble $t1, $t0, _loop_1
	jr $ra
	
save_to_stack:
	subi $sp, $sp, 1
	sb $zero, 0($sp)
	la $t3, input
	_loop_2:
		lb $t4, 0($t3)
		beq $t4, 10, exit_loop_2
		subi $sp, $sp, 1
		sb $t4, 0($sp)
		addi $t3, $t3, 1
		j _loop_2
	exit_loop_2:
	jr $ra
	
wypisz_ciagi:
	#t1 - rejestr kontroli pętli
	li $t1, 1
	_loop_4:
	move $t9, $ra
	jal load_from_stack
	move $ra, $t9
	li $v0, 4
	la $a0, newline
	syscall
	addi $t1, $t1, 1
	ble $t1, $t0, _loop_4
	jr $ra

load_from_stack:
	#t8 - zlicza długość ciągu
	li $t8, 0
	_loop_3:
		lb $t4, 0($sp)
		beq $t4, 0, exit_loop_3
		addi $sp, $sp, 1
		addi $t8, $t8, 1
		j _loop_3
	exit_loop_3:
	move $fp, $sp
	addi $fp, $fp, 1
	_loop_5:
		subi $sp, $sp, 1
		lb $t4, 0($sp)
		sb $zero, 0($sp)
		li $v0, 11
		move $a0, $t4
		syscall
		subi $t8, $t8, 1
		beq $t8, 0, exit_loop_5
		j _loop_5
	exit_loop_5:
	move $sp, $fp
	jr $ra
	
zly_zakres:
	li $v0, 4
	la $a0, prompt4
	syscall
	j exit

exit:
	li $v0, 10
	syscall
