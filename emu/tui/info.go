package tui

import (
	"emulator/hardware/cpu"
	"fmt"
)

func getInfo() string {
	return "PC: " + fmt.Sprintf("%08x", cpu.ProgramCounter) +
		"  IR: " + fmt.Sprintf("%08x", cpu.InstReg) +
		"  clk: " + clockConvert()
}

func clockConvert() string {
	if clockSpeed > 1000000 {
		return fmt.Sprintf("%d", clockSpeed/1000000) + "MHz"
	} else if clockSpeed > 1000 {
		return fmt.Sprintf("%d", clockSpeed/1000) + "kHz"
	} else {
		return fmt.Sprintf("%d", clockSpeed) + "Hz"
	}
}
