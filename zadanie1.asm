.data
pierwsza_liczba: .asciiz "Pierwsza liczba: \n"
operacja: .asciiz "Operacja (0-dodawanie, 1-odejmowanie, 2-dzielenie, 3-mnozenie): \n"
druga_liczba: .asciiz "Druga liczba: \n"
wynik_operacji: .asciiz "Wynik: \n"
newline: .asciiz "\n"
kontynuacja: .asciiz "Czy chcesz kontynuowac? (0-nie, 1-tak): \n"

.text
main:
	#pierwsza liczba
	li $v0, 4
	la $a0, pierwsza_liczba
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	
	#druga liczba
	li $v0, 4
	la $a0, druga_liczba
	syscall
	li $v0, 5
	syscall
	move $t1, $v0

	#rodzaj operacji
	li $v0, 4
	la $a0, operacja
	syscall
	li $v0, 5
	syscall
	move $t2, $v0

	#obliczenia
	beq $t2, 0, dodaj
	beq $t2, 1, odejmij
	beq $t2, 2, dziel
	beq $t2, 3, mnoz

dodaj:
	add $t3, $t0, $t1
	j wynik

odejmij:
	sub $t3, $t0, $t1
	j wynik

dziel:
	div $t3, $t0, $t1
	j wynik

mnoz:
	mul $t3, $t0, $t1
	j wynik

wynik:
	li $v0, 4
	la $a0, wynik_operacji
	syscall
	li $v0, 1
	move $a0, $t3
	syscall
	li $v0, 4
	la $a0, newline
	syscall
	la $a0, kontynuacja
	syscall
	li $v0, 5
	syscall
	beq $v0, 1, main
	j koniec
	
koniec:
	li $v0, 10
	syscall
