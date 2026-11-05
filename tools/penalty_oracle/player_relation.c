/* Complete original 005407E0 -> 005408C0 -> non-USA 0053D980. */
#define main scaling_main
#include "main.c"
#undef main
static unsigned char *rel_image;
static void *rv(uint32_t a){return rel_image+a-0x400000;}
static void put(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get(void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void relocate(uint32_t a,uint32_t target){if(get(rv(a))!=target)die("relation relocation fingerprint");put(rv(a),(uint32_t)rv(target));}
__attribute__((used))static void outside_usa(void){die("USA/date branch outside captured contract");}
static LONG WINAPI rel_fault(EXCEPTION_POINTERS *e){fprintf(stderr,"relation fault=%08lx\n",e->ContextRecord->Eip-(DWORD)rel_image+0x400000);ExitProcess(2);return EXCEPTION_CONTINUE_SEARCH;}
int main(int argc,char **argv){
 if(argc!=3)die("relation usage");rel_image=map_image(argv[1]);AddVectoredExceptionHandler(1,rel_fault);
 const uint32_t targets[10]={0x9cf2e4,0x9cf45c,0x9cf510,0x9cf3e4,0x9cf2dc,0x9cf224,0x9cf3f4,0x9cf360,0x9cf4f0,0x9cf434};
 const uint32_t operands[][2]={{0x53d9d3,0},{0x53d9d9,1},{0x53d9df,2},{0x53d9f1,3},{0x53d9f9,4},{0x53da1c,4},{0x53da28,3},{0x53da54,4},{0x53da70,5},{0x53da76,6},{0x53da97,7},{0x53daa6,8},{0x53dab0,9}};
 for(unsigned j=0;j<sizeof(operands)/sizeof(*operands);j++)relocate(operands[j][0],targets[operands[j][1]]);relocate(0x540942,0xae2364);
 unsigned char *gate=rv(0x53dabd);if(gate[0]!=0xe8||get(gate+1)!=0xfffffc7e)die("USA gate fingerprint");put(gate+1,(uint32_t)(uintptr_t)outside_usa-(uint32_t)(uintptr_t)(gate+5));
 const uint32_t ids[13]={61,161,207,129,93,11,134,95,200,150,74,84,25};
 const int words[8]={-32768,-5001,-1,0,1,5001,10000,32767};
 unsigned char arena[1024],saved[1024];unsigned char *source=arena,*partner=arena+128,*info=arena+256,*club0=arena+384,*club1=arena+608;uint32_t *nations=(void*)(arena+832);
 FILE *f=fopen(argv[2],"wb");if(!f)die("relation output");uint32_t header[3]={0x314c4552,4096,128};fwrite(header,4,3,f);
 for(unsigned k=0;k<4096;k++){
  unsigned domain=k%16,profile=k/16%32,cut=k/512;uint32_t row[32]={0};row[0]=k;row[1]=domain!=0&&profile%2==0;row[2]=domain!=0&&profile%2!=0;
  row[3]=1;row[4]=2;row[5]=11;row[6]=12;row[7]=11;row[8]=12;row[9]=0;
  switch(domain){case 1:row[4]=1;row[6]=row[5];break;case 2:row[6]=row[5];break;case 3:row[8]=row[7];break;case 4:row[9]=row[7];break;case 5:row[7]=2;row[8]=1;break;case 6:row[7]=3;row[9]=2;break;case 7:row[7]=6;row[8]=7;break;case 8:row[7]=8;row[8]=9;break;case 9:row[7]=9;row[8]=8;break;case 10:row[5]=2;row[8]=1;break;case 12:row[3]=0;break;case 13:row[4]=0;break;case 14:row[5]=row[6]=0;break;case 15:row[7]=row[8]=10;break;default:break;}
  row[10]=ids[row[7]-1];row[11]=ids[row[8]-1];row[12]=row[9]?ids[row[9]-1]:0;row[13]=row[5]?ids[row[5]-1]:0;
  row[14]=(uint32_t[]){0,83,84,85,0x7fffffff,0x80000000,0xffffffff,100}[cut];row[15]=100;
  row[16]=(uint32_t)(int32_t)(int16_t)(profile<24?10000:(profile-24)+8996);
  row[17]=(uint32_t)(int32_t)(int16_t)words[profile%8];row[18]=(uint32_t)(int32_t)(int16_t)words[(profile+3)%8];row[19]=(uint32_t)(int32_t)(int16_t)words[(profile+5)%8];
  if(profile>=24){row[17]=5000;row[19]=(uint32_t)(int32_t)-5001;}
  memcpy(row+20,ids,40);memset(arena,0,sizeof(arena));memcpy(nations,ids,sizeof(ids));
  put(source+0x39,row[3]?(uint32_t)club0:0);put(partner+0x39,row[4]?(uint32_t)(row[4]==1?club0:club1):0);put(club0+0x53,row[5]?(uint32_t)(nations+row[5]-1):0);put(club1+0x53,row[6]?(uint32_t)(nations+row[6]-1):0);
  put(source+0x1a,(uint32_t)(nations+row[7]-1));put(partner+0x1a,(uint32_t)(nations+row[8]-1));put(partner+0x1e,row[9]?(uint32_t)(nations+row[9]-1):0);put(partner,row[14]);put(source+0x61,(uint32_t)info);
  for(unsigned j=0;j<3;j++){int16_t word=row[17+j];memcpy(info+9+j*2,&word,2);}int16_t rating=row[16];memcpy((row[4]==1?club0:club1)+0x80,&rating,2);
  put(rv(0xae2364),row[15]);for(unsigned j=0;j<10;j++)put(rv(targets[j]),row[20+j]);memcpy(saved,arena,sizeof(arena));
  short actual=((short(__attribute__((cdecl))*)(void*,void*,int))rv(0x5407e0))(source,row[1]||row[2]?partner:NULL,0);
  if(memcmp(saved,arena,sizeof(arena)))die("relation wrote raw graph");row[30]=(uint32_t)(int32_t)actual;row[31]=1;if(fwrite(row,4,32,f)!=32)die("relation row");
 }
 if(fclose(f))die("relation close");fprintf(stderr,"relation cases=4096 raw_graph=true unchanged=true\n");return 0;
}
