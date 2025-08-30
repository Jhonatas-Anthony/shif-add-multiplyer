# Shif Add Multiplier

## Shift Register

### Comando de teste

```bash
iverilog -g2012 register_transfer_level/shift_register.sv test_bench/tb_shift_register.sv 

vvp a.out

gtkwave 001.vcd
```