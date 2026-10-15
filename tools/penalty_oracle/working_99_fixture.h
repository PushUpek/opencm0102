static uint32_t evaluate99(void *entry,unsigned char *object,uint32_t modifier,int high,unsigned short cw) {
 unsigned short before,after;__asm__ volatile("fnstcw %0":"=m"(before));__asm__ volatile("fldcw %0"::"m"(cw));
 __asm__ volatile("pushl %%ebp\n\txorl %%ebp,%%ebp\n\tsubl $96,%%esp\n\tmovl %%eax,16(%%esp)\n\tcall *%%edi\n\taddl $96,%%esp\n\tpopl %%ebp"
 :"+a"(modifier),"+D"(entry),"+b"(high):"S"(object):"ecx","edx","memory","cc","st","st(1)");
 __asm__ volatile("fnstcw %0":"=m"(after));__asm__ volatile("fldcw %0"::"m"(before));if(after!=cw)die("cw changed");uint32_t result;memcpy(&result,object+0x99,4);return result;
}
static void one99(FILE *out,unsigned char *image,unsigned char *object,unsigned char *attributes,unsigned char *match,unsigned char *related,int ci,int mod,int raw,uint16_t first,uint16_t second,int high,int related_profile,unsigned short cw) {
 const uint32_t mods[]={0,0x80000000,0x2f800000,0xaf800000,0x3dcccccd,0xbdcccccd,0x3eb33333,0xbeb33333,0x3f000001,0xbf000001,0x41800001,0xc1800001,0x47800000,0xc7800000,0x37800001,0xb7800001};
 const int16_t commons[]={-32768,-1,0,1,150,151,32766,32767};const int32_t related_ids[]={89,90,-1,99};
 int side=ci%2,slot=mod==1?-1:mod==2?11:raw%11;uint32_t ptr=mod==0?0:(uint32_t)match;memcpy(object+0x19e,&ptr,4);object[0x27]=side;object[0x19]=slot;
 memcpy(object+0x3b,&commons[ci],2);attributes[0x27]=(unsigned char)raw;memcpy(related,&related_ids[related_profile],4);
 for(int s=0;s<2;s++)for(int j=0;j<11;j++){uint16_t f=s==side?first:(uint16_t)~first,t=s==side?second:(uint16_t)~second;memcpy(match+0x930f+s*0x18e3+j*2,&f,2);memcpy(match+0x9330+s*0x18e3+j*2,&t,2);}
 uint32_t result=evaluate99(image+0x2ecdca,object,mods[mod],high,cw);if(fwrite(&result,4,1,out)!=1)die("write");
}
static void setup99(unsigned char *image) {
 const uint32_t sites[]={0x6ecdd1,0x6ecdfb,0x6ece07,0x6ece5c,0x6ece9e};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
}
static void setup99_power(unsigned char *image) {
 const uint32_t sites[]={0x6eceb0,0x6eceda,0x6ecee0,0x6eceeb};
 for(unsigned i=0;i<sizeof(sites)/sizeof(*sites);i++){uint32_t a;memcpy(&a,image+sites[i]-0x400000+2,4);if(a<0x967000||a>0x96e000)die("power constant");a=(uint32_t)image+a-0x400000;memcpy(image+sites[i]-0x400000+2,&a,4);}
 const uint32_t ops[]={0x53b97c,0x53b988,0x94606f,0x94608c,0x94607c,0x946099};
 for(unsigned i=0;i<sizeof(ops)/sizeof(*ops);i++){uint32_t a;memcpy(&a,image+ops[i]-0x400000,4);if(a!=0xae2350&&a!=0xae235c&&a!=0xde2f84&&a!=0xad6c28)die("power global");a=(uint32_t)image+a-0x400000;memcpy(image+ops[i]-0x400000,&a,4);}
 uint32_t v=100;memcpy(image+0x6e235c,&v,4);v=5;memcpy(image+0x6e2350,&v,4);memcpy(&v,image+0x9e2f84,4);if(v!=0)die("CRT mode");
}
