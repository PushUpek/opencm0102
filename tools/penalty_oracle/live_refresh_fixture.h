/* Offline replay only. Reserve captured dynamic addresses in this helper,
 * preserve pointer identities, and restore every captured region per call. */
typedef struct {uint32_t address,size;long offset;unsigned char *data;} Live_Region;
static Live_Region live_regions[1024];
static uint32_t live_count,live_match,live_indices[22],live_chunks[2048],live_chunk_count;
static void live_exact(FILE *f,void *data,size_t size){if(fread(data,1,size,f)!=size)die("short live pack");}
static void live_prepare(const char *path) {
 FILE *f=fopen(path,"rb");if(!f)die("open live pack");
 uint32_t magic;live_exact(f,&magic,4);live_exact(f,&live_count,4);live_exact(f,&live_match,4);live_exact(f,live_indices,sizeof(live_indices));
 if(magic!=0x314d434c || !live_count || live_count>1024 || live_match<0x1000000 || live_match>0x7fff0000)die("live pack header");
 for(unsigned i=0;i<22;i++)if(live_indices[i]>=40)die("live player index");
 for(unsigned i=0;i<live_count;i++) {
  Live_Region *r=&live_regions[i];live_exact(f,&r->address,4);live_exact(f,&r->size,4);
  if(!r->size || r->size>4096 || r->address<0x400000 || r->address>0x7fffffff-r->size)die("live region bounds");
  r->offset=ftell(f);if(r->offset<0 || fseek(f,r->size,SEEK_CUR))die("live pack seek");
  if(r->address<0x1000000)continue; /* Module globals are copied to the private PE. */
  for(uint32_t chunk=r->address&0xffff0000u;chunk<=((r->address+r->size-1)&0xffff0000u);chunk+=65536) {
   unsigned j;for(j=0;j<live_chunk_count;j++)if(live_chunks[j]==chunk)break;
   if(j<live_chunk_count)continue;
   if(live_chunk_count==2048)die("too many live chunks");
   void *p=VirtualAlloc((void *)chunk,65536,MEM_RESERVE|MEM_COMMIT,PAGE_READWRITE);
   if(p!=(void *)chunk){fprintf(stderr,"captured address unavailable: %08lx\n",(unsigned long)chunk);die("live address collision");}
   live_chunks[live_chunk_count++]=chunk;
  }
 }
 if(fgetc(f)!=EOF)die("trailing live pack");
 for(unsigned i=0;i<live_count;i++) {
  Live_Region *r=&live_regions[i];r->data=malloc(r->size);if(!r->data)die("live backup allocation");
  if(fseek(f,r->offset,SEEK_SET))die("live backup seek");live_exact(f,r->data,r->size);
 }
 fclose(f);
}
static void live_restore(unsigned char *image) {
 IMAGE_DOS_HEADER *dos=(void *)image;IMAGE_NT_HEADERS32 *nt=(void *)(image+dos->e_lfanew);
 for(unsigned i=0;i<live_count;i++) {
  Live_Region *r=&live_regions[i];unsigned char *dst=(void *)r->address;
  if(r->address<0x1000000) {
   if((uint64_t)r->address-0x400000+r->size>nt->OptionalHeader.SizeOfImage)die("live global outside image");
   dst=image+r->address-0x400000;
  }
  memcpy(dst,r->data,r->size);
 }
 for(int i=0;i<2;i++) {
  uint32_t offset=i?0x9e2798:0x9e1f60,pointer;memcpy(&pointer,image+offset,4);
  if(pointer<0xaa2454 || pointer>0xad4130 || (pointer-0xaa2454)%4)die("live PRNG pointer");
  pointer=(uint32_t)image+pointer-0x400000;memcpy(image+offset,&pointer,4);
 }
}
static void live_write(FILE *f,const void *p,size_t size){if(fwrite(p,1,size,f)!=size)die("live output write");}
static void live_replay(unsigned char *image,const char *input,const char *output) {
 (void)input;
 FILE *out=fopen(output,"wb");if(!out)die("open live caller output");
 const unsigned short modes[]={0x007f,0x027f,0x037f};
 unsigned char object[1024];uint32_t local[5];
 for(unsigned c=0;c<22;c++)for(unsigned mode=0;mode<3;mode++)for(unsigned update=0;update<2;update++) {
  live_restore(image);memset(object,0,sizeof(object));
  memcpy(object,(void *)(live_match+0x4796+live_indices[c]*0x1be),0x1be);
  if(object[0x19]>=11 || object[0x27]>1)die("live caller slot/side");
  object[0x1e5]=(unsigned char)update;roll_count=0;trait_count=0;memset(before_roll,0,sizeof(before_roll));
  run_pipeline(image+0x2eecb0,object,NULL,modes[mode],local);
  if(roll_count!=14)die("live roll count");
  /* Endpoint and pre-dispatch snapshot; float bits remain untouched. */
  live_write(out,object+0x71,34*4);live_write(out,object+0x300,63*2);live_write(out,object+0x11a,63*2);
  live_write(out,object+0x37,2);live_write(out,(void *)(live_match+0xaf+object[0x27]),1);
  live_write(out,object+0x10e,10);live_write(out,object+0x104,10);
  live_write(out,roll_bounds,14*4);live_write(out,roll_values,14*4);
  uint32_t state[3],pointer;memcpy(state,image+0x6d6c30,4);memcpy(&pointer,image+0x9e1f60,4);
  state[1]=(pointer-(uint32_t)(image+0x6a2454))/4;memcpy(state+2,image+0x9e1f5c,4);live_write(out,state,12);
#ifdef CM_LOOP_REFRESH_REPLAY
  live_write(out,object,0x1be);
  live_write(out,(void *)(live_match+0xaf),2);
#endif
 }
 if(fclose(out))die("live output close");
 fprintf(stderr,"completed live caller 132\n");
}
