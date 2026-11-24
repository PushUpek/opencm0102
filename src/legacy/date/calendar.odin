package legacy_date

// 8-byte CM 01/02 runtime date (e.g. global today at 0x00AE2C90):
//   +0x00: day  (i16, 0-based day of year: 0 = Jan 1, 364/365 = Dec 31)
//   +0x02: year (u16)
//   +0x04: leap (i32, 1 if leap year else 0)
CM_Date :: struct {
	day:  i16,
	year: u16,
	leap: i32,
}

is_leap :: proc "contextless" (year: u16) -> bool {
	y := int(year)
	return y%4 == 0 && (y%100 != 0 || y%400 == 0)
}

make_date :: proc "contextless" (day: i16, year: u16) -> CM_Date {
	return CM_Date{day = day, year = year, leap = is_leap(year) ? 1 : 0}
}

raw_date :: proc "contextless" (d: CM_Date) -> Raw_Date {
	return Raw_Date{day = d.day, year = d.year}
}

// 0x0054A3F0 — day of week (0 = Monday .. 5 = Saturday, 6 = Sunday).
// Exact translation of the 32-bit signed arithmetic from cm0102.exe.
day_of_week :: proc "contextless" (d: CM_Date) -> i16 {
	y := i32(d.year) - 1600
	days := y*365 + y/4 - y/100 + y/400 + i32(d.day)
	if d.leap != 0 {
		days -= 1
	}
	r := i16(days % 7)
	if r > 0 {
		return r - 1
	}
	if r == 0 {
		return 6
	}
	return r
}

// 0x0054C5B0 — add signed days (delta < 0 delegates to sub_days(-delta)).
add_days :: proc "contextless" (d: CM_Date, delta: i16) -> CM_Date {
	if delta < 0 {
		return sub_days(d, -delta)
	}
	day := i16(u16(d.day) + u16(delta))
	year := d.year
	for {
		if is_leap(year) {
			if day <= 365 {break}
			day = i16(u16(day) - 366)
			year += 1
		} else {
			if day <= 364 {break}
			day = i16(u16(day) - 365)
			year += 1
		}
	}
	return CM_Date{day = day, year = year, leap = is_leap(year) ? 1 : 0}
}

// 0x0054C8E0 — subtract signed days (delta < 0 delegates to add_days(-delta)).
sub_days :: proc "contextless" (d: CM_Date, delta: i16) -> CM_Date {
	if delta < 0 {
		return add_days(d, -delta)
	}
	day := i16(u16(d.day) - u16(delta))
	year := d.year
	for {
		prev := year - 1
		if day >= 0 {break}
		if is_leap(prev) {
			day = i16(u16(day) + 366)
		} else {
			day = i16(u16(day) + 365)
		}
		year = prev
	}
	return CM_Date{day = day, year = year, leap = is_leap(year) ? 1 : 0}
}

compare :: proc "contextless" (a, b: CM_Date) -> int {
	if a.year != b.year {
		return a.year < b.year ? -1 : 1
	}
	if a.day != b.day {
		return a.day < b.day ? -1 : 1
	}
	return 0
}

// Civil calendar helpers (month 1..12, day 1..31) matching 0-based day-of-year.
@(rodata)
MONTH_DAYS_NORMAL := [12]int{31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
@(rodata)
MONTH_DAYS_LEAP := [12]int{31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}

from_ymd :: proc "contextless" (year: u16, month, day_of_month: int) -> (CM_Date, bool) {
	if month < 1 || month > 12 {return {}, false}
	table := is_leap(year) ? MONTH_DAYS_LEAP : MONTH_DAYS_NORMAL
	if day_of_month < 1 || day_of_month > table[month-1] {return {}, false}
	doy := day_of_month - 1
	for m in 0..<month-1 {doy += table[m]}
	return make_date(i16(doy), year), true
}

to_ymd :: proc "contextless" (d: CM_Date) -> (year: u16, month, day_of_month: int, ok: bool) {
	if d.day < 0 {return 0, 0, 0, false}
	table := is_leap(d.year) ? MONTH_DAYS_LEAP : MONTH_DAYS_NORMAL
	rem := int(d.day)
	for m in 0..<12 {
		if rem < table[m] {
			return d.year, m + 1, rem + 1, true
		}
		rem -= table[m]
	}
	return 0, 0, 0, false
}
