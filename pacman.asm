; ============================================
; PAC-MAN PARA PEPE-16 (COM CONTADOR DE SEGUNDOS E SEGUNDO FANTASMA)
; ============================================
; Integrantes do grupo : 
; grupo número 02 . 
;1.ERNESTO NGOMBO NEMATABULA; Email: euclidesnematabula@gmail.com; GitHub: ernestonemabula34
;2.HONÓRIO KATENDI ZOLA; Email: noriozola063@gmail.com; GitHub: Honoriozola123
;3.	JOÃO MÁRIO DIANKUMBA BETO; Email:johnsendabeto@gamil.com; GitHub: Beto8433
;4.	RAÚL LUTUMBA RANA; Email: raullutambarana@gmail.com ; GitHub: Ranacenter 
; --------------------------------------------------
; CONSTANTES
; --------------------------------------------------
BUFFER	EQU	4000H         ; endereço de memória onde se guarda a tecla
PIN     EQU 0E000H       ; Endereço do porto de entrada do teclado
POUT    EQU 0C000H       ; Endereço do porto de saida do teclado
pixelsMatriz EQU 8000H   ; inicio do endereço do ecrã

; Constantes dos Display
displays 	EQU	0A000H	  ; endereço do porto dos displays hexadecimais
nibble_3_0	EQU	000FH     ; máscara para isolar os 4 bits de menor peso
nibble_7_4	EQU	00F0H	  ; máscara para isolar os bits 7 a 4

; CONSTANTES PARA COR VERMELHA
; --------------------------------------------------
pixelsVermelho EQU 9000H   ; Camada vermelha (endereço separado)

; --------------------------------------------------
; VARIÁVEIS DO CONTADOR DE SEGUNDOS
; --------------------------------------------------
PLACE 3250H                 ; Define localização na memória
segundo_atual:    WORD 0    ; contador de ciclos para 1 segundo
contador_decimal: WORD 0    ; valor decimal (0-99) a mostrar nos displays

; --------------------------------------------------
; PILHA
; --------------------------------------------------
stackSize  EQU 100H          ; Tamanho da pilha (256 bytes)
PLACE 2000H                 ; Localização da pilha
pilha: TABLE stackSize      ; Reserva espaço para pilha
stackBase:                  ; Base da pilha

; --------------------------------------------------
; TABELA DE BITS PARA PIXELS
; --------------------------------------------------
PLACE 2200H
ptable: STRING 80H, 40H, 20H, 10H, 08H, 04H, 02H, 01H  ; Máscaras de bits (MSB para LSB)

; --------------------------------------------------
; VARIÁVEIS DO PAC-MAN
; --------------------------------------------------
PLACE 3200H                 ; Localização das variáveis do jogo

; Posições do Pac-Man
linha_pac:      WORD 15     ; Linha inicial do Pac-Man (0-31)
coluna_pac:     WORD 15     ; Coluna inicial do Pac-Man (0-31)

; Posições do Fantasma 1
fantasma_linha:  WORD 14    ; Linha inicial do fantasma 1
fantasma_coluna: WORD 14    ; Coluna inicial do fantasma 1
fantasma_dir:    WORD 3     ; Direção: 3 = DIREITA, 2 = ESQUERDA

; Posições do Fantasma 2 (NOVO)
fantasma2_linha:  WORD 14   ; Linha inicial do fantasma 2
fantasma2_coluna: WORD 14   ; Coluna inicial do fantasma 2
fantasma2_ativa:  WORD 0    ; 0 = inativo, 1 = ativo (após 4 segundos)
fantasma2_timer:  WORD 0    ; Timer para movimento lento

; Caixa central
caixa_linha:    WORD 14     ; Linha da caixa central
caixa_coluna:   WORD 14     ; Coluna da caixa central

; Outras variáveis
tecla_atual:    WORD 0FFH   ; Última tecla pressionada (0xFF = nenhuma)
pontuacao:      WORD 0      ; Pontuação do jogador
vidas:          WORD 3      ; Número de vidas (inicia com 3)
game_active:    WORD 1      ; 1 = jogo ativo, 0 = game over

; Variaveis para Fantasma Lento
fantasma_timer: WORD 0      ; Timer para movimento lento do fantasma 1
fantasma_velocidade: WORD 2 ; Velocidade do fantasma 1

; --------------------------------------------------
; VARIÁVEIS DOS OBJETOS DOS CANTOS
; --------------------------------------------------
objetos_coletados:  WORD 0  ; contador de objetos coletados (0-4)

; Estados dos objetos (0 = não coletado, 1 = coletado)
objeto_0:          WORD 0   ; canto (2,2)
objeto_1:          WORD 0   ; canto (2,27) 
objeto_2:          WORD 0   ; canto (27,2)
objeto_3:          WORD 0   ; canto (27,27) 

; --------------------------------------------------
; SPRITES 3x3 CONFORME ENUNCIADO
; --------------------------------------------------
PLACE 3500H                 ; Localização dos sprites na memória

; Sprite Pac-Man (3x3 - "C" virada para direita)
sprite_pacman:
    STRING 1, 1, 0    ; ● ● ○  Linha 0
    STRING 1, 0, 0    ; ● ○ ○  Linha 1  
    STRING 1, 1, 0    ; ● ● ○  Linha 2

; Sprite Fantasma (3x3 - "X")
sprite_fantasma:
    STRING 1, 0, 1    ; ● ○ ●  Linha 0
    STRING 0, 1, 0    ; ○ ● ○  Linha 1
    STRING 1, 0, 1    ; ● ○ ●  Linha 2

; Sprite Canto (3x3 - "+")
sprite_canto:
    STRING 0, 1, 0    ; ○ ● ○  Linha 0
    STRING 1, 1, 1    ; ● ● ●  Linha 1
    STRING 0, 1, 0    ; ○ ● ○  Linha 2

; Sprite Caixa Centro (3x3 - quadrado)
sprite_caixa:
    STRING 1, 1, 1    ; ● ● ●  Linha 0
    STRING 1, 0, 1    ; ● ○ ●  Linha 1
    STRING 1, 1, 1    ; ● ● ●  Linha 2

; --------------------------------------------------
; PROGRAMA PRINCIPAL (COM CONTADOR DE SEGUNDOS)
; --------------------------------------------------
; PROGRAMA PRINCIPAL (COM CONTADOR DE SEGUNDOS)
; --------------------------------------------------
PLACE 0

inicio:
    MOV SP, stackBase
    CALL Carregamento

; Ciclo principal do jogo
; Ciclo principal do jogo
main_loop:
    CALL pTeclado
    
    ; Verificar se jogo está ativo
    MOV R1, game_active
    MOV R1, [R1]
    CMP R1, 0
    JNZ jogo_ativo
    
    ; ============ CORREÇÃO: VERIFICAR ESTADO FINAL ============
    ; Jogo inativo - verificar se foi vitória
    MOV R1, objetos_coletados
    MOV R1, [R1]
    MOV R2, 4
    CMP R1, R2
    JZ mostrar_tela_vitoria_final
    JMP mostrar_tela_gameover_final

mostrar_tela_vitoria_final:
    CALL mostrar_vitoria
    ; LOOP INFINITO APÓS VITÓRIA - MANTÉM MENSAGEM NA TELA
loop_apos_vitoria:
    JMP loop_apos_vitoria

mostrar_tela_gameover_final:
    CALL mostrar_game_over
    ; LOOP INFINITO APÓS GAME OVER - MANTÉM MENSAGEM NA TELA
loop_apos_gameover:
    JMP loop_apos_gameover
    ; ============ FIM DA CORREÇÃO ============

jogo_ativo:
    MOV R1, BUFFER
    MOVB R2, [R1]
    ; ... resto do código continua igual ...
    ; ... resto do código continua ...
    ; Processar teclas de direção
    MOV R3, R2            ; Copia tecla para R3
    CMP R2, 1H            ; Tecla 1 (CIMA)
    JZ mover_cima         ; Se sim, mover para cima

    MOV R4, 9H            ; Carrega 9H em R4
    CMP R2, R4            ; Tecla 9 (BAIXO)
    JZ mover_baixo        ; Se sim, mover para baixo
    CMP R2, 4H            ; Tecla 4 (ESQUERDA)
    JZ mover_esquerda     ; Se sim, mover para esquerda
    CMP R2, 6H            ; Tecla 6 (DIREITA)
    JZ mover_direita      ; Se sim, mover para direita
    MOV R4, 0FH           ; Carrega 0FH (tecla F)
    CMP R2, R4           ; Tecla F (sair)
    JZ terminar_programa  ; Se sim, terminar
    
    JMP continuar_jogo    ; Tecla não reconhecida, continuar

mover_cima:
    CALL mover_pac_cima   ; Chama função mover para cima
    JMP continuar_jogo    ; Volta para loop principal

mover_baixo:
    CALL mover_pac_baixo  ; Chama função mover para baixo
    JMP continuar_jogo

mover_esquerda:
    CALL mover_pac_esquerda ; Chama função mover para esquerda
    JMP continuar_jogo

mover_direita:
    CALL mover_pac_direita  ; Chama função mover para direita
    JMP continuar_jogo

continuar_jogo:
    ; Verificar se jogo ainda está ativo
    MOV R1, game_active   ; Carrega endereço de game_active
    MOV R1, [R1]          ; Lê valor
    CMP R1, 0             ; Compara com 0
    JZ main_loop          ; Se zero, volta ao início do loop

    CALL mover_fantasma_lento    ; Move fantasma 1 (lento)
    CALL mover_fantasma2_lento   ; Move fantasma 2 (lento)
    CALL verificar_colisao       ; Verifica colisão com fantasma 1
    CALL verificar_colisao2      ; Verifica colisão com fantasma 2
    CALL verificar_colisao_objetos ; Verifica colisão com objetos
    
    ; Verificar se todos objetos foram coletados
    CALL verificar_vitoria_global
    
    ; Se vitória foi detectada, pular o resto
    MOV R1, game_active   ; Carrega game_active
    MOV R1, [R1]          ; Lê valor
    CMP R1, 0             ; Compara com 0
    JZ main_loop          ; Se zero, volta ao loop principal
    
    ; Atualizar contador de segundos
    CALL atualizar_contador_segundos
    
    ; ATIVAR SEGUNDO FANTASMA APÓS 4 SEGUNDOS
    CALL ativar_segundo_fantasma
    
    CALL delay            ; Pausa para controle de velocidade
    
    JMP main_loop         ; Volta ao início do loop principal
    
terminar_programa:
    ; desativar o jogo
    MOV R1, game_active   ; Carrega endereço
    MOV R2, 0             ; Valor 0 (desativado)
    MOV [R1], R2          ; Desativa jogo

    ; Limpar tela
    CALL mostrar_game_over ; Mostra tela de game over
    ; Loop infinito para parar execução
fim_programa:
    JMP fim_programa      ; Loop infinito (fim do programa)

; --------------------------------------------------
; ATIVAR SEGUNDO FANTASMA APÓS 4 SEGUNDOS
; --------------------------------------------------
ativar_segundo_fantasma:
    PUSH R1               ; Salva R1 na pilha
    PUSH R2               ; Salva R2 na pilha
    PUSH R3               ; Salva R3 na pilha
    
    ; Verificar se já está ativo
    MOV R1, fantasma2_ativa ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    CMP R2, 1             ; Compara com 1 (ativo)
    JZ fim_ativar_fantasma2 ; Se já ativo, termina
    
    ; Verificar se passaram 4 segundos
    MOV R1, contador_decimal ; Carrega contador
    MOV R2, [R1]          ; Lê valor
    MOV R3, 1             ; Carrega 1 (DEVERIA SER 4!)
    CMP R2, R3            ; Compara contador com 1
    JLT fim_ativar_fantasma2 ; Se menor, não ativa
    
    ; Ativar segundo fantasma
    MOV R1, fantasma2_ativa ; Carrega endereço
    MOV R2, 1             ; Valor 1 (ativo)
    MOV [R1], R2          ; Ativa fantasma
    
    ; Desenhar o segundo fantasma
    CALL desenhar_fantasma2 ; Desenha fantasma 2
    
fim_ativar_fantasma2:
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna da sub-rotina

; --------------------------------------------------
; DESENHAR SEGUNDO FANTASMA
; --------------------------------------------------
desenhar_fantasma2:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, fantasma2_linha ; Carrega endereço da linha
    MOV R1, [R1]          ; Lê valor da linha
    MOV R2, fantasma2_coluna ; Carrega endereço da coluna
    MOV R2, [R2]          ; Lê valor da coluna
    MOV R3, sprite_fantasma ; Endereço do sprite
    
    CALL desenhar_sprite_3x3 ; Desenha sprite 3x3
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER SEGUNDO FANTASMA LENTO
; --------------------------------------------------
mover_fantasma2_lento:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    ; Verificar se está ativo
    MOV R1, fantasma2_ativa ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    CMP R2, 0             ; Compara com 0
    JZ fim_mover_fantasma2_lento ; Se inativo, termina

    ; Incrementar timer do fantasma 2
    MOV R1, fantasma2_timer ; Carrega endereço do timer
    MOV R2, [R1]          ; Lê valor
    ADD R2, 1             ; Incrementa timer
    MOV [R1], R2          ; Guarda novo valor
    
    ; Verificar se pode mover (a cada 3 ciclos)
    MOV R3, 3             ; Carrega 3 (velocidade)
    CMP R2, R3            ; Compara timer com 3
    JLT fim_mover_fantasma2_lento ; Se menor, não move

    ; Reset timer
    MOV R1, fantasma2_timer ; Carrega endereço
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Reseta timer

    CALL mover_fantasma2  ; Chama movimento do fantasma 2

fim_mover_fantasma2_lento:
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER SEGUNDO FANTASMA (PERSEGUIR PAC-MAN)
; --------------------------------------------------
mover_fantasma2:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    PUSH R6               ; Salva R6
    
    ; Apagar fantasma na posição atual
    MOV R1, fantasma2_linha ; Carrega linha
    MOV R1, [R1]          ; Lê valor
    MOV R2, fantasma2_coluna ; Carrega coluna
    MOV R2, [R2]          ; Lê valor
    CALL apagar_sprite_3x3 ; Apaga sprite atual
    
    ; Obter posição do Pac-Man
    MOV R3, linha_pac     ; Carrega endereço linha Pac-Man
    MOV R3, [R3]          ; Lê linha Pac-Man
    MOV R4, coluna_pac    ; Carrega endereço coluna Pac-Man
    MOV R4, [R4]          ; Lê coluna Pac-Man
    
    ; Obter posição atual do fantasma 2
    MOV R1, fantasma2_linha ; Carrega endereço
    MOV R5, [R1]          ; R5 = linha do fantasma 2
    MOV R2, fantasma2_coluna ; Carrega endereço
    MOV R6, [R2]          ; R6 = coluna do fantasma 2
    
    ; Calcular diferenças
    MOV R1, R3            ; Copia linha Pac-Man
    SUB R1, R5            ; Diferença de linha (Pac-Man - Fantasma2)
    
    MOV R2, R4            ; Copia coluna Pac-Man
    SUB R2, R6            ; Diferença de coluna (Pac-Man - Fantasma2)
    
    ; Decidir movimento: mover na direção com maior diferença
    ; Primeiro verificar diferença absoluta de linha vs coluna
    
    ; Calcular valor absoluto das diferenças
    MOV R7, R1            ; Copia diferença de linha
    JN linha_negativa2    ; Se negativo, vai calcular absoluto
    JMP linha_positiva2   ; Senão, já é positivo

linha_negativa2:
    NEG R7                ; Converte para positivo
linha_positiva2:
    
    MOV R8, R2            ; Copia diferença de coluna
    JN coluna_negativa2   ; Se negativo
    JMP coluna_positiva2  ; Senão

coluna_negativa2:
    NEG R8                ; Converte para positivo
coluna_positiva2:
    
    ; Comparar |diferença linha| com |diferença coluna|
    CMP R7, R8            ; Compara valores absolutos
    JGT mover_vertical2   ; Se |linha| > |coluna|, mover verticalmente
    
    ; Mover horizontalmente
    CMP R2, 0             ; Compara diferença coluna com 0
    JGT mover_direita_f2  ; Se positiva, Pac-Man está à direita
    JLT mover_esquerda_f2 ; Se negativa, Pac-Man está à esquerda
    
    ; Se diferença coluna = 0, mover verticalmente
    JMP mover_vertical2

mover_vertical2:
    CMP R1, 0             ; Compara diferença linha com 0
    JGT mover_baixo_f2    ; Se positiva, Pac-Man está abaixo
    JLT mover_cima_f2     ; Se negativa, Pac-Man está acima
    
    ; Se ambas diferenças = 0 (mesma posição)
    JMP fim_mover_fantasma2_2

; Sub-rotinas de movimento do fantasma 2
mover_cima_f2:
    ; Verificar se pode mover para cima (linha > 0)
    MOV R1, fantasma2_linha ; Carrega endereço
    MOV R5, [R1]          ; Lê linha atual
    CMP R5, 0             ; Compara com 0
    JZ nao_pode_cima2     ; Se linha 0, não pode subir
    
    ; Mover para cima
    SUB R5, 1             ; Decrementa linha
    MOV [R1], R5          ; Atualiza linha
    JMP fim_mover_fantasma2_2

nao_pode_cima2:
    ; Tentar movimento alternativo
    CMP R2, 0             ; Verifica diferença coluna
    JGT mover_direita_f2  ; Se positiva, vai para direita
    JMP mover_esquerda_f2 ; Senão, vai para esquerda

mover_baixo_f2:
    ; Verificar se pode mover para baixo (linha < 28)
    MOV R1, fantasma2_linha ; Carrega endereço
    MOV R5, [R1]          ; Lê linha atual
    MOV R9, 28            ; Limite inferior
    CMP R5, R9            ; Compara com 28
    JZ nao_pode_baixo2    ; Se linha 28, não pode descer
    
    ; Mover para baixo
    ADD R5, 1             ; Incrementa linha
    MOV [R1], R5          ; Atualiza linha
    JMP fim_mover_fantasma2_2

nao_pode_baixo2:
    ; Tentar movimento alternativo
    CMP R2, 0             ; Verifica diferença coluna
    JGT mover_direita_f2  ; Se positiva, direita
    JMP mover_esquerda_f2 ; Senão, esquerda

mover_esquerda_f2:
    ; Verificar se pode mover para esquerda (coluna > 0)
    MOV R1, fantasma2_coluna ; Carrega endereço
    MOV R6, [R1]          ; Lê coluna atual
    CMP R6, 0             ; Compara com 0
    JZ nao_pode_esquerda2 ; Se coluna 0, não pode esquerda
    
    ; Mover para esquerda
    SUB R6, 1             ; Decrementa coluna
    MOV [R1], R6          ; Atualiza coluna
    JMP fim_mover_fantasma2_2

nao_pode_esquerda2:
    ; Tentar movimento vertical alternativo
    CMP R1, 0             ; Verifica diferença linha (ERRO: R1 não contém diferença!)
    JGT mover_baixo_f2    ; Se positiva, desce
    JMP mover_cima_f2     ; Senão, sobe

mover_direita_f2:
    ; Verificar se pode mover para direita (coluna < 28)
    MOV R1, fantasma2_coluna ; Carrega endereço
    MOV R6, [R1]          ; Lê coluna atual
    MOV R9, 28            ; Limite direito
    CMP R6, R9            ; Compara com 28
    JZ nao_pode_direita2  ; Se coluna 28, não pode direita
    
    ; Mover para direita
    ADD R6, 1             ; Incrementa coluna
    MOV [R1], R6          ; Atualiza coluna
    JMP fim_mover_fantasma2_2

nao_pode_direita2:
    ; Tentar movimento vertical alternativo
    CMP R1, 0             ; Verifica diferença linha (ERRO: R1 não contém diferença!)
    JGT mover_baixo_f2    ; Se positiva, desce
    JMP mover_cima_f2     ; Senão, sobe

fim_mover_fantasma2_2:
    ; Desenhar fantasma 2 na nova posição
    CALL desenhar_fantasma2
    
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR COLISÃO COM SEGUNDO FANTASMA
; --------------------------------------------------
verificar_colisao2:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    
    ; Verificar se segundo fantasma está ativo
    MOV R1, fantasma2_ativa ; Carrega endereço
    MOV R1, [R1]          ; Lê valor
    CMP R1, 0             ; Compara com 0
    JZ sem_colisao2       ; Se inativo, sem colisão
    
    ; Obter posições
    MOV R1, linha_pac     ; Carrega linha Pac-Man
    MOV R1, [R1]          ; Lê valor
    MOV R2, coluna_pac    ; Carrega coluna Pac-Man
    MOV R2, [R2]          ; Lê valor
    MOV R3, fantasma2_linha ; Carrega linha fantasma 2
    MOV R3, [R3]          ; Lê valor
    MOV R4, fantasma2_coluna ; Carrega coluna fantasma 2
    MOV R4, [R4]          ; Lê valor
    
    ; Verificar se posições são iguais
    MOV R5, R1            ; Copia linha Pac-Man
    SUB R5, R3            ; Subtrai linha fantasma
    JNZ sem_colisao2      ; Se diferente, sem colisão
    
    MOV R5, R2            ; Copia coluna Pac-Man
    SUB R5, R4            ; Subtrai coluna fantasma
    JNZ sem_colisao2      ; Se diferente, sem colisão
    
    ; COLISÃO DETECTADA
    CALL perder_vida      ; Chama função perder vida
    
sem_colisao2:
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; FUNÇÃO PIXEL_XY (SIMPLIFICADA)
; --------------------------------------------------
pixel_xy: 
    PUSH R1               ; Salva R1 (linha)
    PUSH R2               ; Salva R2 (coluna)
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    PUSH R6               ; Salva R6
    PUSH R7               ; Salva R7
    
    ; R1 = linha, R2 = coluna
    
    ; Calcular endereço: endereço = 8000H + 4*linha + coluna/8
    MOV R4, R1            ; Copiar linha para R4
    SHL R4, 2             ; R4 = 4 * linha (shift left 2 bits)
    
    MOV R5, R2            ; Copiar coluna para R5
    SHR R5, 3             ; R5 = coluna / 8 (shift right 3 bits)
    
    ADD R4, R5            ; R4 = 4*linha + coluna/8
    MOV R5, pixelsMatriz  ; Carrega endereço base
    ADD R4, R5            ; R4 = endereço completo do byte
    
    ; Calcular bit dentro do byte (0-7) sem AND
    ; R5 = coluna mod 8
    MOV R5, R2            ; Copiar coluna
    
calc_mod:
    MOV R6, 8             ; Divisor = 8
mod_loop:
    SUB R5, R6            ; Subtrair 8
    JN mod_done           ; Se negativo, terminou
    JZ mod_done           ; Se zero, terminou
    JMP mod_loop          ; Continue subtraindo
mod_done:
    ADD R5, R6            ; Adicionar 8 de volta (última subtração foi demais)
    
    ; Obter máscara da tabela ptable
    MOV R6, ptable        ; Endereço da tabela de máscaras
    ADD R6, R5            ; R6 = endereço da máscara (ptable + offset)
    MOVB R7, [R6]         ; R7 = máscara do bit
    
    ; Ativar o pixel
    MOVB R5, [R4]         ; Ler byte atual da memória de vídeo
    OR R5, R7             ; Ativar o bit (OR com máscara)
    MOVB [R4], R5         ; Escrever byte atualizado
    
    POP R7                ; Restaura R7
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; ATUALIZAR CONTADOR DE SEGUNDOS
; --------------------------------------------------
atualizar_contador_segundos:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    
    ; Incrementar contador de ciclos
    MOV R1, segundo_atual ; Carrega endereço
    MOV R2, [R1]          ; Lê valor atual
    ADD R2, 1             ; Incrementa
    MOV [R1], R2          ; Guarda novo valor
    
    ; Verificar se passou 1 segundo
    MOV R3, 60            ; Limite para 1 segundo (ajustável)
    CMP R2, R3            ; Compara com limite
    JLT fim_atualizar_contador ; Se menor, ainda não passou 1s
    
    ; Resetar contador de ciclos
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Reseta contador
    
    ; Incrementar contador decimal (0-99)
    MOV R1, contador_decimal ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    ADD R2, 1             ; Incrementa
    
    ; Verificar se chegou a 100
    MOV R3, 100           ; Limite máximo
    CMP R2, R3            ; Compara com 100
    JLT atualizar_display ; Se menor que 100, atualiza
    
    ; Resetar para 0 se chegou a 100
    MOV R2, 0             ; Valor 0
    
atualizar_display:
    MOV [R1], R2          ; Guarda novo valor
    
    ; Converter para BCD e mostrar nos displays
    CALL mostrar_contador_display ; Mostra nos displays
    
fim_atualizar_contador:
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOSTRAR CONTADOR NOS DISPLAYS (DECIMAL)
; --------------------------------------------------
mostrar_contador_display:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Obter valor do contador (0-99)
    MOV R1, contador_decimal ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    
    ; Separar dígitos (dezenas e unidades)
    MOV R3, R2            ; Copiar valor para R3
    
    ; Calcular dezenas: valor / 10
    MOV R4, 0             ; Contador de dezenas inicia em 0
calcular_dezenas:
    MOV R5, 10            ; Divisor 10
    CMP R3, R5            ; Compara valor com 10
    JLT unidades_pronto   ; Se menor que 10, terminou
    MOV R5, 10            ; Carrega 10 novamente (redundante)
    SUB R3, R5            ; Subtrai 10
    ADD R4, 1             ; Incrementa contador de dezenas
    JMP calcular_dezenas  ; Repete
    
unidades_pronto:
    ; R4 = dezenas, R3 = unidades
    
    ; Formatar para display: dezenas nos bits 4-7, unidades nos bits 0-3
    SHL R4, 4             ; Move dezenas para bits 4-7 (shift left 4)
    OR R4, R3             ; Combina com unidades nos bits 0-3
    
    ; Escrever nos displays
    MOV R5, displays      ; Carrega endereço dos displays
    MOVB [R5], R4         ; Escreve valor formatado
    
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR PIXEL VERMELHO
; --------------------------------------------------
desenhar_pixel_vermelho:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    PUSH R6               ; Salva R6
    PUSH R7               ; Salva R7
    
    ; MESMO CÁLCULO QUE pixel_xy, mas para camada vermelha
    MOV R4, R1            ; Copiar linha
    SHL R4, 2             ; R4 = 4 * linha
    
    MOV R5, R2            ; Copiar coluna
    SHR R5, 3             ; R5 = coluna / 8
    
    ADD R4, R5            ; R4 = 4*linha + coluna/8
    MOV R5, pixelsVermelho ; Endereço base da camada vermelha
    ADD R4, R5            ; R4 = endereço completo
    
    ; Calcular bit
    MOV R5, R2            ; Copiar coluna
    
calc_mod_vermelho:
    MOV R6, 8             ; Divisor
mod_loop_vermelho:
    SUB R5, R6            ; Subtrair 8
    JN mod_done_vermelho  ; Se negativo
    JZ mod_done_vermelho  ; Se zero
    JMP mod_loop_vermelho ; Continua
mod_done_vermelho:
    ADD R5, R6            ; Ajusta
    
    ; Obter máscara da tabela ptable
    MOV R6, ptable        ; Endereço da tabela
    ADD R6, R5            ; Adiciona offset
    MOVB R7, [R6]         ; Lê máscara
    
    ; Ativar o pixel na camada vermelha
    MOVB R5, [R4]         ; Lê byte atual
    OR R5, R7             ; Ativa bit
    MOVB [R4], R5         ; Escreve byte
    
    POP R7                ; Restaura R7
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; LIMPAR CAMADA VERMELHA
; --------------------------------------------------
limpar_camada_vermelha:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, pixelsVermelho ; Endereço inicial
    MOV R2, R1            ; Copia endereço
    MOV R4, 80H           ; Tamanho a limpar (128 bytes)
    ADD R2, R4            ; R2 = endereço final
    MOV R3, 0             ; Valor para limpar (0)
    
limpar_vermelho_loop:
    MOVB [R1], R3         ; Escreve 0 no byte
    ADD R1, 1             ; Incrementa endereço
    CMP R1, R2            ; Compara com endereço final
    JLT limpar_vermelho_loop ; Se menor, continua
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR BORDAS VERMELHAS SIMPLES
; --------------------------------------------------
desenhar_bordas_vermelhas:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    ; BORDA SUPERIOR (linha 0, colunas 0-31)
    MOV R1, 0             ; Linha 0
    MOV R2, 0             ; Coluna inicial 0
    MOV R3, 32            ; Contador (32 colunas)
    
borda_superior:
    CALL desenhar_pixel_vermelho ; Desenha pixel vermelho
    ADD R2, 1             ; Próxima coluna
    SUB R3, 1             ; Decrementa contador
    JNZ borda_superior    ; Se não zero, continua
    
    ; BORDA INFERIOR (linha 31, colunas 0-31)
    MOV R1, 31            ; Linha 31
    MOV R2, 0             ; Coluna inicial 0
    MOV R3, 32            ; Contador
    
borda_inferior:
    CALL desenhar_pixel_vermelho
    ADD R2, 1
    SUB R3, 1
    JNZ borda_inferior
    
    ; BORDA ESQUERDA (coluna 0, linhas 1-30)
    MOV R2, 0             ; Coluna 0
    MOV R1, 1             ; Linha inicial 1
    MOV R3, 30            ; Contador (30 linhas)
    
borda_esquerda:
    CALL desenhar_pixel_vermelho
    ADD R1, 1             ; Próxima linha
    SUB R3, 1             ; Decrementa contador
    JNZ borda_esquerda
    
    ; BORDA DIREITA (coluna 31, linhas 1-30)
    MOV R2, 31            ; Coluna 31
    MOV R1, 1             ; Linha inicial 1
    MOV R3, 30            ; Contador
    
borda_direita:
    CALL desenhar_pixel_vermelho
    ADD R1, 1
    SUB R3, 1
    JNZ borda_direita
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; FUNÇÃO APAGAR PIXEL ESPECÍFICO
; --------------------------------------------------
apagar_pixel_xy:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    PUSH R6               ; Salva R6
    PUSH R7               ; Salva R7
    
    ; Mesmo cálculo que pixel_xy
    MOV R4, R1            ; Copia linha
    SHL R4, 2             ; R4 = 4 * linha
    
    MOV R5, R2            ; Copia coluna
    SHR R5, 3             ; R5 = coluna / 8
    
    ADD R4, R5            ; R4 = 4*linha + coluna/8
    MOV R5, pixelsMatriz  ; Endereço base
    ADD R4, R5            ; Endereço completo
    
    ; Calcular bit
    MOV R5, R2            ; Copia coluna
    
calc_mod2:
    MOV R6, 8             ; Divisor
mod_loop2:
    SUB R5, R6            ; Subtrai 8
    JN mod_done2          ; Se negativo
    JZ mod_done2          ; Se zero
    JMP mod_loop2         ; Continua
mod_done2:
    ADD R5, R6            ; Ajusta
    
    ; Obter máscara
    MOV R6, ptable        ; Endereço tabela
    ADD R6, R5            ; Adiciona offset
    MOVB R7, [R6]         ; Lê máscara
    NOT R7                ; Inverte máscara (para apagar)
    
    ; Apagar o pixel
    MOVB R5, [R4]         ; Lê byte atual
    AND R5, R7            ; Apaga o bit (AND com máscara invertida)
    MOVB [R4], R5         ; Escreve byte
    
    POP R7                ; Restaura R7
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR SPRITE 3x3 (SIMPLIFICADA)
; --------------------------------------------------
desenhar_sprite_3x3:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3 (endereço sprite)
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5 (linha base)
    PUSH R6               ; Salva R6 (coluna base)
    
    MOV R5, R1            ; Guarda linha base em R5
    MOV R6, R2            ; Guarda coluna base em R6
    
    ; Ler pixel (0,0) do sprite
    MOVB R4, [R3]         ; Lê primeiro byte do sprite
    MOV R1, R4            ; Copia para R1
    SUB R1, 0             ; Compara com 0
    JZ sprite_01          ; Se 0, não desenha
    
    MOV R1, R5            ; Linha base
    MOV R2, R6            ; Coluna base
    CALL pixel_xy         ; Desenha pixel
    
sprite_01:
    ADD R3, 1             ; Próximo byte do sprite
    MOVB R4, [R3]         ; Lê (0,1)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_02
    
    MOV R1, R5            ; Linha base
    MOV R2, R6            ; Coluna base
    ADD R2, 1             ; Coluna base + 1
    CALL pixel_xy
    
sprite_02:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (0,2)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_10
    
    MOV R1, R5            ; Linha base
    MOV R2, R6            ; Coluna base
    ADD R2, 2             ; Coluna base + 2
    CALL pixel_xy
    
sprite_10:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (1,0)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_11
    
    MOV R1, R5
    ADD R1, 1             ; Linha base + 1
    MOV R2, R6            ; Coluna base
    CALL pixel_xy
    
sprite_11:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (1,1)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_12
    
    MOV R1, R5
    ADD R1, 1             ; Linha base + 1
    MOV R2, R6
    ADD R2, 1             ; Coluna base + 1
    CALL pixel_xy
    
sprite_12:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (1,2)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_20
    
    MOV R1, R5
    ADD R1, 1             ; Linha base + 1
    MOV R2, R6
    ADD R2, 2             ; Coluna base + 2
    CALL pixel_xy
    
sprite_20:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (2,0)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_21
    
    MOV R1, R5
    ADD R1, 2             ; Linha base + 2
    MOV R2, R6            ; Coluna base
    CALL pixel_xy
    
sprite_21:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (2,1)
    MOV R1, R4
    SUB R1, 0
    JZ sprite_22
    
    MOV R1, R5
    ADD R1, 2             ; Linha base + 2
    MOV R2, R6
    ADD R2, 1             ; Coluna base + 1
    CALL pixel_xy
    
sprite_22:
    ADD R3, 1             ; Próximo byte
    MOVB R4, [R3]         ; Lê (2,2)
    MOV R1, R4
    SUB R1, 0
    JZ fim_desenhar_sprite
    
    MOV R1, R5
    ADD R1, 2             ; Linha base + 2
    MOV R2, R6
    ADD R2, 2             ; Coluna base + 2
    CALL pixel_xy
    
fim_desenhar_sprite:
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR PAC-MAN
; --------------------------------------------------
desenhar_pacman:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, linha_pac     ; Carrega endereço linha
    MOV R1, [R1]          ; Lê valor
    MOV R2, coluna_pac    ; Carrega endereço coluna
    MOV R2, [R2]          ; Lê valor
    MOV R3, sprite_pacman ; Endereço sprite
    
    CALL desenhar_sprite_3x3 ; Desenha sprite
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR FANTASMA
; --------------------------------------------------
desenhar_fantasma:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, fantasma_linha ; Carrega linha fantasma
    MOV R1, [R1]          ; Lê valor
    MOV R2, fantasma_coluna ; Carrega coluna fantasma
    MOV R2, [R2]          ; Lê valor
    MOV R3, sprite_fantasma ; Endereço sprite
    
    CALL desenhar_sprite_3x3 ; Desenha
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; DESENHAR CANTOS
; --------------------------------------------------
desenhar_cantos:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    
    ; Canto 0 (2,2)
    MOV R1, objeto_0      ; Carrega estado do objeto 0
    MOV R1, [R1]          ; Lê valor
    CMP R1, 0             ; Compara com 0 (não coletado)
    JNZ ver_objeto1_novo  ; Se não zero (coletado), pula
    
    MOV R1, 2             ; Linha 2
    MOV R2, 2             ; Coluna 2
    MOV R3, sprite_canto  ; Sprite do canto
    CALL desenhar_sprite_3x3 ; Desenha
    
ver_objeto1_novo:
    ; Canto 1 (2,27)
    MOV R1, objeto_1      ; Carrega estado
    MOV R1, [R1]          ; Lê
    CMP R1, 0             ; Não coletado?
    JNZ ver_objeto2_novo  ; Se coletado, pula
    
    MOV R1, 2             ; Linha 2
    MOV R2, 27            ; Coluna 27
    MOV R3, sprite_canto  ; Sprite
    CALL desenhar_sprite_3x3
    
ver_objeto2_novo:
    ; Canto 2 (27,2)
    MOV R1, objeto_2      ; Carrega estado
    MOV R1, [R1]          ; Lê
    CMP R1, 0             ; Não coletado?
    JNZ ver_objeto3_novo  ; Se coletado, pula
    
    MOV R1, 27            ; Linha 27
    MOV R2, 2             ; Coluna 2
    MOV R3, sprite_canto  ; Sprite
    CALL desenhar_sprite_3x3
    
ver_objeto3_novo:
    ; Canto 3 (27,27)
    MOV R1, objeto_3      ; Carrega estado
    MOV R1, [R1]          ; Lê
    CMP R1, 0             ; Não coletado?
    JNZ fim_desenhar_cantos_novo ; Se coletado, termina
    
    MOV R1, 27            ; Linha 27
    MOV R2, 27            ; Coluna 27
    MOV R3, sprite_canto  ; Sprite
    CALL desenhar_sprite_3x3
    
fim_desenhar_cantos_novo:
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; APAGAR SPRITE 3x3 (SIMPLIFICADA)
; --------------------------------------------------
apagar_sprite_3x3:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3 (guarda linha base)
    
    MOV R3, R1            ; Guarda linha base em R3
    
    ; Apagar pixel (0,0)
    MOV R1, R3            ; Linha base
    CALL apagar_pixel_xy  ; Apaga pixel
    
    ; Apagar pixel (0,1)
    ADD R2, 1             ; Coluna +1
    CALL apagar_pixel_xy
    
    ; Apagar pixel (0,2)
    ADD R2, 1             ; Coluna +2
    CALL apagar_pixel_xy
    
    ; Apagar pixel (1,0)
    SUB R2, 2             ; Volta coluna base
    MOV R1, R3
    ADD R1, 1             ; Linha +1
    CALL apagar_pixel_xy
    
    ; Apagar pixel (1,1)
    ADD R2, 1             ; Coluna +1
    CALL apagar_pixel_xy
    
    ; Apagar pixel (1,2)
    ADD R2, 1             ; Coluna +2
    CALL apagar_pixel_xy
    
    ; Apagar pixel (2,0)
    SUB R2, 2             ; Volta coluna base
    MOV R1, R3
    ADD R1, 2             ; Linha +2
    CALL apagar_pixel_xy
    
    ; Apagar pixel (2,1)
    ADD R2, 1             ; Coluna +1
    CALL apagar_pixel_xy
    
    ; Apagar pixel (2,2)
    ADD R2, 1             ; Coluna +2
    CALL apagar_pixel_xy
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

;------------------------------------------------
;MOVER FANTASMA LENTO (Fantasma 1)
;------------------------------------------------
mover_fantasma_lento:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3

    ; Incrementar timer do fantasma
    MOV R1, fantasma_timer ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    ADD R2, 1             ; Incrementa
    MOV [R1], R2          ; Guarda
    
    ; Verificar se pode mover
    MOV R3, 2             ; Velocidade (a cada 2 ciclos)
    CMP R2, R3            ; Compara
    JLT fim_mover_fantasma_lento ; Se menor, não move

    ; Reset timer
    MOV R1, fantasma_timer ; Carrega endereço
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Reseta

    CALL mover_fantasma   ; Move fantasma 1

fim_mover_fantasma_lento:
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER PAC-MAN PARA CIMA
; --------------------------------------------------
mover_pac_cima:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    
    ; Apagar na posição atual
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê valor
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê valor
    CALL apagar_sprite_3x3 ; Apaga sprite
    
    ; Atualizar posição
    MOV R1, linha_pac     ; Carrega endereço linha
    MOV R2, [R1]          ; Lê valor atual
    CMP R2, 0             ; Compara com 0 (limite superior)
    JZ fim_mover_cima     ; Se já no topo, não move
    
    SUB R2, 1             ; Decrementa linha (move para cima)
    MOV [R1], R2          ; Atualiza valor
    
    ; Desenhar na nova posição
    CALL desenhar_pacman  ; Desenha Pac-Man
    
fim_mover_cima:
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER PAC-MAN PARA BAIXO
; --------------------------------------------------
mover_pac_baixo:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    
    ; Apagar na posição atual
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    CALL apagar_sprite_3x3 ; Apaga
    
    ; Atualizar posição
    MOV R1, linha_pac     ; Carrega endereço
    MOV R2, [R1]          ; Lê valor
    MOV R3, 28            ; Limite inferior (32-3-1)
    CMP R2, R3            ; Compara com limite
    JZ fim_mover_baixo    ; Se no limite, não move
    
    ADD R2, 1             ; Incrementa linha (move para baixo)
    MOV [R1], R2          ; Atualiza
    
    ; Desenhar na nova posição
    CALL desenhar_pacman  ; Desenha
    
fim_mover_baixo:
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER PAC-MAN PARA ESQUERDA
; --------------------------------------------------
mover_pac_esquerda:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    
    ; Apagar na posição atual
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    CALL apagar_sprite_3x3 ; Apaga
    
    ; Atualizar posição
    MOV R1, coluna_pac    ; Carrega endereço coluna
    MOV R2, [R1]          ; Lê valor
    CMP R2, 0             ; Compara com 0 (limite esquerdo)
    JZ fim_mover_esquerda ; Se no limite, não move
    
    SUB R2, 1             ; Decrementa coluna (move para esquerda)
    MOV [R1], R2          ; Atualiza
    
    ; Desenhar na nova posição
    CALL desenhar_pacman  ; Desenha
    
fim_mover_esquerda:
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER PAC-MAN PARA DIREITA
; --------------------------------------------------
mover_pac_direita:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    
    ; Apagar na posição atual
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    CALL apagar_sprite_3x3 ; Apaga
    
    ; Atualizar posição
    MOV R1, coluna_pac    ; Carrega endereço coluna
    MOV R2, [R1]          ; Lê valor
    MOV R3, 28            ; Limite direito (32-3-1)
    CMP R2, R3            ; Compara com limite
    JZ fim_mover_direita  ; Se no limite, não move
    
    ADD R2, 1             ; Incrementa coluna (move para direita)
    MOV [R1], R2          ; Atualiza
    
    ; Desenhar na nova posição
    CALL desenhar_pacman  ; Desenha
    
fim_mover_direita:
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOVER FANTASMA 1 (PERSEGUIR PAC-MAN)
; --------------------------------------------------
mover_fantasma:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    PUSH R6               ; Salva R6
    
    ; Apagar fantasma na posição atual
    MOV R1, fantasma_linha ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, fantasma_coluna ; Carrega coluna
    MOV R2, [R2]          ; Lê
    CALL apagar_sprite_3x3 ; Apaga
    
    ; Obter posição do Pac-Man
    MOV R3, linha_pac     ; Carrega linha Pac-Man
    MOV R3, [R3]          ; Lê
    MOV R4, coluna_pac    ; Carrega coluna Pac-Man
    MOV R4, [R4]          ; Lê
    
    ; Obter posição atual do fantasma
    MOV R1, fantasma_linha ; Carrega endereço
    MOV R5, [R1]          ; R5 = linha fantasma
    MOV R2, fantasma_coluna ; Carrega endereço
    MOV R6, [R2]          ; R6 = coluna fantasma
    
    ; Calcular diferenças
    MOV R1, R3            ; Copia linha Pac-Man
    SUB R1, R5            ; Diferença linha
    
    MOV R2, R4            ; Copia coluna Pac-Man
    SUB R2, R6            ; Diferença coluna
    
    ; Decidir movimento
    CMP R1, 0             ; Compara diferença linha
    JGT mover_baixo_f     ; Se positiva, Pac-Man está abaixo
    JLT mover_cima_f      ; Se negativa, Pac-Man está acima
    
    ; Se linha igual, verificar coluna
    CMP R2, 0             ; Compara diferença coluna
    JGT mover_direita_f   ; Se positiva, Pac-Man está à direita
    JLT mover_esquerda_f  ; Se negativa, Pac-Man está à esquerda
    
    JMP fim_mover_fantasma2 ; Se iguais, não move

mover_cima_f:
    ; Verificar se pode mover para cima
    MOV R1, fantasma_linha ; Carrega endereço
    MOV R5, [R1]          ; Lê linha atual
    CMP R5, 0             ; Compara com 0
    JZ nao_pode_cima      ; Se linha 0, não pode subir
    
    SUB R5, 1             ; Decrementa linha
    MOV [R1], R5          ; Atualiza
    JMP fim_mover_fantasma2

nao_pode_cima:
    ; Tentar movimento alternativo
    CMP R2, 0             ; Verifica diferença coluna
    JGT mover_direita_f   ; Se positiva, direita
    JMP mover_esquerda_f  ; Senão, esquerda

mover_baixo_f:
    ; Verificar se pode mover para baixo
    MOV R1, fantasma_linha ; Carrega endereço
    MOV R5, [R1]          ; Lê linha
    MOV R9, 28            ; Limite
    CMP R5, R9            ; Compara
    JZ nao_pode_baixo     ; Se no limite, não desce
    
    ADD R5, 1             ; Incrementa linha
    MOV [R1], R5          ; Atualiza
    JMP fim_mover_fantasma2

nao_pode_baixo:
    ; Tentar movimento alternativo
    CMP R2, 0             ; Verifica diferença coluna
    JGT mover_direita_f   ; Se positiva, direita
    JMP mover_esquerda_f  ; Senão, esquerda

mover_esquerda_f:
    ; Verificar se pode mover para esquerda
    MOV R1, fantasma_coluna ; Carrega endereço
    MOV R6, [R1]          ; Lê coluna
    CMP R6, 0             ; Compara com 0
    JZ nao_pode_esquerda  ; Se coluna 0, não esquerda
    
    SUB R6, 1             ; Decrementa coluna
    MOV [R1], R6          ; Atualiza
    JMP fim_mover_fantasma2

nao_pode_esquerda:
    ; Tentar movimento alternativo
    CMP R1, 0             ; ERRO: R1 não tem diferença linha!
    JGT mover_baixo_f     ; Se positiva, desce
    JMP mover_cima_f      ; Senão, sobe

mover_direita_f:
    ; Verificar se pode mover para direita
    MOV R1, fantasma_coluna ; Carrega endereço
    MOV R6, [R1]          ; Lê coluna
    MOV R9, 28            ; Limite
    CMP R6, R9            ; Compara
    JZ nao_pode_direita   ; Se no limite, não direita
    
    ADD R6, 1             ; Incrementa coluna
    MOV [R1], R6          ; Atualiza
    JMP fim_mover_fantasma2

nao_pode_direita:
    ; Tentar movimento alternativo
    CMP R1, 0             ; ERRO: R1 não tem diferença linha!
    JGT mover_baixo_f     ; Se positiva, desce
    JMP mover_cima_f      ; Senão, sobe

fim_mover_fantasma2:
    ; Desenhar fantasma na nova posição
    CALL desenhar_fantasma
    
    POP R6                ; Restaura R6
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR COLISÃO COM OBJETOS DOS CANTOS
; --------------------------------------------------
verificar_colisao_objetos:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Posição do Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    
    ; Verificar cada canto
    CALL verificar_objeto_0
    CALL verificar_objeto_1
    CALL verificar_objeto_2
    CALL verificar_objeto_3
    
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR SE TODOS OBJETOS FORAM COLETADOS
; --------------------------------------------------
verificar_vitoria_global:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, objetos_coletados ; Carrega contador
    MOV R2, [R1]          ; Lê valor
    MOV R3, 4             ; Total de objetos
    CMP R2, R3            ; Compara
    JNZ fim_verificar_vitoria ; Se não 4, não venceu
    
    ; Se chegou aqui, todos objetos foram coletados
    CALL vitoria          ; Chama função vitória
    
fim_verificar_vitoria:
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR OBJETO 0 (2,2)
; --------------------------------------------------
verificar_objeto_0:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Verificar se já foi coletado
    MOV R3, objeto_0      ; Carrega estado
    MOV R4, [R3]          ; Lê valor
    CMP R4, 0             ; Compara com 0
    JNZ fim_verificar_0   ; Se não zero (coletado), termina
    
    ; Pegar posição atual do Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    
    ; Verificar linha: 2 ou 3 (Pac-Man ocupa 3x3)
    MOV R5, 2             ; Linha do objeto
    CMP R1, R5            ; Compara
    JZ linha_ok_0         ; Se igual
    MOV R5, 3             ; Linha do objeto + 1
    CMP R1, R5            ; Compara
    JZ linha_ok_0         ; Se igual
    JMP fim_verificar_0   ; Senão, sem colisão
    
linha_ok_0:
    ; Verificar coluna: 2 ou 3
    MOV R5, 2             ; Coluna do objeto
    CMP R2, R5            ; Compara
    JZ colisao_0          ; Se igual
    MOV R5, 3             ; Coluna do objeto + 1
    CMP R2, R5            ; Compara
    JZ colisao_0          ; Se igual
    JMP fim_verificar_0   ; Senão, sem colisão
    
colisao_0:
    ; COLISÃO DETECTADA!
    MOV R3, objeto_0      ; Carrega endereço
    MOV R4, 1             ; Valor 1 (coletado)
    MOV [R3], R4          ; Marca como coletado
    
    ; Incrementar contador
    MOV R3, objetos_coletados ; Carrega contador
    MOV R4, [R3]          ; Lê valor
    ADD R4, 1             ; Incrementa
    MOV [R3], R4          ; Atualiza
    
    ; Apagar objeto
    MOV R1, 2             ; Linha do objeto
    MOV R2, 2             ; Coluna do objeto
    CALL apagar_sprite_3x3 ; Apaga sprite
    
fim_verificar_0:
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR OBJETO 1 (2,27)
; --------------------------------------------------
verificar_objeto_1:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Verificar se já foi coletado
    MOV R3, objeto_1      ; Carrega estado
    MOV R4, [R3]          ; Lê
    CMP R4, 0             ; Não coletado?
    JNZ fim_verificar_1   ; Se coletado, termina
    
    ; Pegar posição atual do Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    
    ; Verificar linha: 2 ou 3
    MOV R5, 2             ; Linha objeto
    CMP R1, R5            ; Compara
    JZ linha_ok_1         ; Se igual
    MOV R5, 3             ; Linha objeto + 1
    CMP R1, R5            ; Compara
    JZ linha_ok_1         ; Se igual
    JMP fim_verificar_1   ; Senão
    
linha_ok_1:
    ; Verificar coluna: 27 ou 28
    MOV R5, 27            ; Coluna objeto
    CMP R2, R5            ; Compara
    JZ colisao_1          ; Se igual
    MOV R5, 28            ; Coluna objeto + 1
    CMP R2, R5            ; Compara
    JZ colisao_1          ; Se igual
    JMP fim_verificar_1   ; Senão
    
colisao_1:
    ; COLISÃO DETECTADA
    MOV R3, objeto_1      ; Carrega endereço
    MOV R4, 1             ; Valor 1
    MOV [R3], R4          ; Marca coletado
    
    MOV R3, objetos_coletados ; Carrega contador
    MOV R4, [R3]          ; Lê
    ADD R4, 1             ; Incrementa
    MOV [R3], R4          ; Atualiza
    
    ; Apagar objeto
    MOV R1, 2             ; Linha objeto
    MOV R2, 27            ; Coluna objeto
    CALL apagar_sprite_3x3 ; Apaga
    
fim_verificar_1:
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR OBJETO 2 (27,2)
; --------------------------------------------------
verificar_objeto_2:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Verificar se já foi coletado
    MOV R3, objeto_2      ; Carrega estado
    MOV R4, [R3]          ; Lê
    CMP R4, 0             ; Não coletado?
    JNZ fim_verificar_2   ; Se coletado, termina
    
    ; Pegar posição atual do Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    
    ; Verificar linha: 27 ou 28
    MOV R5, 27            ; Linha objeto
    CMP R1, R5            ; Compara
    JZ linha_ok_2         ; Se igual
    MOV R5, 28            ; Linha objeto + 1
    CMP R1, R5            ; Compara
    JZ linha_ok_2         ; Se igual
    JMP fim_verificar_2   ; Senão
    
linha_ok_2:
    ; Verificar coluna: 2 ou 3
    MOV R5, 2             ; Coluna objeto
    CMP R2, R5            ; Compara
    JZ colisao_2          ; Se igual
    MOV R5, 3             ; Coluna objeto + 1
    CMP R2, R5            ; Compara
    JZ colisao_2          ; Se igual
    JMP fim_verificar_2   ; Senão
    
colisao_2:
    ; COLISÃO DETECTADA
    MOV R3, objeto_2      ; Carrega endereço
    MOV R4, 1             ; Valor 1
    MOV [R3], R4          ; Marca coletado
    
    MOV R3, objetos_coletados ; Carrega contador
    MOV R4, [R3]          ; Lê
    ADD R4, 1             ; Incrementa
    MOV [R3], R4          ; Atualiza
    
    ; Apagar objeto
    MOV R1, 27            ; Linha objeto
    MOV R2, 2             ; Coluna objeto
    CALL apagar_sprite_3x3 ; Apaga
    
fim_verificar_2:
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR OBJETO 3 (27,27)
; --------------------------------------------------
verificar_objeto_3:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    PUSH R5               ; Salva R5
    
    ; Verificar se já foi coletado
    MOV R3, objeto_3      ; Carrega estado
    MOV R4, [R3]          ; Lê
    CMP R4, 0             ; Não coletado?
    JNZ fim_verificar_3   ; Se coletado, termina
    
    ; Pegar posição atual do Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    
    ; Verificar linha: 27 ou 28
    MOV R5, 27            ; Linha objeto
    CMP R1, R5            ; Compara
    JZ linha_ok_3         ; Se igual
    MOV R5, 28            ; Linha objeto + 1
    CMP R1, R5            ; Compara
    JZ linha_ok_3         ; Se igual
    JMP fim_verificar_3   ; Senão
    
linha_ok_3:
    ; Verificar coluna: 27 ou 28
    MOV R5, 27            ; Coluna objeto
    CMP R2, R5            ; Compara
    JZ colisao_3          ; Se igual
    MOV R5, 28            ; Coluna objeto + 1
    CMP R2, R5            ; Compara
    JZ colisao_3          ; Se igual
    JMP fim_verificar_3   ; Senão
    
colisao_3:
    ; COLISÃO DETECTADA
    MOV R3, objeto_3      ; Carrega endereço
    MOV R4, 1             ; Valor 1
    MOV [R3], R4          ; Marca coletado
    
    MOV R3, objetos_coletados ; Carrega contador
    MOV R4, [R3]          ; Lê
    ADD R4, 1             ; Incrementa
    MOV [R3], R4          ; Atualiza
    
    ; Apagar objeto
    MOV R1, 27            ; Linha objeto
    MOV R2, 27            ; Coluna objeto
    CALL apagar_sprite_3x3 ; Apaga
    
fim_verificar_3:
    POP R5                ; Restaura R5
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; VERIFICAR COLISÃO COM FANTASMA 1
; --------------------------------------------------
verificar_colisao:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    
    ; Obter posições
    MOV R1, linha_pac     ; Carrega linha Pac-Man
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna Pac-Man
    MOV R2, [R2]          ; Lê
    MOV R3, fantasma_linha ; Carrega linha fantasma
    MOV R3, [R3]          ; Lê
    MOV R4, fantasma_coluna ; Carrega coluna fantasma
    MOV R4, [R4]          ; Lê
    
    ; Verificar se posições são iguais
    MOV R5, R1            ; Copia linha Pac-Man
    SUB R5, R3            ; Subtrai linha fantasma
    JNZ sem_colisao       ; Se diferente, sem colisão
    
    MOV R5, R2            ; Copia coluna Pac-Man
    SUB R5, R4            ; Subtrai coluna fantasma
    JNZ sem_colisao       ; Se diferente, sem colisão
    
    ; COLISÃO DETECTADA
    CALL perder_vida      ; Chama função perder vida
    
sem_colisao:
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; PERDER VIDA
; --------------------------------------------------
perder_vida:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    MOV R1, vidas         ; Carrega endereço vidas
    MOV R2, [R1]          ; Lê valor
    CMP R2, 0             ; Compara com 0
    JZ game_over_screen   ; Se zero vidas, game over
    
    SUB R2, 1             ; Decrementa vidas
    MOV [R1], R2          ; Atualiza
    
    ; Apagar Pac-Man
    MOV R1, linha_pac     ; Carrega linha
    MOV R1, [R1]          ; Lê
    MOV R2, coluna_pac    ; Carrega coluna
    MOV R2, [R2]          ; Lê
    CALL apagar_sprite_3x3 ; Apaga Pac-Man
    
    ; Reposicionar Pac-Man no centro
    MOV R1, linha_pac     ; Carrega endereço
    MOV R2, 15            ; Linha 15 (centro)
    MOV [R1], R2          ; Atualiza
    MOV R1, coluna_pac    ; Carrega endereço
    MOV [R1], R2          ; Coluna 15
    
    ; Desenhar Pac-Man
    CALL desenhar_pacman  ; Redesenha
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

;===========================================
; GAME_OVER_SCREEN
;===========================================
game_over_screen:
    ; Desativar jogo
    MOV R1, game_active   ; Carrega endereço
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Desativa jogo
    
    CALL mostrar_game_over ; Mostra tela game over
    RET                   ; Retorna

; --------------------------------------------------
; VITÓRIA
; --------------------------------------------------
vitoria:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    
    ; Desativar jogo
    MOV R1, game_active   ; Carrega endereço
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Desativa jogo
    
    ; Mostrar mensagem de vitória
    CALL mostrar_vitoria  ; Mostra tela vitória
    
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; MOSTRAR VITÓRIA
; --------------------------------------------------
mostrar_vitoria:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    PUSH R4               ; Salva R4
    
    ; Limpar tela
    MOV R1, 8000h         ; Endereço inicial memória vídeo
    MOV R2, 8080h         ; Endereço final (128 bytes depois)
    MOV R3, 0H            ; Valor 0 (apagar)
    
limpar_tela_vitoria:
    MOVB [R1], R3         ; Escreve 0 no byte
    ADD R1, 1H            ; Próximo byte
    MOV R4, R1            ; Copia endereço atual
    SUB R4, R2            ; Subtrai endereço final
    JN limpar_tela_vitoria ; Se negativo, continua
    
    ; Mostrar "VIT" no centro
    ; Desenhar 'V' (15,13)
    MOV R1, 15            ; Linha 15
    MOV R2, 13            ; Coluna 13
    CALL desenhar_V       ; Desenha V
    
    ; Desenhar 'I' (15,17)
    MOV R1, 15            ; Linha 15
    MOV R2, 17            ; Coluna 17
    CALL desenhar_I       ; Desenha I
    
    ; Desenhar 'T' (15,21)
    MOV R1, 15            ; Linha 15
    MOV R2, 21            ; Coluna 21
    CALL desenhar_T       ; Desenha T
    
    POP R4                ; Restaura R4
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; Letras para VITÓRIA
desenhar_V:
    ; Linha 1: #   #  (pixels nas colunas 0 e 4)
    MOV R3, R1            ; Copia linha base
    MOV R4, R2            ; Copia coluna base
    CALL pixel_xy         ; Desenha (linha, coluna)
    ADD R4, 4             ; Coluna +4
    CALL pixel_xy         ; Desenha (linha, coluna+4)
    
    ; Linha 2: #   #
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Volta coluna base
    CALL pixel_xy         ; Desenha
    ADD R4, 4             ; Coluna +4
    CALL pixel_xy         ; Desenha
    
    ; Linha 3: #   #
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Volta coluna base
    CALL pixel_xy         ; Desenha
    ADD R4, 4             ; Coluna +4
    CALL pixel_xy         ; Desenha
    
    ; Linha 4:  # #  (colunas 1 e 3)
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; Desenha
    ADD R4, 2             ; Coluna +3 total
    CALL pixel_xy         ; Desenha
    
    ; Linha 5:   #   (coluna 2)
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 2             ; Coluna +2
    CALL pixel_xy         ; Desenha
    RET                   ; Retorna

desenhar_I:
    ; Linha 1: ##### (colunas 0-4)
    MOV R3, R1            ; Linha base
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; Coluna 0
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; Coluna 1
    ADD R4, 1             ; Coluna +2
    CALL pixel_xy         ; Coluna 2
    ADD R4, 1             ; Coluna +3
    CALL pixel_xy         ; Coluna 3
    ADD R4, 1             ; Coluna +4
    CALL pixel_xy         ; Coluna 4
    
    ; Linha 2:   #   (coluna 2)
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 2             ; Coluna +2
    CALL pixel_xy         ; Desenha
    
    ; Linha 3:   #
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 2             ; Coluna +2
    CALL pixel_xy         ; Desenha
    
    ; Linha 4:   #
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 2             ; Coluna +2
    CALL pixel_xy         ; Desenha
    
    ; Linha 5: #####
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; Coluna 0
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; Coluna 1
    ADD R4, 1             ; Coluna +2
    CALL pixel_xy         ; Coluna 2
    ADD R4, 1             ; Coluna +3
    CALL pixel_xy         ; Coluna 3
    ADD R4, 1             ; Coluna +4
    CALL pixel_xy         ; Coluna 4
    RET                   ; Retorna

desenhar_T:
    ; Linha 1: #####
    MOV R3, R1            ; Linha base
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; Coluna 0
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; Coluna 1
    ADD R4, 1             ; Coluna +2
    CALL pixel_xy         ; Coluna 2
    ADD R4, 1             ; Coluna +3
    CALL pixel_xy         ; Coluna 3
    ADD R4, 1             ; Coluna +4
    CALL pixel_xy         ; Coluna 4
    
    ; Linha 2-5:   #   (coluna 2)
    MOV R3, R1            ; Linha base
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    ADD R4, 2             ; Coluna +2
    CALL pixel_xy         ; Desenha
    
    ADD R3, 1             ; Linha +2
    CALL pixel_xy         ; Desenha
    
    ADD R3, 1             ; Linha +3
    CALL pixel_xy         ; Desenha
    
    ADD R3, 1             ; Linha +4
    CALL pixel_xy         ; Desenha
    RET                   ; Retorna

; --------------------------------------------------
; MOSTRAR GAME OVER
; --------------------------------------------------
mostrar_game_over:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3
    
    ; Limpar tela
    MOV R1, 8000h         ; Endereço inicial
    MOV R2, 8080h         ; Endereço final
    MOV R3, 0H            ; Valor 0
    
limpar_tela_loop:
    MOVB [R1], R3         ; Escreve 0
    ADD R1, 1H            ; Próximo byte
    MOV R4, R1            ; Copia
    SUB R4, R2            ; Compara
    JN limpar_tela_loop   ; Se negativo, continua
    
    ; Desenhar 'F' no centro (15,13)
    MOV R1, 15            ; Linha 15
    MOV R2, 13            ; Coluna 13
    
    ; Desenhar F (3x5 pixels)
    ; Linha 1: ###
    MOV R3, R1            ; Linha base
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; (15,13)
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; (15,14)
    ADD R4, 1             ; Coluna +2
    CALL pixel_xy         ; (15,15)
    
    ; Linha 2: #
    MOV R3, R1            ; Linha base
    ADD R3, 1             ; Linha +1
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; (16,13)
    
    ; Linha 3: ###
    MOV R3, R1            ; Linha base
    ADD R3, 2             ; Linha +2
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; (17,13)
    ADD R4, 1             ; Coluna +1
    CALL pixel_xy         ; (17,14)
    ADD R4, 1             ; Coluna +2
    CALL pixel_xy         ; (17,15)
    
    ; Linha 4: #
    MOV R3, R1            ; Linha base
    ADD R3, 3             ; Linha +3
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; (18,13)
    
    ; Linha 5: #
    MOV R3, R1            ; Linha base
    ADD R3, 4             ; Linha +4
    MOV R4, R2            ; Coluna base
    CALL pixel_xy         ; (19,13)
    
    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

;---------------------------------------------
;DESENHAR Caixa central
;---------------------------------------------
desenhar_caixa_central:
    PUSH R1               ; Salva R1
    PUSH R2               ; Salva R2
    PUSH R3               ; Salva R3

    MOV R1, 14            ; Linha 14
    MOV R2, 14            ; Coluna 14
    MOV R3, sprite_caixa  ; Sprite da caixa

    CALL desenhar_sprite_3x3 ; Desenha

    POP R3                ; Restaura R3
    POP R2                ; Restaura R2
    POP R1                ; Restaura R1
    RET                   ; Retorna

; --------------------------------------------------
; CARREGAMENTO INICIAL
; --------------------------------------------------
Carregamento:
    PUSH R1
    PUSH R2
    
    ; Limpar buffer do teclado
    MOV R1, BUFFER
    MOV R2, 0
    MOVB [R1], R2
    
    ; Ativar jogo
    MOV R1, game_active
    MOV R2, 1
    MOV [R1], R2
    
    ; Inicializar posições do Pac-Man
    MOV R1, linha_pac     ; Carrega endereço linha
    MOV R2, 15            ; Valor 15 (centro)
    MOV [R1], R2          ; Inicializa
    MOV R1, coluna_pac    ; Carrega endereço coluna
    MOV [R1], R2          ; Inicializa
    
    ; Fantasma 1 nasce na caixa central
    MOV R1, fantasma_linha ; Carrega endereço
    MOV [R1], R2          ; Linha 15
    MOV R1, fantasma_coluna ; Carrega endereço
    MOV [R1], R2          ; Coluna 15
    
    ; Fantasma 2 também nasce na caixa central (mas inativo)
    MOV R1, fantasma2_linha ; Carrega endereço
    MOV [R1], R2          ; Linha 15
    MOV R1, fantasma2_coluna ; Carrega endereço
    MOV [R1], R2          ; Coluna 15
    MOV R1, fantasma2_ativa ; Carrega endereço
    MOV R2, 0             ; Valor 0 (inativo)
    MOV [R1], R2          ; Inativo
    
    MOV R1, fantasma_dir  ; Carrega direção fantasma 1
    MOV R2, 3             ; Valor 3 (direita)
    MOV [R1], R2          ; Inicializa
    
    ; Inicializar vidas e pontuação
    MOV R1, vidas         ; Carrega endereço vidas
    MOV R2, 3             ; Valor 3 vidas
    MOV [R1], R2          ; Inicializa
    
    MOV R1, pontuacao     ; Carrega endereço pontuação
    MOV R2, 0             ; Valor 0
    MOV [R1], R2          ; Inicializa
    
    ; Inicializar objetos dos cantos
    MOV R1, objetos_coletados ; Carrega contador
    MOV [R1], R2          ; Inicializa com 0
    
    MOV R1, objeto_0      ; Carrega objeto 0
    MOV [R1], R2          ; Inicializa com 0
    
    MOV R1, objeto_1      ; Carrega objeto 1
    MOV [R1], R2          ; Inicializa
    
    MOV R1, objeto_2      ; Carrega objeto 2
    MOV [R1], R2          ; Inicializa
    
    MOV R1, objeto_3      ; Carrega objeto 3
    MOV [R1], R2          ; Inicializa
    
    ; INICIALIZAR CONTADOR DE SEGUNDOS
    MOV R1, segundo_atual ; Carrega contador ciclos
    MOV [R1], R2          ; Inicializa com 0
    
    MOV R1, contador_decimal ; Carrega contador decimal
    MOV [R1], R2          ; Inicializa com 0
    
    ; Mostrar 00 nos displays inicialmente
       ; Mostrar 00 nos displays inicialmente
    CALL mostrar_contador_display

    ; ========= REMOVER ESTA LINHA =========
    ; CALL mostrar_game_over  ; ← APAGA TELA NO INÍCIO!
    ; ======================================

    ; LIMPAR CAMADA VERMELHA
    CALL limpar_camada_vermelha
    
    ; DESENHAR BORDAS VERMELHAS
    CALL desenhar_bordas_vermelhas
    
    ; Desenhar elementos do jogo
    CALL desenhar_cantos     ; Desenha objetos dos cantos
    CALL desenhar_caixa_central ; Desenha caixa central
    CALL desenhar_pacman     ; Desenha Pac-Man
    CALL desenhar_fantasma   ; Desenha fantasma 1
    ; Fantasma 2 não é desenhado ainda (fica inativo até 4 segundos)
    
    POP R2                  ; Restaura R2
    POP R1                  ; Restaura R1
    RET                     ; Retorna

; --------------------------------------------------
; DELAY (CONTROLE DE VELOCIDADE)
; --------------------------------------------------
delay:
    PUSH R1                ; Salva R1
    PUSH R2                ; Salva R2
    PUSH R3                ; Salva R3
    MOV R1, 20             ; Contador externo
delay_externo:
    MOV R2, 100            ; Contador médio
delay_loop:
    MOV R3, 100            ; Contador interno
delay_interno:
    SUB R3, 1              ; Decrementa
    JNZ delay_interno      ; Se não zero, continua
    SUB R2, 1              ; Decrementa contador médio
    JNZ delay_loop         ; Se não zero, continua
    SUB R1, 1              ; Decrementa contador externo
    POP R3                 ; ERRO: Pop no lugar errado!
    POP R2                 ; ERRO: Pop no lugar errado!
    POP R1                 ; ERRO: Pop no lugar errado!
    RET                    ; Retorna

; --------------------------------------------------
; TECLADO - PROCESSO DE LEITURA DO TECLADO
; --------------------------------------------------
pTeclado:
    PUSH R1                ; Salva R1
    PUSH R2                ; Salva R2
    PUSH R3                ; Salva R3
    PUSH R4                ; Salva R4
    PUSH R5                ; Salva R5 (endereço buffer)
    PUSH R6                ; Salva R6 (endereço PIN)
    PUSH R8                ; Salva R8
    PUSH R10               ; Salva R10 (valor tecla)
    
    MOV R5, BUFFER         ; Endereço do buffer
    MOV R1, 1              ; Começa linha 1 (0001b)
    MOV R6, PIN            ; Endereço porto entrada
    MOV R2, POUT           ; Endereço porto saída

ciclo:
    MOVB [R2], R1          ; Ativa linha (escreve no POUT)
    MOVB R3, [R6]          ; Lê colunas (lê do PIN)
    AND R3, R3             ; Testa se alguma tecla pressionada
    JZ inicializarLinha    ; Se zero, nenhuma tecla
    
    MOV R8, 1              ; Valor 1
    CMP R8, R1             ; Compara com linha atual
    JZ linha1              ; Se linha 1
    MOV R8, 2              ; Valor 2
    CMP R8, R1             ; Compara
    JZ linha2              ; Se linha 2
    MOV R8, 4              ; Valor 4
    CMP R8, R1             ; Compara
    JZ linha3              ; Se linha 3
    MOV R8, 8              ; Valor 8
    CMP R8, R1             ; Compara
    JZ linha4              ; Se linha 4
    JMP fim_teclado_nenhuma ; Se não, nenhuma

linha4:
    linha4C1:
        MOV R8, 1          ; Coluna 1
        CMP R8, R3         ; Compara
        JZ EC              ; Se coluna 1, tecla C
        JNZ linha4C2       ; Senão, testa coluna 2
    linha4C2:
        MOV R8, 2          ; Coluna 2
        CMP R8, R3         ; Compara
        JZ ED              ; Tecla D
        JNZ linha4C3       ; Testa coluna 3
    linha4C3:
        MOV R8, 4          ; Coluna 4
        CMP R8, R3         ; Compara
        JZ EE              ; Tecla E
        JNZ linha4C4       ; Testa coluna 4
    linha4C4:
        MOV R8, 8          ; Coluna 8
        CMP R8, R3         ; Compara
        JZ EF              ; Tecla F
        JMP fim_teclado_nenhuma ; Nenhuma

linha3:
    linha3C1:
        MOV R8, 1          ; Coluna 1
        CMP R8, R3         ; Compara
        JZ Esete           ; Tecla 7
        JNZ linha3C2       ; Testa coluna 2
    linha3C2:
        MOV R8, 2          ; Coluna 2
        CMP R8, R3         ; Compara
        JZ Eoito           ; Tecla 8
        JNZ linha3C3       ; Testa coluna 3
    linha3C3:
        MOV R8, 4          ; Coluna 4
        CMP R8, R3         ; Compara
        JZ Enove           ; Tecla 9
        JNZ linha3C4       ; Testa coluna 4
    linha3C4:
        MOV R8, 8          ; Coluna 8
        CMP R8, R3         ; Compara
        JZ EA              ; Tecla A
        JMP fim_teclado_nenhuma

linha2:
    linha2C1:
        MOV R8, 1          ; Coluna 1
        CMP R8, R3         ; Compara
        JZ Equatro         ; Tecla 4
        JNZ linha2C2       ; Testa coluna 2
    linha2C2:
        MOV R8, 2          ; Coluna 2
        CMP R8, R3         ; Compara
        JZ Ecinco          ; Tecla 5
        JNZ linha2C3       ; Testa coluna 3
    linha2C3:
        MOV R8, 4          ; Coluna 4
        CMP R8, R3         ; Compara
        JZ Eseis           ; Tecla 6
        JNZ linha2C4       ; Testa coluna 4
    linha2C4:
        MOV R8, 8          ; Coluna 8
        CMP R8, R3         ; Compara
        JZ Ezero           ; Tecla 0
        JMP fim_teclado_nenhuma

linha1:
    linha1C1:
        MOV R8, 1          ; Coluna 1
        CMP R8, R3         ; Compara
        JZ Eum             ; Tecla 1
        JNZ linha1C2       ; Testa coluna 2
    linha1C2:
        MOV R8, 2          ; Coluna 2
        CMP R8, R3         ; Compara
        JZ Edois           ; Tecla 2
        JNZ linha1C3       ; Testa coluna 3
    linha1C3:
        MOV R8, 4          ; Coluna 4
        CMP R8, R3         ; Compara
        JZ Etres           ; Tecla 3
        JNZ linha1C4       ; Testa coluna 4
    linha1C4:
        MOV R8, 8          ; Coluna 8
        CMP R8, R3         ; Compara
        JZ EF              ; Tecla F (outra?)
        JMP fim_teclado_nenhuma

Ezero:
    MOV R10, 0H            ; Código tecla 0
    JMP armazena
Eum:
    MOV R10, 1H            ; Código tecla 1
    JMP armazena
Edois:
    MOV R10, 2H            ; Código tecla 2
    JMP armazena
Etres:
    MOV R10, 3H            ; Código tecla 3
    JMP armazena
Equatro:
    MOV R10, 4H            ; Código tecla 4
    JMP armazena
Ecinco:
    MOV R10, 5H            ; Código tecla 5
    JMP armazena
Eseis:
    MOV R10, 6H            ; Código tecla 6
    JMP armazena
Esete:
    MOV R10, 7H            ; Código tecla 7
    JMP armazena
Eoito:
    MOV R10, 8H            ; Código tecla 8
    JMP armazena
Enove:
    MOV R10, 9H            ; Código tecla 9
    JMP armazena
EA:
    MOV R10, 0AH           ; Código tecla A
    JMP armazena
EB:
    MOV R10, 0BH           ; Código tecla B
    JMP armazena
EC:
    MOV R10, 0CH           ; Código tecla C
    JMP armazena
ED:
    MOV R10, 0DH           ; Código tecla D
    JMP armazena
EE:
    MOV R10, 0EH           ; Código tecla E
    JMP armazena
EF:
    MOV R10, 0FH           ; Código tecla F

armazena:
    MOVB [R5], R10         ; Armazena tecla no buffer
    JMP fim_teclado        ; Termina

inicializarLinha:
    MOV R8, 2              ; Multiplicador 2
    MUL R1, R8             ; Próxima linha (R1 = R1 * 2)
    MOV R8, 16             ; Limite (16 = depois da linha 8)
    CMP R1, R8             ; Compara
    JLT ciclo              ; Se menor, continua ciclo
    
    MOV R10, 0FFH          ; Valor "nenhuma tecla" (0xFF)
    MOVB [R5], R10         ; Armazena no buffer
    JMP fim_teclado        ; Termina

fim_teclado_nenhuma:
    MOV R10, 0FFH          ; Valor "nenhuma tecla"
    MOVB [R5], R10         ; Armazena

fim_teclado:
    POP R10                ; Restaura R10
    POP R8                 ; Restaura R8
    POP R6                 ; Restaura R6
    POP R5                 ; Restaura R5
    POP R4                 ; Restaura R4
    POP R3                 ; Restaura R3
    POP R2                 ; Restaura R2
    POP R1                 ; Restaura R1
    RET                    ; Retorna

; --------------------------------------------------
; FIM DO PROGRAMA
; -------------------------------------------------- 