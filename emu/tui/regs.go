package tui

import (
	"emulator/hardware/cpu"
	"fmt"
	"strings"
	"time"

	"github.com/charmbracelet/lipgloss"
)

const (
	regUseWidth = 3
	regNumWidth = 3
	regHexWidth = 10

	targetHighlightDuration = 600 * time.Millisecond
)

var (
	lastTargetAt [32]time.Time

	regHeaderStyle = lipgloss.NewStyle().Bold(true).Padding(0, 1)
	regCellStyle   = lipgloss.NewStyle().Padding(0, 1)

	regViews = buildRegRows(time.Now())
)

func noteTargetRegisters(now time.Time) {
	if cpu.UsesT && cpu.Target < uint32(len(lastTargetAt)) {
		lastTargetAt[cpu.Target] = now
	}
}

func targetHighlightStyle(reg int, now time.Time) (lipgloss.Style, bool) {
	at := lastTargetAt[reg]
	if at.IsZero() {
		return lipgloss.Style{}, false
	}

	age := now.Sub(at)
	if age < 0 || age >= targetHighlightDuration {
		return lipgloss.Style{}, false
	}

	t := 1 - float64(age)/float64(targetHighlightDuration)
	bg := blendColor([3]uint8{0, 0, 0}, [3]uint8{255, 255, 0}, t)
	fg := blendColor([3]uint8{255, 255, 255}, [3]uint8{0, 0, 0}, t)

	style := regCellStyle.
		Background(lipgloss.Color(bg)).
		Foreground(lipgloss.Color(fg))
	return style, true
}

func blendColor(from, to [3]uint8, t float64) string {
	var r, g, b uint8
	r = uint8(float64(from[0]) + (float64(to[0])-float64(from[0]))*t)
	g = uint8(float64(from[1]) + (float64(to[1])-float64(from[1]))*t)
	b = uint8(float64(from[2]) + (float64(to[2])-float64(from[2]))*t)
	return fmt.Sprintf("#%02x%02x%02x", r, g, b)
}

func renderRegRow(use, reg, hex string, style lipgloss.Style) string {
	cells := []string{
		fmt.Sprintf("%-*s", regUseWidth, use),
		fmt.Sprintf("%-*s", regNumWidth, reg),
		fmt.Sprintf("%-*s", regHexWidth, hex),
	}

	rendered := make([]string, len(cells))
	for i, cell := range cells {
		rendered[i] = style.Render(cell)
	}
	return lipgloss.JoinHorizontal(lipgloss.Top, rendered...)
}

func buildRegRows(now time.Time) [2]string {
	var halves [2]strings.Builder
	header := renderRegRow("use", "reg", "hex", regHeaderStyle)

	for half := range halves {
		halves[half].WriteString(header)
		for i := half * 16; i < half*16+16; i++ {
			use := ""
			if cpu.A == uint32(i) && cpu.UsesA {
				use += "A"
			}
			if cpu.B == uint32(i) && cpu.UsesB {
				use += "B"
			}
			if cpu.Target == uint32(i) && cpu.UsesT {
				use += "T"
			}

			style := regCellStyle
			if hl, ok := targetHighlightStyle(i, now); ok {
				style = hl
			}

			halves[half].WriteRune('\n')
			halves[half].WriteString(renderRegRow(
				use,
				fmt.Sprintf("$%02d", i),
				fmt.Sprintf("0x%08x", cpu.Regs[i]),
				style,
			))
		}
	}

	return [2]string{halves[0].String(), halves[1].String()}
}
