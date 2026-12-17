package tui

import (
	"emulator/hardware"
	"emulator/hardware/cpu"
	"fmt"
	"strings"
)

func buildStackTable() string {
	var b strings.Builder
	fmt.Fprintf(&b, "Stack: %db",0x00FFFFFF - cpu.ReadReg(31))
	aRangeBase := cpu.ReadReg(31) & 0xFFFFFFF0
	for i := (int)(aRangeBase); i < (int)(aRangeBase)+16; i++ {
		b.WriteRune('\n')
		fmt.Fprintf(&b, "0x%06x", i)
		cell := fmt.Sprintf("%02x", hardware.Ram[i])
		if i == int(cpu.ReadReg(30)) {
			cell = highlightYellow.Render(cell)
		} else if i >= int(cpu.ReadReg(31)) {
			cell = highlightPurple.Render(cell)
		}
		b.WriteString(" ")
		b.WriteString(cell)
	}
	return b.String()
}
