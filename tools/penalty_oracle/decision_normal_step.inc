/* Extended normal edge of the same original continuous dispatcher. */
__attribute__((used)) static uint32_t normal_called,normal_role_calls,normal_numeric_calls;
__attribute__((used)) static unsigned char normal_numeric_raw[10];
__attribute__((used)) static void *normal_role_entry,*normal_ftol_entry;
__attribute__((naked)) static void normal_role_observer(void){__asm__ volatile("pushfl\n incl _normal_role_calls\n popfl\n jmp *_normal_role_entry");}
__attribute__((naked)) static void normal_numeric_observer(void){__asm__ volatile("pushfl\n incl _normal_numeric_calls\n popfl\n fstpt _normal_numeric_raw\n fldt _normal_numeric_raw\n jmp *_normal_ftol_entry");}
__attribute__((naked)) static void normal_end(void){__asm__ volatile("movl $1,_normal_called\n movl %esp,_late_exit_sp\n movl $0x711a87,_late_exit\n movl $0,_late_delta\n ret");}
static void normal_setup(void){
 memcpy(va(0x711a87),(unsigned char[]){0xd9,0x44,0x24,0x18,0xdc},5);
 apply_extra(0x711a8d,0x968930);apply_extra(0x711ae2,0x96d210);apply_extra(0x711ae8,0x968db0);
 late_stop(0x711b1a,(unsigned char[]){0x85,0xed,0x0f,0x84,0x10},normal_end);
 normal_role_entry=va(0x6c38c0);normal_ftol_entry=va(0x945640);
 call_hook(0x711ac5,0x6c38c0,normal_role_observer);call_hook(0x711aec,0x945640,normal_numeric_observer);
}
static void normal_begin(void){normal_called=normal_role_calls=normal_numeric_calls=0;memset(normal_numeric_raw,0,10);}
static void normal_verify(unsigned pass){
 static uint32_t called,role,numeric;static unsigned char raw[10];
 if(!pass){called=normal_called;return;}
 if(normal_called!=called||normal_called+exec_called!=1)die("normal edge observer");
 if(pass==1){role=normal_role_calls;numeric=normal_numeric_calls;memcpy(raw,normal_numeric_raw,10);}
 else if(role!=normal_role_calls||numeric!=normal_numeric_calls||memcmp(raw,normal_numeric_raw,10))die("normal helper observer");
}
static void normal_write(FILE *out){uint32_t m[]={normal_called,normal_role_calls,normal_numeric_calls,1};fwrite(m,4,4,out);fwrite(normal_numeric_raw,10,1,out);}
