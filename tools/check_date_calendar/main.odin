package main

import "core:fmt"
import "core:os"
import d "../../src/legacy/date"

fail :: proc(msg: string, args: ..any) -> ! {
	fmt.eprintfln(msg, ..args)
	os.exit(1)
}

main :: proc() {
	// 1. Known real CM 01/02 match dates
	// Saturday 11 Aug 2001 (1. FC Koln - Man Utd) -> day_of_week == 5 (Saturday)
	sat, ok1 := d.from_ymd(2001, 8, 11)
	if !ok1 || d.day_of_week(sat) != 5 {
		fail("2001-08-11 expected Saturday (5), got %v", d.day_of_week(sat))
	}
	// Sunday 26 Aug 2001 (Leeds - Man Utd) -> day_of_week == 6 (Sunday)
	sun, ok2 := d.from_ymd(2001, 8, 26)
	if !ok2 || d.day_of_week(sun) != 6 {
		fail("2001-08-26 expected Sunday (6), got %v", d.day_of_week(sun))
	}
	// Monday 27 Aug 2001 -> day_of_week == 0 (Monday)
	mon := d.add_days(sun, 1)
	if d.day_of_week(mon) != 0 {
		fail("2001-08-27 expected Monday (0), got %v", d.day_of_week(mon))
	}
	if d.difference(d.raw_date(sun), d.raw_date(sat)) != 15 {
		fail("2001-08-26 - 2001-08-11 expected 15, got %v", d.difference(d.raw_date(sun), d.raw_date(sat)))
	}

	// 2. Leap year rules (1900 not leap, 2000 leap, 2001 not leap, 2004 leap)
	if d.is_leap(1900) || !d.is_leap(2000) || d.is_leap(2001) || !d.is_leap(2004) {
		fail("leap year rule mismatch")
	}

	// 3. Exhaustive continuity across 1999-01-01 .. 2005-12-31 (2557 days):
	//    - add_days(+1) advances day_of_week by +1 mod 7
	//    - sub_days(+1) is exact inverse of add_days(+1)
	//    - add_days(-k) == sub_days(k)
	//    - to_ymd / from_ymd round-trips every day
	cur, ok := d.from_ymd(1999, 1, 1)
	if !ok {fail("from_ymd 1999-01-01 failed")}
	// 1999-01-01 was Friday (4)
	if d.day_of_week(cur) != 4 {
		fail("1999-01-01 expected Friday (4), got %v", d.day_of_week(cur))
	}
	checked := 0
	for i in 0..<2557 {
		y, m, dom, ok_y := d.to_ymd(cur)
		if !ok_y {fail("to_ymd failed at step %d", i)}
		rt, ok_rt := d.from_ymd(y, m, dom)
		if !ok_rt || rt != cur {fail("roundtrip failed at step %d", i)}
		next := d.add_days(cur, 1)
		if (d.day_of_week(cur)+1)%7 != d.day_of_week(next) {
			fail("dow discontinuity at %04d-%02d-%02d: %d -> %d", y, m, dom, d.day_of_week(cur), d.day_of_week(next))
		}
		if d.sub_days(next, 1) != cur {
			fail("sub_days(add_days(d, 1), 1) != d at %04d-%02d-%02d", y, m, dom)
		}
		if d.add_days(next, -1) != cur {
			fail("add_days(next, -1) != cur at %04d-%02d-%02d", y, m, dom)
		}
		if d.difference(d.raw_date(next), d.raw_date(cur)) != 1 {
			fail("difference(next, cur) != 1 at %04d-%02d-%02d", y, m, dom)
		}
		// Multi-year jump test every 37 days
		if i%37 == 0 {
			for delta in ([?]i16{7, 30, 180, 365, 366, 731, 1461}) {
				f := d.add_days(cur, delta)
				b := d.sub_days(f, delta)
				if b != cur {fail("jump roundtrip failed delta=%d at %04d-%02d-%02d", delta, y, m, dom)}
				if d.difference(d.raw_date(f), d.raw_date(cur)) != i32(delta) {
					fail("jump difference mismatch delta=%d at %04d-%02d-%02d", delta, y, m, dom)
				}
			}
		}
		cur = next
		checked += 1
	}

	fmt.printfln("cases=%d date_calendar=true mismatches=0", checked)
}
