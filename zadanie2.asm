.data
	prompt1: .asciiz "Podaj tekst: \n"
	prompt2: .asciiz "Podaj rodzaj operacji (0-szyfrowanie, 1-deszyfrowanie): \n"
	prompt3: .asciiz "Podaj przesuniecie: \n"
	prompt4: .asciiz "Wynik: \n"
	prompt5: .asciiz "Podano zly tekst \n"
	newline: .asciiz "\n"
	tekst: .space 17
	
.text
main:
	#pobieranie tekstu
	li $v0, 4
	la $a0, prompt1
	syscall
	li $v0, 8
	la $a0, tekst
	li $a1, 17
	syscall
	
	#pobieranie operacji
	li $v0, 4
	la $a0, prompt2
	syscall
	li $v0, 5
	syscall
	move $t0, $v0
	
	#pobieranie przesuniecia
	li $v0, 4
	la $a0, prompt3
	syscall
	li $v0, 5
	syscall
	move $t1, $v0
	rem $t1, $t1, 26
	
	#jesli deszyfyfrowanie to zmien znak przesuniecia
	beq $t0, 1, zmien_znak
	jal formatuj_tekst
	
zmien_znak:
	neg $t1, $t1
	jal formatuj_tekst
	
#formatowanie_tekstu
formatuj_tekst:
	#t6 rejestr z calym tekstem
	#t7 rejestr z aktualnym znakiem szyfru
	la $t6, tekst
	_loop:
		lb $t7, 0($t6)
		#jesli \o lub \n to zakoncz petle	
		beqz $t7, koniec
		beq $t7, 10, koniec
		#sprawdz czy zakres liter jest odpowiedni 65 <= ascii <= 90 lub 97 <= ascii <= 122
		jal sprawdz_tekst
		#jesli wartosc 65 <= ascii <= 90 to zmien wielkosc
		bge $t7, 97, _continue
		jal zmien_wielkosc
		_continue:
			#szyfrowanie znaku
			add $t7, $t7, $t1
			#poprawia przeniesie
			jal popraw_przesuniecie
			_wypisz:
			li $v0, 11
			move $a0, $t7
			syscall
			addi $t6, $t6, 1
			j _loop
	
zmien_wielkosc:
	addi $t7, $t7, 32	
	jr $ra
	
sprawdz_tekst:
	blt $t7, 65, zly_tekst
	bgt $t7, 122, zly_tekst
	ble $t7, 96, _extra_check
	jr $ra
	_extra_check:
		bge $t7, 91, zly_tekst
		jr $ra
	zly_tekst:
		li $v0, 4
		la $a0, prompt5
		syscall
		li $v0, 10
		syscall
	
popraw_przesuniecie:
	bgt $t7, 122, popraw_dodatnie
	blt $t7, 97, popraw_ujemne
	jr $ra
	popraw_dodatnie:
		subi $t7, $t7, 26
		jr $ra
	popraw_ujemne:
		addi $t7, $t7 ,26
		jr $ra
	
koniec:
	li $v0, 10
	syscall
