TARGET = main
BUILD_DIR = build

CC      = arm-none-eabi-gcc
AS      = arm-none-eabi-as
CFLAGS  = -mcpu=cortex-m3 -mthumb -O2 -Wall -Wextra -DSTM32F103xB \
          -I CMSIS/Core \
          -I CMSIS/Device/ST/STM32F1xx/Include
LDFLAGS = -T linker/stm32f103c8t6.ld -nostartfiles -Wl,--gc-sections

SRC = src/main.c \
      CMSIS/Device/ST/STM32F1xx/Source/Templates/system_stm32f1xx.c

STARTUP = CMSIS/Device/ST/STM32F1xx/Source/Templates/startup_stm32f103xb.s

OBJ_C   = $(SRC:.c=.o)
OBJ_S   = $(STARTUP:.s=.o)
OBJ     = $(OBJ_C) $(OBJ_S)

all: $(BUILD_DIR)/firmware.elf

%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

%.o: %.s
	@mkdir -p $(dir $@)
	$(AS) $< -o $@

$(BUILD_DIR)/firmware.elf: $(OBJ)
	@mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) $(OBJ) $(LDFLAGS) -o $@

clean:
	rm -rf $(OBJ) $(BUILD_DIR)

flash: all
	openocd -f interface/jlink.cfg -c "transport select swd" -f target/stm32f1x.cfg -c "adapter speed 4000" -c "program $(BUILD_DIR)/firmware.elf verify reset exit"
