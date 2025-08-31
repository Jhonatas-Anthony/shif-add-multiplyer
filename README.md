# Shif Add Multiplier

## Shift Register

### Comando de teste

```bash
iverilog -g2012 register_transfer_level/shift_register.sv test_bench/tb_shift_register.sv 

vvp a.out

gtkwave 001.vcd
```

## Counter

### Comando de teste

```bash
iverilog -g2012 register_transfer_level/counter.sv test_bench/tb_counter.sv 

vvp a.out

gtkwave 002.vcd
```

## Shift Add Multiplier

### Comando de teste

ula_74181_8bits

```bash
iverilog -g2012 register_transfer_level/ula_74181_4bits.sv \
                register_transfer_level/ula_74181_8bits.sv \
                register_transfer_level/shift_register.sv \
                register_transfer_level/counter.sv \
                register_transfer_level/shift_add_multiplier.sv \
                test_bench/tb_shift_add_multiplier.sv

vvp a.out

gtkwave 002.vcd
```