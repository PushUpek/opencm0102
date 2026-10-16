package penalty

// Tokens represent pointer identity, never a game database ID. Zero is null.
Working_Relations :: struct {
 club_04,club_10,manager_1c,manager_28:[3]u32,
}
Working_Relation_Group :: enum {Club_04,Club_10,Manager_1C,Manager_28}
working_relation_matches :: proc(staff_present:bool,relations:^Working_Relations,target:u32,group:Working_Relation_Group)->bool {
 if !staff_present || relations==nil || target==0 {return false}
 slots:[3]u32
 switch group {
 case .Club_04:slots=relations.club_04
 case .Club_10:slots=relations.club_10
 case .Manager_1C:slots=relations.manager_1c
 case .Manager_28:slots=relations.manager_28
 }
 for token in slots {if token==target {return true}}
 return false
}
