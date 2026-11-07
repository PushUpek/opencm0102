package legacy_match
import p "../../sim/penalty"
import rng "../../sim/random"

Refresh_Row_Entry :: struct {index:int,value:Source_Row}
Refresh_ID_Entry :: struct {index:int,value:i32}
Refresh_Source_Check :: struct {index,precision:int,expected_source,expected_adjustment:i8}
Refresh_Case :: struct {
 index:int,
 x:Refresh_Pipeline_Input,
 working:Working_Attribute_Input,
 skills:[70]i8,
 player_0d:i16,player_12:u8,manager_0e:i8,
 context71:p.Working_71_Input,d5:p.Working_D5_Input,f5:p.Working_F5_Context,
 post:p.Working_After_F5_Input,
 staff57,staff5d:i8,other0d:i16,
 has_relations:bool,relations:p.Working_Relations,relation_context:p.Working_Relation_Context,
 balance:p.Working_Final_Balance_Input,penalty:p.Position_Penalty_Context,field4d:f32,
}
Refresh_Bundle :: struct {
 limits:Source_Limits,clubs:[2]Source_Club,managers:[2]Working_Manager,
 human_states:[]Human_Control_State,positions:Position_Context,
 rows:[]Refresh_Row_Entry,staff_ids:[]Refresh_ID_Entry,players:[2][20]Source_Player,identities:[2][20]u32,
 random:rng.State,table:[]i32,record40,record41:u8,cases:[]Refresh_Case,source_checks:[]Refresh_Source_Check,
}
