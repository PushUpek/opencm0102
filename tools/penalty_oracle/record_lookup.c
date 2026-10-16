#define main unused_penalty_main
#include "main.c"
#undef main
static uint32_t seed=0x6e1cd0;
static uint32_t next_value(void){seed=seed*1664525u+1013904223u;return seed;}
int main(int argc,char **argv){
 if(argc!=3)die("usage lookup original output");unsigned char *image=map_image(argv[1]);typedef void *(__attribute__((thiscall)) *LookupFn)(void *,void *);LookupFn fn=(LookupFn)(image+0x2e1cd0);
 unsigned char object[0x30]={0},records[20*446],saved[20*446];uint32_t identities[4]={7,7,7,7};uint32_t pointer=(uint32_t)records;memcpy(object+0x23,&pointer,4);
 FILE *out=fopen(argv[2],"wb");if(!out)die("output");uint32_t header[]={0x31504b4c,20480,22};fwrite(header,4,3,out);unsigned matched=0;
 for(unsigned n=0;n<4096;n++)for(unsigned target=0;target<5;target++){
  unsigned char row[22];for(unsigned i=0;i<20;i++){row[i]=next_value()%5;memset(records+i*446,(unsigned char)(n+i),446);pointer=row[i]?(uint32_t)(identities+row[i]-1):0;memcpy(records+i*446+0x69,&pointer,4);records[i*446+0x19]=255;}
  if(n<21){for(unsigned i=0;i<20;i++){row[i]=(target+1)%5;pointer=row[i]?(uint32_t)(identities+row[i]-1):0;memcpy(records+i*446+0x69,&pointer,4);}if(n<20){row[n]=target;pointer=target?(uint32_t)(identities+target-1):0;memcpy(records+n*446+0x69,&pointer,4);}}
  row[20]=target;pointer=target?(uint32_t)(identities+target-1):0;memcpy(saved,records,sizeof(records));unsigned char saved_object[0x30];memcpy(saved_object,object,sizeof(object));void *result=fn(object,(void *)pointer);int index=-1;if(result){uintptr_t delta=(uintptr_t)result-(uintptr_t)records;if(delta%446||delta/446>=20)die("return identity");index=delta/446;matched++;}
  if(memcmp(saved,records,sizeof(records))||memcmp(saved_object,object,sizeof(object)))die("lookup wrote state");row[21]=(unsigned char)index;fwrite(row,22,1,out);
 }
 if(ferror(out)||fclose(out))die("close");fprintf(stderr,"lookup cases=20480 matched=%u\n",matched);return 0;
}
