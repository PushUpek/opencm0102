package match

// Iteration/growth rule of the 006B98C0 active queue.
// The caller supplies the status byte that 007103E0 produced for each visited
// slot (0x104/0x76 cause an append). The walk itself performs no dispatch.

Queue_Walk :: struct {
	visited: int,
	appended: int,
	capacity_hit: bool,
}

queue_walk :: proc(q: ^Active_Queue, statuses: [44]u16) -> Queue_Walk {
	out := Queue_Walk{}
	i := 0
	for i < q.count {
		status := statuses[i]
		if status == 0x104 || status == 0x76 {
			if q.count >= 22 || out.visited >= 22 {
				out.capacity_hit = true
			} else {
				q.slots[q.count] = q.slots[i]
				q.count += 1
				out.appended += 1
			}
		}
		i += 1
		out.visited += 1
	}
	return out
}
