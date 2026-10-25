package main

import "core:fmt"
import "core:os"

import m "../../src/sim/match"

main :: proc() {
	cases := 0
	{
		i: m.Group_Pressure_Input
		if m.group_pressure_max(i) != 6 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Group_Pressure_Input;i.present[0] = true;i.value[0] = 3
		if m.group_pressure_max(i) != 6 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Group_Pressure_Input;i.present[0] = true;i.value[0] = 10
		if m.group_pressure_max(i) != 10 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Group_Pressure_Input;i.present[0] = true;i.role[0] = 1;i.value[0] = 10
		if m.group_pressure_max(i) != 6 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Group_Pressure_Input;i.present[0] = true;i.value[0] = 9;i.present[19] = true;i.value[19] = 12
		if m.group_pressure_max(i) != 12 {os.exit(3)}
		cases += 1
	}
	{
		i: m.Group_Pressure_Input;i.present[5] = true;i.value[5] = 0;i.present[6] = true;i.value[6] = 6
		if m.group_pressure_max(i) != 6 {os.exit(3)}
		cases += 1
	}
	fmt.printf("cases=%d mismatches=0\n", cases)
}
