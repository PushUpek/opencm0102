package records

Notify_Queue_Post :: struct {calls:u32,text_head:u8}
// Message2001's actual renderer returns0. Enabled postprocessing clears only
// the scratch buffer's first byte; no text template/callback is produced.
notify_queue_post_2001 :: proc(copied:bool,manager_flag:u32,global_word:u16,relation_present:bool,initial_text_head:u8)->(out:Notify_Queue_Post){
 out.text_head=initial_text_head
 if copied&&(manager_flag!=0||global_word!=0) {out.calls=1;if relation_present {out.calls+=1};out.text_head=0}
 return
}

// 784100 handles message actions; body/headline rendering is419C60 for3013.
// Its real782B70 action selector returns0 for3013, even when post is enabled.
notify_queue_post_3013 :: proc(copied:bool,manager_flag:u32,global_word:u16,relation_present:bool,initial_text_head:u8)->Notify_Queue_Post {
 return notify_queue_post_2001(copied,manager_flag,global_word,relation_present,initial_text_head)
}
