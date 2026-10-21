#define main unused_penalty_main
#include "main.c"
#undef main
static void put32(void *p,uint32_t v){memcpy(p,&v,4);}
static uint32_t get32(void *p){uint32_t v;memcpy(&v,p,4);return v;}
static void normalize(unsigned char *match,uint32_t roster){for(unsigned s=0;s<2;s++){uint32_t v=get32(match+0xf59e + s*4);if(v&&(v<roster||(v-roster)%446||(v-roster)/446>=40))die("keeper identity");put32(match+0xf59e + s*4,v?(v-roster)/446+1:0);}}
int main(int argc,char **argv){
 if(argc!=3)die("usage keeper original output");unsigned char *image=map_image(argv[1]),*match=calloc(65536,1),*before=malloc(65536);uint16_t tactics[2][11];if(!match||!before)die("keeper allocation");
 typedef uint32_t (__attribute__((thiscall)) *Fn)(void *,int);Fn fn=(Fn)(image+0x2ce110);FILE *out=fopen(argv[2],"wb");if(!out)die("keeper output");uint32_t header[]={0x31504b43,1024,65536};fwrite(header,4,3,out);
 for(unsigned k=0;k<1024;k++){
  memset(match,0,65536);memset(tactics,0,sizeof(tactics));
  for(unsigned side=0;side<2;side++){
   tactics[side][(k/16+side)%11]=k%7?1:0;tactics[side][(k/32+side+3)%11]=k%5?2:1;put32(match+0x8ebc+4*side,(uint32_t)tactics[side]);
   for(unsigned j=0;j<20;j++){unsigned char *p=match+0x4796+(side*20+j)*446;memset(p,(j*17+k*31)&255,446);p[0x27]=side;p[0x19]=j<11?j:255;p[0x1a]=(j+3)%11;p[0x20]=255;
    if(k&1)p[0x19]=j<11?j+1:255;if(k&2)p[0x19]=j<11?255:254;if(k&4)p[0x19]=j<11?254:(j==15?6:255);if(k&8){p[0x19]=255;p[0x1a]=255;}
   }
   unsigned cached=(k/64+side)%4;if(cached)put32(match+0xf59e + side*4,(uint32_t)(match+0x4796+(side*20+(cached==1?0:cached==2?10:15))*446));
  }
  memcpy(before,match,65536);int side=(signed char)(unsigned char[]){0,1,2,255}[k%4];uint32_t selected=fn(match,side);if(selected&&(selected<(uint32_t)match+0x4796||(selected-(uint32_t)match-0x4796)%446))die("keeper selected");selected=selected?(selected-(uint32_t)match-0x4796)/446+1:0;
  for(unsigned s=0;s<2;s++){put32(before+0x8ebc+s*4,s+1);put32(match+0x8ebc+s*4,s+1);}normalize(before,(uint32_t)match+0x4796);normalize(match,(uint32_t)match+0x4796);
  uint32_t row[]={k,(uint32_t)side,selected};fwrite(row,4,3,out);fwrite(tactics,sizeof(tactics),1,out);fwrite(before,65536,1,out);fwrite(match,65536,1,out);
 }
 if(ferror(out)||fclose(out))die("keeper close");free(match);free(before);return 0;
}
