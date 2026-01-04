Pac-Man em Assembly (PEPE-16) Descrição do Projecto

Este projecto consiste no desenvolvimento de um jogo Pac-Man simplificado, implementado em linguagem Assembly para a arquitectura PEPE-16, no âmbito da unidade curricular de Arquitectura de Computadores. O objectivo principal é demonstrar o domínio da programação de baixo nível, da manipulação direta de periféricos e da organização modular de código Assembly.

O jogo é executado num ecrã gráfico de 32×32 píxeis, recorrendo à manipulação direta da memória do PixelScreen, e integra controlo por teclado, movimento automático de inimigos, deteção de colisões e gestão temporal através de displays de sete segmentos.

Funcionalidades Implementadas

Ecrã gráfico 32×32 píxeis com manipulação bit a bit

Sprites definidos por tabelas (Pac-Man, fantasmas, objectos e caixa central)

Controlo do Pac-Man por teclado (4 direcções)

Movimento automático dos fantasmas

Sistema de colisões:

Pac-Man ↔ Fantasma (perda de vida / fim de jogo)

Pac-Man ↔ Objectos dos cantos

Condições de vitória (recolha dos 4 objectos)

Sistema de vidas

Contador de tempo em segundos (0–99)

Apresentação do tempo nos displays de sete segmentos

Ecrãs dedicados de vitória e fim de jogo

Bordas do ecrã desenhadas com camada gráfica própria

Fantasmas

O enunciado do projecto previa a utilização de até quatro fantasmas. Na implementação actual foram incluídos dois fantasmas activos, cada um com comportamento e velocidade distintos.

Esta opção teve como objectivo garantir:

maior estabilidade do sistema,

clareza da lógica de jogo,

validação correcta dos mecanismos de movimento e colisão.

A estrutura do código é modular e extensível, permitindo a adição de novos fantasmas com alterações mínimas, através da replicação das tabelas de sprites, variáveis de estado e rotinas de movimento existentes.

Estrutura do Código

O programa encontra-se organizado de forma modular, incluindo:

Rotinas de desenho e apagamento de píxeis

Rotinas genéricas para desenho de sprites

Módulos de controlo de teclado

Rotinas de movimento do Pac-Man

Rotinas de movimento dos fantasmas

Deteção de colisões

Gestão do tempo e actualização dos displays

Gestão do estado do jogo (jogo activo, vitória, game over)

Esta organização facilita a manutenção, depuração e extensão do projecto.

Controlo do Jogo

O Pac-Man é controlado através do teclado do simulador PEPE-16:

Movimento para cima

Movimento para baixo

Movimento para a esquerda

Movimento para a direita

Os movimentos respeitam os limites do ecrã, as bordas e a caixa central.

Desempenho

O jogo apresenta um comportamento estável e previsível, adequado às limitações da arquitectura PEPE-16. A temporização do movimento e da contagem de tempo é realizada no ciclo principal, garantindo fluidez visual e controlo da velocidade.

O acesso ao PixelScreen é feito de forma segura, alterando apenas os bits correspondentes aos píxeis pretendidos.

Limitações Conhecidas

Movimento apenas em 4 direcções (sem diagonais)

Movimento e temporização sem recurso a interrupções de hardware

Entrada dos fantasmas baseada em temporização determinística

Número de fantasmas inferior ao máximo previsto no enunciado

Melhoramentos Possíveis

Implementação de interrupções para contagem de tempo e animação

Movimento em 8 direcções

Gerador pseudo-aleatório para comportamento dos fantasmas

Parametrização do número de fantasmas e velocidades

Optimização de algumas rotinas aritméticas

Conclusão

O projecto cumpre os principais objectivos pedagógicos definidos no enunciado, apresentando uma solução funcional, modular e tecnicamente consistente...

By grupo 2 / 2ºano de CC.

ERNESTO NGOMBO NEMATABULA; Email: euclidesnematabula@gmail.com; GitHub: ernestonemabula34
HONÓRIO KATENDI ZOLA; Email: noriozola063@gmail.com; GitHub: Honoriozola123
JOÃO MÁRIO DIANKUMBA BETO; Email:johnsendabeto@gamil.com; GitHub: Beto8433
RAÚL LUTUMBA RANA; Email: raullutambarana@gmail.com ; GitHub: Ranacenter 