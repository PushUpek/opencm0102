/* Original006E2000. Controlled pure006E2F20 matrix in this oracle only. */
#define main unused_penalty_main
#include "main.c"
#undef main
static int32_t ratings[20][20];
static int __cdecl score(void*staff,void*info,void*player,unsigned role){(void)info;(void)player;role=(uint16_t)role;uint32_t id;memcpy(&id,staff,4);if(id>=20||role<1||role>20)die("assignment score index");return ratings[id][role-1];}
static void * __cdecl allocate(unsigned count,unsigned size){return calloc(count,size);}
static void __cdecl release(void*p){free(p);}
static void jump(unsigned char*image,unsigned at,void*target){unsigned char*p=image+at-0x400000;p[0]=0xe9;int32_t displacement=(int32_t)((unsigned char*)target-p-5);memcpy(p+1,&displacement,4);}
int main(int argc,char**argv){
 if(argc!=3)die("usage: assignment original output");unsigned char*image=map_image(argv[1]);
 jump(image,0x6e2f20,score);jump(image,0x945501,allocate);jump(image,0x9452ca,release);
 typedef unsigned(__cdecl *Assign)(void*,int,void*,int,int,void*,unsigned,void*,void*,void*,void*,void*,void*,unsigned,void*);
 Assign assign=(Assign)(image+0x2e2000);
 static unsigned char staff[20][110],info[20][64];void*candidates[20],*selected[20];uint16_t roles[20],other[20]={0};uint64_t options[20]={0};unsigned char bytes[20]={0};
 FILE*f=fopen(argv[2],"wb");uint32_t header[]={0x31415343,8192,1768};if(!f||fwrite(header,4,3,f)!=3)die("assignment header");
 for(unsigned k=0;k<8192;k++){
  uint32_t row[442]={0};row[0]=9+k%12;row[1]=1+(k/12)%11;if(row[1]>row[0])row[1]=row[0];
  for(unsigned j=0;j<20;j++){
   row[2+j]=j<row[0]&&!(j+1==row[0]&&row[0]>row[1]&&k%3==0);
   memcpy(staff[j],&j,4);uint32_t pointer=row[2+j]?(uint32_t)info[j]:0;memcpy(staff[j]+0x61,&pointer,4);candidates[j]=staff[j];roles[j]=(uint16_t)(j+1);selected[j]=0;
   for(unsigned c=0;c<20;c++){
    int32_t value=k%7==0?100:(int32_t)((k*101+j*733+c*347+j*c*137)%36001)-18000;
    ratings[j][c]=value;memcpy(row+22+j*20+c,&value,4);
   }
  }
  unsigned returned=assign(candidates,(int)row[0],roles,(int)row[1],0,selected,0,0,0,0,0,options,bytes,0,other);
  if(returned!=1)die("assignment return");
  for(unsigned j=0;j<row[1];j++){
   unsigned found=0;for(unsigned id=0;id<20;id++)if(selected[j]==staff[id]){row[422+j]=id+1;found=1;break;}if(!found)die("assignment result pointer");
  }
  if(fwrite(row,4,442,f)!=442)die("assignment row");
 }
 if(fclose(f))die("assignment close");return 0;
}
