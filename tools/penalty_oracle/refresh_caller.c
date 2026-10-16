#define main scaling_main
#include "main.c"
#undef main
#include "human_control_fixture.h"
#include "saved_prefix_fixture.h"
#include "club_alias_fixture.h"
typedef int8_t (__cdecl *Link)(void *,void *);
typedef int (__attribute__((thiscall)) *Source)(void *);
static int8_t evaluate(Source source,void *object,unsigned short cw) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 int result=source(object);__asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");return (int8_t)result;
}

typedef int8_t (__attribute__((thiscall)) *Select)(void *,void *,int,int);
typedef void (__attribute__((thiscall)) *Prefix)(void *,signed char);
static void run_pipeline(void *entry,unsigned char *object,unsigned char *selected,unsigned short cw,uint32_t *output) {
 unsigned short before,after;
 __asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 ((Prefix)entry)(object,object[0x1e5]);
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("pipeline cw");
 memcpy(output,object+0x1c0,20);
}

static void *save_before_ed(unsigned char *image,unsigned char *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("snapshot allocation");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 for(unsigned off=0x71;off<=0xf1;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+off);memcpy(q,&dst,4);q+=4;}
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2edffb,8);q+=8;
 *q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ee003)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2edffb;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);memset(site+5,0x90,3);
 FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_after_f5(unsigned char *image,unsigned char *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("post snapshot allocation");
 unsigned char *q=hook;memcpy(q,image+0x2ee231,6);q+=6;*q++=0x9c;*q++=0x50;
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+off);memcpy(q,&dst,4);q+=4;}
 *q++=0x58;*q++=0x9d;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ee237)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ee231;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;
 FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_before_flags(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("flag snapshot allocation");
 unsigned char *q=hook;*q++=0x50;*q++=0x8b;*q++=0x86;uint32_t off=0xf5;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)saved;memcpy(q,&dst,4);q+=4;*q++=0x58;
 memcpy(q,image+0x2ee45b,4);q+=4;*q++=0x0f;*q++=0x84;uint32_t rel=(uint32_t)(image+0x2ee497)-(uint32_t)(q+4);memcpy(q,&rel,4);q+=4;
 *q++=0xe9;rel=(uint32_t)(image+0x2ee461)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ee45b;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;
 FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_before_traits(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("trait snapshot allocation");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 const unsigned char high[]={0x8b,0x44,0x24,0x38,0x89,0x86,0xd4,0x01,0,0};memcpy(q,high,sizeof(high));q+=sizeof(high);
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+(off-0x71)/4);memcpy(q,&dst,4);q+=4;}
 const uint32_t globals[]={0x6d6c30,0x9e1f60,0x9e1f5c};
 for(int i=0;i<3;i++){*q++=0xa1;uint32_t src=(uint32_t)(image+globals[i]);memcpy(q,&src,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+34+i);memcpy(q,&dst,4);q+=4;}
 *q++=0xc7;*q++=0x05;uint32_t dst=(uint32_t)(saved+37),one=1;memcpy(q,&dst,4);q+=4;memcpy(q,&one,4);q+=4;
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2ee503,8);q+=8;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ee50b)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ee503;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);memset(site+5,0x90,3);FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_before_link(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("trait snapshot allocation");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 const unsigned char high[]={0x8b,0x44,0x24,0x38,0x89,0x86,0xd4,0x01,0,0};memcpy(q,high,sizeof(high));q+=sizeof(high);
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+(off-0x71)/4);memcpy(q,&dst,4);q+=4;}
 const uint32_t globals[]={0x6d6c30,0x9e1f60,0x9e1f5c};
 for(int i=0;i<3;i++){*q++=0xa1;uint32_t src=(uint32_t)(image+globals[i]);memcpy(q,&src,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+34+i);memcpy(q,&dst,4);q+=4;}
 *q++=0xc7;*q++=0x05;uint32_t dst=(uint32_t)(saved+37),one=1;memcpy(q,&dst,4);q+=4;memcpy(q,&one,4);q+=4;
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2ee2cd,6);q+=6;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ee2d3)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ee2cd;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_before_relations(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("relation snapshot");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+(off-0x71)/4);memcpy(q,&dst,4);q+=4;}
 *q++=0xc7;*q++=0x05;uint32_t dst=(uint32_t)(saved+34),one=1;memcpy(q,&dst,4);q+=4;memcpy(q,&one,4);q+=4;
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2ee745,5);q+=5;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ee74a)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ee745;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_after_relations(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("relation snapshot");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+(off-0x71)/4);memcpy(q,&dst,4);q+=4;}
 *q++=0xc7;*q++=0x05;uint32_t dst=(uint32_t)(saved+34),one=1;memcpy(q,&dst,4);q+=4;memcpy(q,&one,4);q+=4;
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2eea76,6);q+=6;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2eea7c)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2eea76;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *save_after_selected(unsigned char *image,uint32_t *saved) {
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("relation snapshot");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 for(unsigned off=0x71;off<=0xf5;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(saved+(off-0x71)/4);memcpy(q,&dst,4);q+=4;}
 *q++=0xc7;*q++=0x05;uint32_t dst=(uint32_t)(saved+34),one=1;memcpy(q,&dst,4);q+=4;memcpy(q,&one,4);q+=4;
 *q++=0x58;*q++=0x9d;memcpy(q,image+0x2eebda,6);q+=6;*q++=0xe9;uint32_t rel=(uint32_t)(image+0x2eebe0)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2eebda;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *capture_saved_link(unsigned char *image) {
 unsigned char *hook=VirtualAlloc(NULL,64,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("link snapshot");
 unsigned char *q=hook;memcpy(q,image+0x2ec3a9,4);q+=4;
 const unsigned char save[]={0x89,0x86,0xe0,0x01,0,0};memcpy(q,save,6);q+=6;
 *q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ec3b7)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ec3a9;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;FlushInstructionCache(GetCurrentProcess(),hook,64);return hook;
}

static void *capture_selected_slot(unsigned char *image) {
 unsigned char *hook=VirtualAlloc(NULL,64,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("slot snapshot");
 unsigned char *q=hook;memcpy(q,image+0x2eeab7,6);q+=6;
 const unsigned char save[]={0x89,0x8e,0xdc,0x01,0,0};memcpy(q,save,6);q+=6;
 *q++=0xe9;uint32_t rel=(uint32_t)(image+0x2eeabd)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2eeab7;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;FlushInstructionCache(GetCurrentProcess(),hook,64);return hook;
}

static void rebase_data(unsigned char *image,uint32_t start,uint32_t end,uint32_t old,unsigned expected) {
 unsigned count=0;uint32_t address=(uint32_t)image+old-0x400000;
 for(uint32_t p=start;p+4<=end;p++){uint32_t value;memcpy(&value,image+p-0x400000,4);if(value==old){memcpy(image+p-0x400000,&address,4);count++;p+=3;}}
 if(count!=expected)die("relocation count");
}
typedef int (__cdecl *Bounded)(int);
static Bounded original_bounded;
static int32_t observed_draw;
static uint32_t trait_count;static int32_t trait_bounds[2],trait_values[2];
static int __cdecl capture_bounded(int bound){int value=original_bounded(bound);if(bound==50){observed_draw=value;}else{if(trait_count>=2)die("too many trait draws");trait_bounds[trait_count]=bound;trait_values[trait_count]=value;trait_count++;}return value;}

static uint32_t before_roll[3],roll_count;static int32_t roll_bounds[14],roll_values[14];
static int __cdecl capture_roll(int bound){if(roll_count>=14)die("too many roll calls");int value=original_bounded(bound);roll_bounds[roll_count]=bound;roll_values[roll_count++]=value;return value;}
static void *install_roll(unsigned char *image){
 const uint32_t sites[]={0x006f44c1,0x006f44e5,0x006f4501,0x006f4510,0x006f452c,0x006f453f,0x006f4552,0x006f4565,0x006f4574,0x006f4590,0x006f459f,0x006f45bb,0x006f45ce,0x006f45e1};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t rel=(uint32_t)capture_roll-(uint32_t)(image+sites[i]-0x400000+5);memcpy(image+sites[i]-0x400000+1,&rel,4);}
 const uint32_t constants[]={0x6f44a7,0x6f44c9};
 for(int i=0;i<2;i++){uint32_t old;memcpy(&old,image+constants[i]-0x400000+2,4);if(old!=0x96d758)die("roll constant");old=(uint32_t)(image+0x56d758);memcpy(image+constants[i]-0x400000+2,&old,4);}
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("roll snapshot");
 unsigned char *q=hook;*q++=0x9c;*q++=0x50;
 const uint32_t globals[]={0x6d6c30,0x9e1f60,0x9e1f5c};
 for(int i=0;i<3;i++){*q++=0xa1;uint32_t src=(uint32_t)(image+globals[i]);memcpy(q,&src,4);q+=4;*q++=0xa3;uint32_t dst=(uint32_t)(before_roll+i);memcpy(q,&dst,4);q+=4;}
 *q++=0x58;*q++=0x9d;*q++=0x8b;*q++=0xce;*q++=0xe8;uint32_t rel=(uint32_t)(image+0x2f44a0)-(uint32_t)(q+4);memcpy(q,&rel,4);q+=4;
 *q++=0xe9;rel=(uint32_t)(image+0x2f05be)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2f05b7;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=site[6]=0x90;
 FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void *install_derived_head(unsigned char *image) {
 const uint32_t penalty_sites[]={0x6eecd7,0x6eecdd,0x6ef036,0x6ef03c,0x6ef042,0x6ef08a,0x6ef216,0x6ef258,0x6ef29a,0x6ef2e9,0x6ef32f,0x6ef42c};
 for(unsigned i=0;i<sizeof(penalty_sites)/sizeof(*penalty_sites);i++){uint32_t a;memcpy(&a,image+penalty_sites[i]-0x400000+2,4);if(a<0x960000||a>0x970000)die("penalty constant");a=(uint32_t)image+a-0x400000;memcpy(image+penalty_sites[i]-0x400000+2,&a,4);}
 const unsigned char first_aux[]={0xd9,0x86,0xc1,0,0,0};memcpy(image+0x2ef5d8,first_aux,6);
 const uint32_t auxiliary_sites[]={0x006ef5de,0x006ef5e4,0x006ef5f3,0x006ef624,0x006ef62a,0x006ef639,0x006ef66a,0x006ef672,0x006ef678,0x006ef687,0x006ef6b8,0x006ef6be,0x006ef6cd,0x006ef6f0,0x006ef6f6,0x006ef701,0x006ef707,0x006ef716,0x006ef747,0x006ef74f,0x006ef755,0x006ef764,0x006ef792,0x006ef798,0x006ef7a7,0x006ef7be,0x006ef7c4,0x006ef7d3,0x006ef7e7,0x006ef7ed,0x006ef7fc,0x006ef813,0x006ef819,0x006ef828};
 for(unsigned i=0;i<sizeof(auxiliary_sites)/sizeof(*auxiliary_sites);i++){uint32_t a;memcpy(&a,image+auxiliary_sites[i]-0x400000+2,4);if(a<0x960000||a>0x970000)die("auxiliary constant");a=(uint32_t)image+a-0x400000;memcpy(image+auxiliary_sites[i]-0x400000+2,&a,4);}
 unsigned constants=0;
 for(uint32_t a=0x6ef840;a+6<=0x6f0426;a++)if(image[a-0x400000]==0xdc && (image[a-0x400000+1]==5 || image[a-0x400000+1]==0x0d)) {
  uint32_t old;memcpy(&old,image+a-0x400000+2,4);if(old==0x9688b0 || old==0x968968 || old==0x967890 || old==0x96d728 || old==0x96d720 || old==0x96d718 || old==0x968e00){uint32_t v=(uint32_t)image+old-0x400000;memcpy(image+a-0x400000+2,&v,4);constants++;a+=5;}
 }
 if(constants!=158)die("head constant count");
 unsigned char *hook=VirtualAlloc(NULL,4096,MEM_COMMIT|MEM_RESERVE,PAGE_EXECUTE_READWRITE);if(!hook)die("head stages allocation");
 unsigned char *q=hook;
 // Capture BL; supply the original FILD input prepared by 006EF833..006EF83A.
 const unsigned char seed[]={0x88,0x9e,0xe4,1,0,0,0x0f,0xbe,0xeb,0x89,0x6c,0x24,0x1c};memcpy(q,seed,sizeof(seed));q+=sizeof(seed);
 *q++=0xe9;uint32_t rel=(uint32_t)(image+0x2ef83a)-(uint32_t)(q+4);memcpy(q,&rel,4);
 unsigned char *site=image+0x2ef833;site[0]=0xe9;rel=(uint32_t)hook-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;site[6]=0x90;
 q=hook+128;memcpy(q,image+0x2f041f,7);q+=7;
 for(uint32_t off=0x11a;off<0x126;off+=4){*q++=0x8b;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0x89;*q++=0x86;uint32_t dst=0x1e8+off-0x11a;memcpy(q,&dst,4);q+=4;}
 const uint32_t offsets[]={0x18c,0x190,0x18e,0x126,0x128,0x12a,0x12c,0x196,0x12e,0x130,0x132,0x134};
 for(int i=0;i<12;i++){*q++=0x0f;*q++=0xb7;*q++=0x86;memcpy(q,offsets+i,4);q+=4;*q++=0x66;*q++=0x89;*q++=0x86;uint32_t dst=0x220+i*2;memcpy(q,&dst,4);q+=4;}
 for(uint32_t off=0x11a;off<=0x196;off+=2){*q++=0x0f;*q++=0xb7;*q++=0x86;memcpy(q,&off,4);q+=4;*q++=0x66;*q++=0x89;*q++=0x86;uint32_t dst=0x300+off-0x11a;memcpy(q,&dst,4);q+=4;}
 const unsigned char dispatch[]={0xbd,63,0,0,0,0x31,0xdb,0x8d,0xbe,0x1a,1,0,0};memcpy(q,dispatch,sizeof(dispatch));q+=sizeof(dispatch);
 *q++=0xe9;rel=(uint32_t)(image+0x2f0426)-(uint32_t)(q+4);memcpy(q,&rel,4);
 site=image+0x2f041f;site[0]=0xe9;rel=(uint32_t)(hook+128)-(uint32_t)(site+5);memcpy(site+1,&rel,4);site[5]=0x90;site[6]=0x90;
 // Run the original table and loop with all63 constructed inputs compared.
 const uint32_t sites[]={0x6f045d,0x6f0495,0x6f04c0,0x6f04ca,0x6f04fe,0x6f0526,0x6f0545,0x6f054f,0x6f0557,0x6f0572,0x6f0578,0x6f0593};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x960000 || a>0x970000)die("dispatch constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 uint32_t a=(uint32_t)(image+0x2f05e8);memcpy(image+0x2f0435,&a,4);a=(uint32_t)(image+0x2f05c8);memcpy(image+0x2f043c,&a,4);
 for(int i=0;i<8;i++){memcpy(&a,image+0x2f05c8+i*4,4);if(a<0x6f0440 || a>0x6f0593)die("dispatch target");a=(uint32_t)image+a-0x400000;memcpy(image+0x2f05c8+i*4,&a,4);}
 site=image+0x2f05b7;site[0]=0xe9;rel=2;memcpy(site+1,&rel,4);
 FlushInstructionCache(GetCurrentProcess(),hook,4096);return hook;
}

static void graph_rebase(unsigned char *image) {
 const uint32_t refs[][2]={{0x600a9a,0xae2364},{0x600aba,0xb63c98},{0x600ace,0xb63c98},{0x600adb,0xb77c7a},{0x600ae7,0xb74c26},{0x600b47,0xb67a34},{0x600b50,0xae2364},{0x600ba7,0xb63c98},{0x600bd3,0xb63c98},{0x600c67,0xb67a34},{0x53b412,0xae23b4},{0x53b44e,0xae23a8},{0x53b4b1,0xb67a34},{0x53b4c4,0xae2350},{0x53b4d0,0xae235c},{0x540a19,0xb67a34},{0x540a2c,0xae235c},{0x540a32,0xae2350},{0x5fd491,0xb77c7a},{0x5fd49d,0xb74c26},{0x5fd4d8,0xae2364},{0x5fd578,0xb67a34},{0x5fd6d7,0xb77c7a},{0x5fd6e3,0xb74c26},{0x5fd722,0xae2364},{0x5fd7f5,0xb67a34},{0x5fe051,0xb77c7a},{0x5fe05d,0xb74c26},{0x5fe097,0xae2364},{0x5fe12c,0xb67a34},{0x53b969,0xb67a34},{0x53b97c,0xae2350},{0x53b988,0xae235c},{0x89834b,0xae2364},{0x898353,0xae235c},{0x898360,0xae2364},{0x89836a,0xae235c},{0x8983d8,0xb67a34},{0x8975fd,0xb67a34},{0x897641,0xae23bc}};
 for(unsigned i=0;i<sizeof(refs)/sizeof(*refs);i++){uint32_t old,v=(uint32_t)image+refs[i][1]-0x400000;memcpy(&old,image+refs[i][0]-0x400000,4);if(old!=refs[i][1]&&old!=v)die("graph rebase");memcpy(image+refs[i][0]-0x400000,&v,4);}
}

#ifdef CM_LIVE_REPLAY
#include "live_refresh_fixture.h"
#endif

int main(int argc,char **argv) {
#ifdef CM_LIVE_REPLAY
 if(argc!=4)die("usage: live caller original capture-pack output");
 live_prepare(argv[2]);
#else
 if(argc!=3)die("usage: refresh modifier original output");
#endif
 unsigned char *image=map_image(argv[1]);
 unsigned char alias_clubs[132*581]={0};uint32_t alias_country=11;for(int i=0;i<132;i++)memcpy(alias_clubs+i*581,&i,4);ca_setup(image,alias_clubs);
 void *derived_hook=install_derived_head(image);void *roll_hook=install_roll(image);
 original_bounded=(Bounded)(image+0x50cfc0);uint32_t call_rel=(uint32_t)capture_bounded-(uint32_t)(image+0x2ee2ed);memcpy(image+0x2ee2e9,&call_rel,4);
 rebase_data(image,0x9469fa,0x946a23,0xad6c30,3);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f60,7);
 rebase_data(image,0x90cfc0,0x90d126,0xde2798,2);
 rebase_data(image,0x90cfc0,0x90d126,0xde1f5c,3);
 rebase_data(image,0x90cfc0,0x90d126,0xaa2454,4);
 rebase_data(image,0x90cfc0,0x90d126,0xad4130,2);
 rebase_data(image,0x90cfc0,0x90d126,0x970a70,1);

 const uint32_t sites[]={0x6ec685,0x6ec745,0x6ec70a,0x6ec719,0x6ec827,0x6ec836,0x6ec84f};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t operands[]={0x6ec669,0x6ec756,0x53ce9a,0x53cea3,0x53ceb6,0x53cec5,0x4cf610,0x4cf625};
 for(unsigned i=0;i<sizeof(operands)/sizeof(*operands);i++){uint32_t a;memcpy(&a,image+operands[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("global");a=(uint32_t)image+a-0x400000;memcpy(image+operands[i]-0x400000,&a,4);}
 uint32_t v=16;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char db[16*79]={0},links[160]={0},manager[4],object[1024]={0},staff[128]={0},other[128]={0},player[128]={0},*club=alias_clubs+3*581,record[128]={0};
 unsigned char *match=calloc(1,0x10000);if(!match)die("allocate");
 v=(uint32_t)db;memcpy(image+0x6e2d0c,&v,4);v=(uint32_t)links;memcpy(manager,&v,4);v=(uint32_t)manager;memcpy(image+0x6e1050,&v,4);
 v=(uint32_t)staff;memcpy(object+0x69,&v,4);v=(uint32_t)player;memcpy(object+0x6d,&v,4);v=(uint32_t)match;memcpy(object+0x19e,&v,4);v=(uint32_t)record;memcpy(match+0x4792,&v,4);
 const uint32_t source_sites[]={0x6ebe0d,0x6ebe13,0x6ebe1d,0x6ebe40,0x6ebea6,0x6ebeaf,0x6ebec6,0x6ebed2,0x6ebede,0x6ebeea,0x6ebef6,0x6ebf02,0x6ebf0e,0x6ebf56,0x6ebf7b,0x6ebf88,0x6ebf8e,0x6ebf94,0x6ebfbb,0x6ebfc1,0x6ebfd1};
 for(unsigned i=0;i<sizeof(source_sites)/sizeof(*source_sites);i++){uint32_t a;memcpy(&a,image+source_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("source constant");a=(uint32_t)image+a-0x400000;memcpy(image+source_sites[i]-0x400000+2,&a,4);}
 const uint32_t extra[]={0x6ebe7b,0x6ebf69,0x54cdb4,0x54ce36,0x54ce42,0x54cec4,0x54ced0,0x54cf3d};
 for(unsigned i=0;i<sizeof(extra)/sizeof(*extra);i++){uint32_t a;memcpy(&a,image+extra[i]-0x400000,4);if(a<0xae1000||a>0xae3000)die("source global");a=(uint32_t)image+a-0x400000;memcpy(image+extra[i]-0x400000,&a,4);}
 image[0x6e2418]=1;
 v=(uint32_t)(image+0x2ebfe4);memcpy(image+0x2ebebe,&v,4);
 for(int j=0;j<9;j++){memcpy(&v,image+0x2ebfe4+j*4,4);if(v<0x6ebec2||v>0x6ebf18)die("source jump");v=(uint32_t)image+v-0x400000;memcpy(image+0x2ebfe4+j*4,&v,4);}
 Source source=(Source)(image+0x2ebd70);
 const uint32_t selection_ops[]={0x8975fd,0x897641,0x89834b,0x898353,0x898360,0x89836a,0x8983d8,0x600adb,0x600b47,0x600ba7,0x600bd3,0x600c67,0x540a19,};
 for(unsigned i=0;i<sizeof(selection_ops)/sizeof(*selection_ops);i++){uint32_t a;memcpy(&a,image+selection_ops[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+selection_ops[i]-0x400000,&a,4);}
 const uint32_t local_sites[]={0x6ec0e3,0x6ec0ed,0x6ec16c,0x6ec174,0x6ec197,0x6ec1da,0x6ec207,0x6ec22b,0x6ec231,0x6ec237,0x6ec24f,0x6ec25d,0x6ec26b,0x6ec27f,0x6ec28d,0x6ec29b,0x6ec2af,0x6ec2bd,0x6ec2cb,0x6ec2e3,0x6ec31a,0x6ec336,0x6ec33c};
 for(unsigned i=0;i<sizeof(local_sites)/sizeof(*local_sites);i++){uint32_t a;memcpy(&a,image+local_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("local constant");a=(uint32_t)image+a-0x400000;memcpy(image+local_sites[i]-0x400000+2,&a,4);}
 v=(uint32_t)(image+0x9e1d08);memcpy(image+0x2ec11e,&v,4);
 v=(uint32_t)(image+0x6e2c90);memcpy(image+0x2ec2f9,&v,4);
 unsigned char selection_ctx[0x610]={0},rows[132*145]={0},selection_staff[32*110]={0};
 unsigned char source_staff[40][128]={0},source_players[40][128]={0};
 v=(uint32_t)rows;memcpy(selection_ctx+0x601,&v,4);v=(uint32_t)selection_ctx;memcpy(image+0x9e1d08,&v,4);v=(uint32_t)selection_staff;memcpy(image+0x6e23bc,&v,4);
 for(int j=0;j<32;j++){int id=j*101-500;memcpy(selection_staff+j*110,&id,4);}
 for(int side=0;side<2;side++){v=(uint32_t)(match+0x930f+side*0x18e3);memcpy(match+0x8ebc+side*4,&v,4);}
 const uint32_t pipeline_sites[]={0x6ec3dc,0x6ec3e2,0x6ec50f,0x6ec51f,0x6ec529,0x6ec53a,0x6ec546,0x6ec552,0x6ec561,0x6ec588,0x6ec58e,0x6ec5a6,0x6ec5b6,0x6ec5c0,0x6ec5d1,0x6ec5dd,0x6ec5e9,0x6ec602,0x6ec624,0x6ec632,0x6ec886,0x6ec8b1,0x6ec9a0,0x6ec9b4,0x6ec9bc,0x6ec9ed,0x6eca69,0x6eca6f};
 for(unsigned i=0;i<sizeof(pipeline_sites)/sizeof(*pipeline_sites);i++){uint32_t a;memcpy(&a,image+pipeline_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("pipeline constant");a=(uint32_t)image+a-0x400000;memcpy(image+pipeline_sites[i]-0x400000+2,&a,4);}
 const uint32_t pipeline_ops[]={0x6ec3a0,0x6ec905,0x6eca0c};
 for(unsigned i=0;i<sizeof(pipeline_ops)/sizeof(*pipeline_ops);i++){uint32_t a;memcpy(&a,image+pipeline_ops[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+pipeline_ops[i]-0x400000,&a,4);}
 unsigned char competition[128]={0},related[128]={0};v=(uint32_t)competition;memcpy(record+0x14,&v,4);v=(uint32_t)related;memcpy(object+0xf9,&v,4);
 v=(uint32_t)(image+0x9e1d08);memcpy(image+0x2ec083,&v,4);
 unsigned char session_manager[8]={0},human[128]={0},leaders[2][128]={{0}},manager_staff[2][128]={{0}};
 unsigned char *session_states=hc_setup(image,session_manager);
 const uint32_t working_sites[]={0x6ee53a,0x6ee54c,0x6ee55e,0x6ee570,0x6ee582,0x6ee594,0x6ee5b7,0x6ee5c9,0x6ee5db,0x6ee5ed,0x6ee5ff,0x6ee611,0x6ee64b,0x6ee65d,0x6ee66f,0x6ee681,0x6ee693,0x6ee6a5,0x6ee6c8,0x6ee6da,0x6ee6ec,0x6ee6fe,0x6ee710,0x6ee722,0x6ee478,0x6ee48b,0x6ee4c0,0x6ee4e5,0x6ee4f7,0x6ee26a,0x6ee279,0x6ee28b,0x6ee29d,0x6ee2af,0x6ee2c1,0x6ee308,0x6ee31a,0x6ee32c,0x6ee33e,0x6ee350,0x6ee362,0x6ee3e3,0x6ee3f2,0x6ee407,0x6ee419,0x6ee42b,0x6ee43d,0x6ee44f,0x6ee06b,0x6ee07d,0x6ee08f,0x6ee0a1,0x6ee110,0x6ee122,0x6ee134,0x6ee146,0x6ee155,0x6ee164,0x6ee176,0x6ee188,0x6ee19a,0x6ee1ac,0x6ee1be,0x6ee1ef,0x6ee229,0x6ede46,0x6ede4c,0x6ede68,0x6ede6e,0x6ede8a,0x6ede90,0x6edea9,0x6edeaf,0x6edec8,0x6edece,0x6edee7,0x6edeed,0x6edf01,0x6edf07,0x6edf2a,0x6edf38,0x6edf46,0x6edf84,0x6edf98,0x6ede26,0x6ede2c,0x6eddcf,0x6eddd5,0x6edde5,0x6eddf6,0x6eddfc,0x6ede07,0x6edd11,0x6edcef,0x6edcf5,0x6edca2,0x6edcbb,0x6edcd3,0x6edc82,0x6edc88,0x6edc64,0x6edc6a,0x6edc46,0x6edc4c,0x6edc31,0x6edbe6,0x6edbff,0x6edc13,0x6edc1c,0x6edb93,0x6edb99,0x6edba6,0x6edbb7,0x6edbbd,0x6edbc8,0x6eda27,0x6eda2d,0x6eda49,0x6eda4f,0x6edaad,0x6edacd,0x6edad9,0x6edaf2,0x6edb0b,0x6edb11,0x6edb1c,0x6ed9e9,0x6ed9f5,0x6ed9ba,0x6ed9c6,0x6ed93b,0x6ed957,0x6ed987,0x6ed993,0x6ed581,0x6ed5f9,0x6ed61d,0x6ed659,0x6ed692,0x6ed69e,0x6ed7b2,0x6ed7ba,0x6ed7ef,0x6ed85b,0x6ed861,0x6ed893,0x6ed8a5,0x6ed8b0,0x6ed8b6,0x6ed8c2,0x6ed8db,0x6ed90a,0x6ed910,0x6ed91b,0x6ed54d,0x6ed559,0x6ed43b,0x6ed447,0x6ed4e4,0x6ed4f6,0x6ed50d,0x6ed513,0x6ed51e,0x6ed408,0x6ed414,0x6ed09a,0x6ed0f8,0x6ed12d,0x6ed141,0x6ed158,0x6ed1be,0x6ed1fa,0x6ed28c,0x6ed2dd,0x6ed30a,0x6ed376,0x6ed37c,0x6ed3ae,0x6ed3c0,0x6ed3c6,0x6ed3d2,0x6ecfe7,0x6ed007,0x6ed013,0x6ed02c,0x6ed037,0x6ed03d,0x6ed04b,0x6ed06a,0x6ed070,0x6ed07b,0x6ecfc4,0x6ecfd0,0x6ecf55,0x6ecf61,0x6ecf7a,0x6ecf91,0x6ecf97,0x6ecfa2,0x6ecf20,0x6ecf2c,0x6ecdd1,0x6ecdfb,0x6ece07,0x6ece5c,0x6ece9e,0x6eceb0,0x6eceda,0x6ecee0,0x6eceeb,0x6ecd13,0x6ecd1f,0x6ecd39,0x6ecd6b,0x6ecda5,0x6ecdb7,0x6eccbc,0x6eccd3,0x6eccd9,0x6ecce4,0x6ecbd1,0x6ecbfb,0x6ecc91,0x6ecca3,0x6ecaa3,0x6ecab7,0x6ecad4,0x544431,0x544437,0x544441,0x54444b,0x544451,0x544457,0x544466,0x544473,0x544482,0x54448c,0x6ecb52,0x6ecb60,0x6ecb6c,0x6ecbaf,0x6ecbbb,0x6ecbc1};
 for(unsigned i=0;i<sizeof(working_sites)/sizeof(*working_sites);i++){uint32_t a;memcpy(&a,image+working_sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("working constant");a=(uint32_t)image+a-0x400000;memcpy(image+working_sites[i]-0x400000+2,&a,4);}
 const uint32_t pow_globals[]={0x94606f,0x94608c,0x94607c,0x946099};
 for(unsigned i=0;i<sizeof(pow_globals)/sizeof(*pow_globals);i++){uint32_t a;memcpy(&a,image+pow_globals[i]-0x400000,4);if(a!=0xde2f84&&a!=0xad6c28)die("pow global");a=(uint32_t)image+a-0x400000;memcpy(image+pow_globals[i]-0x400000,&a,4);}
 // Original CRT negative-base domain path: relocate data operands only.
 const uint32_t domain_ops[]={0x952f14,0x952f26,0x952f38,0x9461d7,0x950f7c,0x952eae,0x952eb9};
 for(unsigned i=0;i<sizeof(domain_ops)/sizeof(*domain_ops);i++){uint32_t a;memcpy(&a,image+domain_ops[i]-0x400000,4);if(a<0xad0000||a>0xdf0000)die("domain global");a=(uint32_t)image+a-0x400000;memcpy(image+domain_ops[i]-0x400000,&a,4);}
 uint32_t runtime_mode;memcpy(&runtime_mode,image+0x9e2f84,4);if(runtime_mode!=0)die("unsupported CRT mode");
 uint32_t after_selected[35]={0};void *after_selected_hook=save_after_selected(image,after_selected);void *saved_link_hook=capture_saved_link(image);
 uint32_t after_relations[35]={0};void *after_relations_hook=save_after_relations(image,after_relations);void *slot_hook=capture_selected_slot(image);
 uint32_t before_relations[35]={0};void *relations_hook=save_before_relations(image,before_relations);
 unsigned char opponent_club[0x250]={0};uint32_t relations[13]={0};
 uint32_t before_link[38]={0};void *link_hook=save_before_link(image,before_link);
 uint32_t before_traits[38]={0};void *traits_hook=save_before_traits(image,before_traits);
 const uint32_t trait_calls[]={0x6ee59e,0x6ee6af};for(int i=0;i<2;i++){uint32_t rel=(uint32_t)capture_bounded-(uint32_t)(image+trait_calls[i]-0x400000+5);memcpy(image+trait_calls[i]-0x400000+1,&rel,4);}
 uint32_t before_flags=0;void *flags_hook=save_before_flags(image,&before_flags);
 void *context_hook=save_prefix_before_handling(image);
 unsigned char after_f5[256]={0};void *after_hook=save_after_f5(image,after_f5);
 unsigned char initial[256]={0};void *initial_hook=save_before_ed(image,initial);
 const uint32_t globals[]={0x6ee23f,0x6ee256,0x6ee037,0x6ee04d,0x6ee057,0x6ee05f};
 for(unsigned i=0;i<6;i++){uint32_t a;memcpy(&a,image+globals[i]-0x400000,4);a=(uint32_t)image+a-0x400000;memcpy(image+globals[i]-0x400000,&a,4);}
 v=17;memcpy(image+0x5cf590,&v,4);
 // Stop after the four club/manager correction blocks.
 // Retain the original epilogue and all original early returns.
 unsigned constant_count=0;
 for(uint32_t a=0x6ee74a;a+6<=0x6eea76;a++)if(image[a-0x400000]==0xd8 && (image[a-0x400000+1]==5 || image[a-0x400000+1]==0x0d)) {
  uint32_t old;memcpy(&old,image+a-0x400000+2,4);
  if(old==0x968990 || old==0x96d668 || old==0x96afc4){v=(uint32_t)image+old-0x400000;memcpy(image+a-0x400000+2,&v,4);constant_count++;a+=5;}
 }
 if(constant_count!=14)die("relation constant count");
 const uint32_t selected_floats[]={0x6eeb0b,0x6eeb2b,0x6eebbc,0x6eebce};
 for(int i=0;i<4;i++){uint32_t a;memcpy(&a,image+selected_floats[i]-0x400000+2,4);if(a!=0x96d668 && a!=0x968990)die("selected constant");a=(uint32_t)image+a-0x400000;memcpy(image+selected_floats[i]-0x400000+2,&a,4);}
 v=(uint32_t)(image+0x9e1d08);memcpy(image+0x2eeaae,&v,4);memcpy(image+0x2eeb74,&v,4);

 const uint32_t balance_floats[]={0x6eec01,0x6eec0b,0x6eec30,0x6eec5f,0x6eec69,0x6eec8e};
 for(int i=0;i<6;i++){uint32_t a;memcpy(&a,image+balance_floats[i]-0x400000+2,4);if(a!=0x96d664 && a!=0x96afa8 && a!=0x96d660)die("balance constant");a=(uint32_t)image+a-0x400000;memcpy(image+balance_floats[i]-0x400000+2,&a,4);}
 v=0x006ee72e - 0x006ee2d9;memcpy(image+0x2ee2d5,&v,4);
 graph_rebase(image);v=1;memcpy(image+0x6e23a8,&v,4);
 unsigned char parent_human[128]={0};int parent_staff_id=31,parent_club_id=3;memcpy(parent_human,&parent_staff_id,4);memcpy(alias_clubs+101*581,&parent_club_id,4);hc_ptr(alias_clubs+101*581+0xcf,parent_human);
 Select select=(Select)(image+0x497590);FlushInstructionCache(GetCurrentProcess(),image,0x700000);
 Link helper=(Link)(image+0x13ce90);
#ifdef CM_LIVE_REPLAY
 live_replay(image,argv[2],argv[3]);
 return 0;
#endif
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 const float floats[]={0,0.0000152587890625f,-0.0000152587890625f,0.125f,5.5f,20,65536,-65536};
 const int16_t bases[]={-32768,-1,0,79,80,124,125,32767};
 FILE *out=fopen(argv[2],"wb");if(!out)die("open");
 const signed char current_ages[]={-128,0,17,18,19,20,21,22,23,24,29,30,31,32,33,34,35,36,37,38,39,40,127,19,20,23,24,29,30,33,35,38};
 const signed char ages[]={-128,17,19,20,21,22,23,24,36,37,38,39,40,127};
 const unsigned char database[]={8,9,128,255};
 const int16_t strengths[]={3749,3750,3751,4249,4250,4251,32767,-32768};
 const signed char current_qualities[]={-128,0,1,4,5,6,9,10,14,15,16,127};
 const uint32_t flag_cases[]={0,1,2,4,0x10,8,0x80,0x2000,0x200,0x800,0x1000,0x4000,0x8000,0x80000,0x100000,0x200000,0x17,0x2088,0x38da00,0x38fa9f,0x20000,0x40,0x20040,0x60040};
 const unsigned char record_flags[]={0,1,128,255};
 const signed char trait_d[]={9,10,4,127};
 const int16_t trait_strengths[]={-32768,5249,5250,5251,32767,0};
 const signed char qualities[]={-128,-1,0,9,10,11,20,127};
 const uint16_t first_masks[]={0,1,0x880,0x8a0,0x8c0,0x8e0,0x8ac,0x898};
 const uint16_t second_masks[]={0,0x880,0x8a0,0x8c0,0x8e0,0x884,0x888,0x20};
 for(int mode=0;mode<3;mode++)for(int profile=0;profile<32;profile++)for(int pattern=0;pattern<4;pattern++)for(int raw=0;raw<256;raw++) {
  record[0x40]=record_flags[raw%4];
  int side=profile%2,club_id=profile%4<2?95:3;memcpy(club,&club_id,4);v=(uint32_t)club;memcpy(record+0x1c,&v,4);memcpy(record+0x20,&v,4);
  int human_id=pattern==3?15:16+profile%16;
  hc_club(club,human,session_states,club_id,pattern!=0,human_id,pattern==2?1:0,0);
  int parent_excluded=0;memcpy(session_states+15*42735+0x9ace,&parent_excluded,4);memcpy(session_states+15*42735+0x9a01,&parent_excluded,4);session_states[15*42735+0x9a05]=1;session_states[15*42735+0x9a06]=1;
  v=(uint32_t)&alias_country;memcpy(club+0x53,&v,4);
  int alternate=side!=0||record[0x40]==0;
  int row_index=club_id==95?(alternate&&pattern!=3?-1:95):(alternate&&(pattern==1||pattern==2)?115-profile%16:3);if(row_index<0)row_index=95;
  int target=profile*101-500;memcpy(rows+row_index*145+0x52,&target,4);
  for(int slot=0;slot<20;slot++){int32_t index=-1;if(pattern==0 && slot==profile%20)index=profile;if(pattern==2 && (slot==profile%20||slot==19))index=profile;if(pattern==3 && slot==0)index=0;memcpy(rows+row_index*145+2+slot*4,&index,4);}
  if(pattern==3){target=-500;memcpy(rows+row_index*145+0x52,&target,4);}
  int32_t first=0,second=1;for(int j=0;j<16;j++){memcpy(db+j*79,&first,4);memcpy(db+j*79+4,&second,4);db[j*79+0xa]=database[pattern];}
  memcpy(links+4,&club_id,4);memcpy(links+84,&club_id,4);links[79]=raw;links[0x44]=(unsigned char)(profile*23);
  int16_t club_rep=(int16_t)(profile*4703-32768);memcpy(club+0x80,&club_rep,2);
  int16_t td=profile*31;uint16_t ty=2001+profile%3;memcpy(image+0x6e2c90,&td,2);memcpy(image+0x6e2c92,&ty,2);
  for(int j=0;j<40;j++) {
   unsigned char *o=match+0x4796+j*0x1be,*st=source_staff[j],*pl=source_players[j];
   int32_t id=j%16;memcpy(st,&id,4);st[0x18]=(unsigned char)ages[(profile+j)%14];st[0x59]=(unsigned char)(profile*17+j);st[0x5b]=(unsigned char)qualities[(profile+j)%8];
   int16_t day=j*11;uint16_t year=1997+j%7;memcpy(st+0x3e,&day,2);memcpy(st+0x40,&year,2);
   int16_t rep=bases[(profile+j)%8],ability=(int16_t)(profile*4003+j*1001);memcpy(pl+0xd,&rep,2);memcpy(pl+5,&ability,2);
   pl[0x2f]=raw;pl[0x39]=(unsigned char)(profile*17+j*7);pl[0x44]=(unsigned char)(profile*13+j*11);
   v=(uint32_t)st;memcpy(o+0x69,&v,4);v=(uint32_t)pl;memcpy(o+0x6d,&v,4);v=(uint32_t)match;memcpy(o+0x19e,&v,4);o[0x27]=j/20;o[0x19]=j%20;
   // Only selected slots 0..19, but position reader accepts 0..10.
   uint16_t mask=first_masks[(profile+j/20+pattern)%8];
   if(j%20<11)memcpy(match+0x930f+(j/20)*0x18e3+(j%20)*2,&mask,2);
  }
  for(int s=0;s<2;s++){
   hc_ptr(match+0x8ec4+s*4,match+0x9330+s*0x18e3);
   for(int slot=0;slot<11;slot++){uint16_t mask=second_masks[(raw+s)%8];memcpy(match+0x9330+s*0x18e3+slot*2,&mask,2);}
  }
  object[0x27]=side;object[0x19]=profile%11;
  int32_t id=profile%16;memcpy(staff,&id,4);staff[0x18]=(unsigned char)current_ages[profile];staff[0x58]=(unsigned char)(profile*17);staff[0x5a]=(unsigned char)(profile*13);staff[0x5b]=(unsigned char)current_qualities[profile%12];staff[0x57]=(unsigned char)(raw*7-profile*3);
  int16_t base=bases[profile%8],cap=profile%16==15?32767:(int16_t)(profile*5309-32768),rep=(int16_t)(profile*3109-32768);memcpy(player+5,&base,2);memcpy(player+7,&cap,2);memcpy(player+0xd,&rep,2);
  player[0x3a]=(unsigned char)(raw*59-43*profile);player[0x3e]=(unsigned char)(raw*61+47*profile);player[0x43]=(unsigned char)(raw*71+profile*59);const signed char match_modes[]={0,1,8,32};match[1]=match_modes[profile%4];player[0x1b]=(unsigned char)(raw*73-profile*61);player[0x44]=(unsigned char)(raw*79+profile*67);player[0x3d]=(unsigned char)(raw*83-profile*71+pattern);player[0x1d]=(unsigned char)(raw*89-73*profile);player[0x1c]=(unsigned char)(raw*97+79*profile);player[0x1f]=(unsigned char)(raw*101-83*profile);player[0x20]=(unsigned char)(raw*103+89*profile);player[0x22]=(unsigned char)(raw*107-97*profile);player[0x28]=(unsigned char)(raw*109+profile*101);player[0x29]=(unsigned char)(raw*113-profile*103);player[0x2e]=(unsigned char)(raw*127+profile*107);player[0x36]=(unsigned char)(raw*131-profile*109);player[0x3c]=(unsigned char)(raw*137+profile*113);v=(pattern&1)?(uint32_t)competition:0;memcpy(club+0x57,&v,4);player[0x3f]=(unsigned char)(raw*139-profile*127);player[0x40]=(unsigned char)(raw*149+profile*131);player[0x42]=(unsigned char)(raw*151-profile*137);player[0x11]=(unsigned char)(pattern==0?9:10);player[0x13]=(unsigned char)(raw%3==0?14:15);player[0x14]=(unsigned char)(profile%3==0?9:10);player[0x15]=(unsigned char)(pattern==0?9:10);int32_t competition_id=profile%2==0?17:18;memcpy(competition,&competition_id,4);player[0x41]=(unsigned char)(raw*67-53*profile);player[0x39]=(unsigned char)(raw*53-profile*41);player[0x38]=(unsigned char)(raw*47+profile*37);player[0x37]=(unsigned char)(raw*43-profile*31);player[0x35]=(unsigned char)(raw*41+profile*29);player[0x33]=(unsigned char)(raw*37-profile*23);player[0x12]=profile%4<2?9:20;player[0x32]=(unsigned char)(raw*31-profile*19);player[0x31]=(unsigned char)(raw*29+profile*17);player[0x2b]=(unsigned char)(raw*23-profile*13);player[0x2a]=(unsigned char)(raw*19+profile*11);player[0x27]=(unsigned char)(raw*17+profile*7);player[0x24]=(unsigned char)(raw*11+profile*3);player[0x26]=(unsigned char)(raw*13-profile*5);player[0x23]=(unsigned char)(raw*7+profile);player[0x1e]=(unsigned char)(raw+profile*7);player[0x21]=(unsigned char)(profile*19);player[0x2c]=(unsigned char)(profile*23);player[0xf]=(profile%4==0||pattern%2)?20:0;
  object[0x17]=(unsigned char)(profile*17);object[0x100]=(unsigned char)(profile*29);object[0x118]=(unsigned char)(255-profile*13);object[0x119]=(unsigned char)(profile*31);
  int16_t f33=(int16_t)(profile*2701-32768),f31=(int16_t)(profile*4703-32768),team=(int16_t)(profile*2003-32768);memcpy(object+0x33,&f33,2);memcpy(object+0x31,&f31,2);memcpy(match+0x1ce +side*2,&team,2);
  match[0x1ad+side]=(unsigned char)(profile*17);record[0x3a]=pattern%2?6:8;
  const int16_t categories[]={4,5,8,9,12,-1};int16_t cv=categories[profile%6];memcpy(competition+0x69,&cv,2);id=pattern%2?90:89;memcpy(related,&id,4);
  for(int s=0;s<2;s++){
   hc_ptr(match+0x904d+s*0xd0,profile%4==0?NULL:leaders[s]);hc_ptr(leaders[s]+0x69,pattern==3?NULL:manager_staff[s]);
   int16_t word=(int16_t)(profile*4003+s*1001-32768);memcpy(manager_staff[s]+4,&word,2);manager_staff[s][0x0e]=(unsigned char)(profile*7+s*5);manager_staff[s][0x21]=(unsigned char)(255-raw+s*17);
  }
  uint32_t flags=(pattern%2?0x40000:0)|flag_cases[raw%24];memcpy(links+0x45,&flags,4);
  staff[0x5d]=(unsigned char)trait_d[(raw+profile)%4];
  int eligible=(signed char)staff[0x5a]<5 && (signed char)staff[0x5b]<6 && (signed char)staff[0x5d]<10;
  v=(pattern%3!=0||(flags&0x2088)!=0||(eligible&&(flags&0x20040)!=0))?(uint32_t)other:0;memcpy(staff+0x61,&v,4);other[0x44]=(unsigned char)(raw%2?14:15);memcpy(other+0xb,&strengths[raw%8],2);memcpy(other+0xd,&trait_strengths[raw%6],2);

  const int32_t denominators[]={-2147483647-1,-1,0,1,39,40,41,100,3999,4000,4001,100000,2147483647,16777215,16777216,16777217};
  const int32_t numerators[]={-2147483647-1,-1,0,1,2,100,101,102,2147483647,16777215,16777216,16777217};
  int32_t denominator=denominators[profile%16],negative=numerators[raw%12],positive=numerators[(raw/12+pattern)%12];
  for(int l=0;l<2;l++){memcpy(links+l*80+0xc,&denominator,4);memcpy(links+l*80+0x10,&negative,4);memcpy(links+l*80+0x14,&positive,4);}
  uint32_t seed=(uint32_t)raw*2654435761u+(uint32_t)profile;
  uint32_t cursor=(raw*199+profile*17)%51000;if(raw%4<3)cursor=50999-raw%4;
  memcpy(image+0x6d6c30,&seed,4);v=(uint32_t)(image+0x6a2454)+cursor*4;memcpy(image+0x9e1f60,&v,4);v=(uint32_t)(image+0x6d4130);memcpy(image+0x9e2798,&v,4);v=seed&32767;memcpy(image+0x9e1f5c,&v,4);
  // Preserve complete link payloads but select different physical records.
  memcpy(links+80,links,80);links[159]=(unsigned char)(raw*7+profile);links[80+0x44]=(unsigned char)(profile*23+7);
  int route=raw%4,a=route==0?club_id:route==3?4:2,b=route==1?club_id:route==3?2:4;
  memcpy(links+4,&a,4);memcpy(links+84,&b,4);ca_configure(image,2,club_id);
  v=(uint32_t)&alias_country;memcpy(club+0x53,&v,4);club[0x244]=1;
  // Distinct pointers with identical club contents preserve all upstream inputs.
  memcpy(opponent_club,club,sizeof(opponent_club));v=(uint32_t)opponent_club;memcpy(record+0x1c+(1-side)*4,&v,4);
  uint32_t tokens[44]={(uint32_t)club,(uint32_t)opponent_club,(uint32_t)leaders[0],(uint32_t)leaders[1]};for(int t=0;t<40;t++)tokens[4+t]=(uint32_t)source_staff[t];
  for(int g=0;g<4;g++)for(int j=0;j<3;j++)relations[1+g*3+j]=raw%5==0?0:tokens[(raw+g+j+pattern)%44];
  v=raw%7==0?0:(uint32_t)relations;memcpy(staff+0x65,&v,4);memset(before_relations,0,sizeof(before_relations));memset(after_relations,0,sizeof(after_relations));memset(after_selected,0,sizeof(after_selected));v=0;memcpy(object+0x1e0,&v,4);v=0xffffffff;memcpy(object+0x1dc,&v,4);
  observed_draw=INT32_MIN;trait_count=0;memset(trait_bounds,0,sizeof(trait_bounds));memset(trait_values,0,sizeof(trait_values));memset(before_traits,0,sizeof(before_traits));v=0;memcpy(object+0x1d8,&v,4);
  int8_t slot=select(selection_ctx,club,alternate,0);unsigned char *selected=match+0x4796+(side*20+slot)*0x1be;
  int8_t value=evaluate(source,selected,modes[mode]);uint32_t local[5];
  object[0x1e5]=raw%2;match[0xaf+side]=(unsigned char)(254+profile*23);
  uint64_t tactical_flag=(raw&2)?0x200000:0;memcpy(match+0xaa6d+side*0x18e3+(profile%11)*8,&tactical_flag,8);
  const float field4d[]={0,0.25f,50,100,10000,-128,65536,-65536};memcpy(object+0x4d,field4d+raw%8,4);roll_count=0;
  run_pipeline(image+0x2eecb0,object,selected,modes[mode],local);
  memcpy(initial+0xed,object+0xed,4);
  if(fwrite(&slot,1,1,out)!=1||fwrite(&value,1,1,out)!=1||fwrite(local,4,5,out)!=5||fwrite(object+0x3b,2,1,out)!=1||fwrite(initial+0x7d,4,1,out)!=1||fwrite(object+0x1d4,4,1,out)!=1||fwrite(initial+0x8d,4,1,out)!=1||fwrite(initial+0x91,4,1,out)!=1||fwrite(initial+0x95,4,1,out)!=1||fwrite(initial+0x99,4,1,out)!=1||fwrite(initial+0xa5,4,1,out)!=1||fwrite(initial+0xa9,4,1,out)!=1||fwrite(initial+0xb1,4,1,out)!=1||fwrite(initial+0xb5,4,1,out)!=1||fwrite(initial+0xb9,4,1,out)!=1||fwrite(initial+0xbd,4,1,out)!=1||fwrite(initial+0xc5,4,1,out)!=1||fwrite(initial+0xc9,4,1,out)!=1||fwrite(initial+0xcd,4,1,out)!=1||fwrite(initial+0xd1,4,1,out)!=1||fwrite(initial+0xdd,4,1,out)!=1||fwrite(initial+0xe9,4,1,out)!=1||fwrite(initial+0xf1,4,1,out)!=1||fwrite(initial+0x71,4,1,out)!=1||fwrite(initial+0x79,4,1,out)!=1||fwrite(initial+0x75,4,1,out)!=1||fwrite(initial+0x81,4,1,out)!=1||fwrite(initial+0x85,4,1,out)!=1||fwrite(initial+0x89,4,1,out)!=1||fwrite(initial+0x9d,4,1,out)!=1||fwrite(initial+0xa1,4,1,out)!=1||fwrite(initial+0xad,4,1,out)!=1||fwrite(initial+0xc1,4,1,out)!=1||fwrite(initial+0xd9,4,1,out)!=1||fwrite(initial+0xd5,4,1,out)!=1||fwrite(initial+0xe1,4,1,out)!=1||fwrite(initial+0xe5,4,1,out)!=1||fwrite(initial+0xed,4,1,out)!=1||fwrite(after_f5+0xf5,4,1,out)!=1||fwrite(after_f5+0x9d,4,1,out)!=1||fwrite(after_f5+0xf1,4,1,out)!=1||fwrite(after_f5+0x95,4,1,out)!=1||fwrite(after_f5+0x91,4,1,out)!=1||fwrite(after_f5+0x7d,4,1,out)!=1||fwrite(after_f5+0xad,4,1,out)!=1||fwrite(after_f5+0xa9,4,1,out)!=1||fwrite(after_f5+0xdd,4,1,out)!=1||fwrite(after_f5+0xb9,4,1,out)!=1||fwrite(after_f5+0xcd,4,1,out)!=1||fwrite(after_f5+0xc5,4,1,out)!=1)die("write");
  if(!before_traits[37]){memcpy(before_traits,before_link,sizeof(before_traits));before_flags=before_link[(0xf5-0x71)/4];}
  uint32_t post[39];memcpy(post,before_traits,136);post[34]=before_traits[37];post[35]=before_traits[34];post[36]=(before_traits[35]-(uint32_t)(image+0x6a2454))/4;post[37]=before_traits[36];post[38]=(uint32_t)observed_draw;
  post[(0xf5-0x71)/4]=before_flags;
  if(fwrite(post,4,39,out)!=39)die("post write");
  if(fwrite(before_traits+(0xf5-0x71)/4,4,1,out)!=1)die("flags write");
  uint32_t traits[43];memcpy(traits,before_relations[34]?before_relations:(uint32_t *)(object+0x71),136);traits[34]=before_roll[0];traits[35]=(before_roll[1]-(uint32_t)(image+0x6a2454))/4;traits[36]=before_roll[2];traits[37]=trait_count;memcpy(traits+38,trait_bounds,8);memcpy(traits+40,trait_values,8);traits[42]=before_relations[34];
  if(fwrite(traits,4,43,out)!=43)die("traits write");
  if(fwrite(after_relations[34]?after_relations:(uint32_t *)(object+0x71),4,34,out)!=34)die("relations write");
  if(fwrite(after_selected[34]?after_selected:(uint32_t *)(object+0x71),4,34,out)!=34 || fwrite(object+0x1dc,4,1,out)!=1)die("selected relation write");
  if(fwrite(object+0x71,4,34,out)!=34)die("final write");
  uint32_t saved_link,history[4]={0};memcpy(&saved_link,object+0x1e0,4);history[0]=saved_link!=0;if(saved_link)memcpy(history+1,(unsigned char *)saved_link+0xc,12);
  if(fwrite(history,4,4,out)!=4)die("history write");
  int32_t seed_result=(signed char)object[0x1e4];
  if(fwrite(&seed_result,4,1,out)!=1 || fwrite(object+0x1e8,2,6,out)!=6 || fwrite(object+0x11a,2,6,out)!=6 || fwrite(object+0x37,2,1,out)!=1)die("head write");
  if(fwrite(object+0x220,2,12,out)!=12)die("extra input write");
  const uint32_t opening_offsets[]={0x18c,0x190,0x18e,0x126,0x128,0x12a,0x12c,0x196,0x12e,0x130,0x132,0x134};
  for(int i=0;i<12;i++)if(fwrite(object+opening_offsets[i],2,1,out)!=1)die("extra output write");
  if(fwrite(object+0x300,2,63,out)!=63 || fwrite(object+0x11a,2,63,out)!=63 || fwrite(match+0xaf+side,1,1,out)!=1 || fwrite(object+0x10e,1,10,out)!=10)die("all derived write");
  if(roll_count!=14)die("roll count");
  uint32_t final_state[3];memcpy(final_state,image+0x6d6c30,4);memcpy(&v,image+0x9e1f60,4);final_state[1]=(v-(uint32_t)(image+0x6a2454))/4;memcpy(final_state+2,image+0x9e1f5c,4);
  if(fwrite(object+0x104,1,10,out)!=10 || fwrite(final_state,4,3,out)!=3 || fwrite(roll_bounds,4,14,out)!=14 || fwrite(roll_values,4,14,out)!=14)die("roll write");
 }

 if(fclose(out))die("close");VirtualFree(roll_hook,0,MEM_RELEASE);VirtualFree(link_hook,0,MEM_RELEASE);VirtualFree(derived_hook,0,MEM_RELEASE);VirtualFree(saved_link_hook,0,MEM_RELEASE);VirtualFree(after_selected_hook,0,MEM_RELEASE);VirtualFree(slot_hook,0,MEM_RELEASE);VirtualFree(after_relations_hook,0,MEM_RELEASE);VirtualFree(relations_hook,0,MEM_RELEASE);VirtualFree(traits_hook,0,MEM_RELEASE);VirtualFree(flags_hook,0,MEM_RELEASE);VirtualFree(after_hook,0,MEM_RELEASE);VirtualFree(initial_hook,0,MEM_RELEASE);VirtualFree(context_hook,0,MEM_RELEASE);free(session_states);free(match);VirtualFree(image,0,MEM_RELEASE);fprintf(stderr,"completed refresh caller\n");return 0;
}
