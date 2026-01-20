ENTRY(_start)

SECTIONS
{
	. = 2M;

	.text :
	{
		KEEP(*(.multiboot))
		*(.text)
	}

	.rodata :
	{
		*(.rodata)
	}

	.data :
	{
		*(.data)
	}

	.bss :
	{
		*(COMMON)
		*(.bss)
	}

    kernel_end = .;
}