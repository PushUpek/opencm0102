/* Private mapped-image setup for 0x00600A50(club,0,1,NULL,0).
 * No parent traversal or diagnostics are entered by these fixtures. */
static void hc_ptr(unsigned char *dst,void *p) {uint32_t v=(uint32_t)p;memcpy(dst,&v,4);}
static unsigned char *hc_setup(unsigned char *image,unsigned char *manager) {
 const uint32_t ops[]={0x600a9a,0x600aba,0x600ace,0x600b50,0x540a2c,0x540a32,0x53b97c,0x53b988,0x5fe097};
 for(unsigned i=0;i<sizeof(ops)/sizeof(*ops);i++){uint32_t a;memcpy(&a,image+ops[i]-0x400000,4);if(a<0xae1000||a>0xb80000)die("human global");a=(uint32_t)image+a-0x400000;memcpy(image+ops[i]-0x400000,&a,4);}
 uint32_t v=32;memcpy(image+0x6e2364,&v,4);v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);
 unsigned char *states=calloc(32,42735);if(!states)die("states");hc_ptr(manager,states);v=32;memcpy(manager+4,&v,4);hc_ptr(image+0x763c98,manager);return states;
}
static void hc_club(unsigned char *club,unsigned char *human,unsigned char *states,int club_id,int has_human,int staff_id,int excluded,int blocked) {
 memcpy(club,&club_id,4);memcpy(human,&staff_id,4);hc_ptr(club+0xcf,has_human?human:NULL);
 if(staff_id>=16 && staff_id<48){memcpy(states+(staff_id-16)*42735+0x9ace,&excluded,4);memcpy(states+(staff_id-16)*42735+0x9a01,&blocked,4);}
}
