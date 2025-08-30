# Shift Register

**Parâmetro ```N_BITS```**

Define a largura do registrador.

**Sinal ```shift_reg```**

Este é o registrador interno que armazena o valor. Ele é do tipo ```logic``` para ser usado em blocos ```always_ff```.

**Atribuições ```assign```**

A saída paralela ```(parallel_out)``` é uma atribuição direta ao valor do registrador interno. A saída serial (ser_out) é determinada pela operação de deslocamento: se for para a esquerda, a saída é o bit mais significativo ```(shift_reg[N_BITS-1]);``` se for para a direita, é o bit menos significativo ```(shift_reg[0])```. Note que para o deslocamento à direita ```(ctrl=2'b01)```, o bit menos significativo é o que é "deslocado para fora" e, portanto, é a saída serial; o oposto acontece no deslocamento à esquerda.

**Bloco ```always_ff```**

Este bloco síncrono é ativado na borda de subida do ```clk``` ou na borda de subida do ```rst```.

- Reset ```(rst)```: Se o reset for ativado, o registrador é limpo, assumindo o valor 0.

- ```case (ctrl)```: Esta estrutura case implementa as quatro operações que você pediu, com base no valor do sinal de controle (ctrl):
  - ```2'b11``` (Carga Paralela): O valor de ```parallel_in``` é carregado no registrador.
  - ```2'b10``` (Deslocamento Esquerda): A concatenação ```{shift_reg[N_BITS-2:0], ser_in}``` move todos os bits para a esquerda e insere ser_in na posição menos significativa (0).
  - ```2'b01``` (Deslocamento Direita): A concatenação ```{ser_in, shift_reg[N_BITS-1:1]}``` move todos os bits para a direita e insere ```ser_in``` na posição mais significativa (N_BITS-1).
  - ```2'b00``` (Manutenção): O valor do registrador é mantido inalterado.

## Entendendo o Código

1. Parâmetro e Portas (Entradas e Saídas)

No topo do código, temos a declaração do módulo:

```verilog
module shift_register #(
    parameter N_BITS = 8
) (
    input logic clk, 
    input logic rst,
    // ... e as outras portas
);
```

- ```parameter N_BITS = 8```: Isso é uma "variável" que você pode definir na hora de usar o módulo. Ela diz qual será o tamanho do seu registrador. Se você quer um registrador de 16 bits, é só mudar esse valor para 16. O código se adapta automaticamente.
- ```input``` e ```output```: Estas são as portas de entrada e saída da nossa "caixa preta".
  - ```clk```: O clock. É o pulso que sincroniza todas as operações. Nada acontece no nosso registrador sem a borda de subida do clock.
  - ```rst```: O reset. Um sinal de "reiniciar". Quando ele está ativo, ele força o registrador a ir para um estado inicial conhecido, geralmente zero.
  - ```ctrl```: O sinal de controle. É um seletor de 2 bits que diz ao registrador o que fazer: carregar dados, deslocar para a esquerda, para a direita ou manter o valor.
  - ```parallel_in```: A entrada de dados paralela. É a forma mais rápida de carregar um valor completo (N_BITS bits de uma vez) no registrador.
  - ```ser_in```: A entrada serial. É o único bit que "entra" no registrador quando você faz um deslocamento.
  - ```parallel_out```: A saída de dados paralela. Mostra o valor completo de todos os bits que estão no registrador naquele momento.
  - ```ser_out```: A saída serial. É o único bit que "sai" do registrador quando você faz um deslocamento.

2. O Coração do Registrador

```sv
logic [N_BITS-1:0] shift_reg;

assign parallel_out = shift_reg;
assign ser_out = (ctrl == 2'b10) ? shift_reg[N_BITS-1] : shift_reg[0];
```

- ```shift_reg```: Esta é a memória, o "cérebro" do nosso módulo. É um registrador interno que armazena os N_BITS de dados. Ele não é uma porta de entrada ou saída, mas sim a variável que guarda o estado.
- ```assign```: Essas linhas são para saídas contínuas. Elas não dependem do clock.
  - A primeira linha simplesmente diz: "o que quer que esteja em ```shift_reg```, coloque na saída ```parallel_out```".
  - A segunda linha é um pouco mais complexa: ela usa um operador ternário (```? :```). Ele diz: "Se o controle for ```2'b10``` (deslocamento para a esquerda), a saída serial (```ser_out```) será o bit mais à esquerda do registrador (shift_reg[N_BITS-1]). Caso contrário (deslocamento para a direita), a saída será o bit mais à direita (```shift_reg[0]```)". Isso define qual bit "sai" quando você faz um deslocamento.

3. A Lógica Sequencial (o que acontece a cada pulso de clock)

```sv
always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        shift_reg <= '0;
    end else begin
        case (ctrl)
            //...
        endcase
    end
end
```

Este é o bloco ```always_ff``` (também chamado de bloco "always flip-flop"), que é a parte sequencial do código. Ele só é executado quando o clock (clk) ou o reset (rst) mudam de 0 para 1 (borda de subida).

- ```if (rst)```: A primeira coisa que o hardware verifica é o reset. Se o sinal rst for 1, o registrador shift_reg é imediatamente limpo para 0. Isso é o que chamamos de reset assíncrono. Acontece a qualquer momento, independente do clock.
- ```else begin``` ... endcase: Se o reset não estiver ativo, o hardware olha para o sinal de controle (ctrl) para decidir qual operação fazer:
  - ```2'b11``` (Carregamento Paralelo): A operação mais simples. O valor completo da entrada parallel_in é copiado para dentro de shift_reg.
  - ```2'b10``` (Deslocamento para a Esquerda): Esta é a mágica do deslocamento. A expressão ```{shift_reg[N_BITS-2:0], ser_in}``` cria uma nova sequência de bits. Pense nela como: "pegue todos os bits de shift_reg exceto o mais à esquerda (```[N_BITS-1]```) e coloque o bit de entrada serial (ser_in) no final". O bit que estava na posição [N_BITS-1] é "perdido" (mas na verdade ele foi para a saída ser_out).
  - ```2'b01``` (Deslocamento para a Direita): Funciona da mesma forma, mas na direção oposta. A expressão {ser_in, shift_reg[N_BITS-1:1]} coloca o bit ser_in na frente de todos os outros bits de shift_reg, exceto o mais à direita ([0]). O bit que estava em [0] é "deslocado para fora" e vai para a saída ser_out.
  - ```2'b00``` (Manutenção): shift_reg <= shift_reg; Simplesmente o registrador mantém seu valor atual. Nada muda neste ciclo de clock.