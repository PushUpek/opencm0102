static void *save_prefix_before_handling(unsigned char *image) {
 const unsigned char original[]={0xdd,0x5c,0x24,0x1c,0x89,0x4c,0x24,0x34};unsigned char *site=image+0x2ecf0a;
 if(memcmp(site,original,8))die("prefix hook bytes");
 unsigned char *code=VirtualAlloc(NULL,128,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!code)die("prefix hook allocation");unsigned char *cursor=code;
 *cursor++=0x50;
 const unsigned char offsets[]={0x18,0x24,0x28,0x1c,0x14};
 for(int j=0;j<5;j++){
  const unsigned char load[]={0x8b,0x44,0x24,(unsigned char)(offsets[j]+4)},store[]={0x89,0x86};memcpy(cursor,load,4);cursor+=4;memcpy(cursor,store,2);cursor+=2;uint32_t offset=0x1c0+j*4;memcpy(cursor,&offset,4);cursor+=4;
 }
 *cursor++=0x58;memcpy(cursor,original,8);cursor+=8;*cursor++=0xe9;uint32_t delta=(uint32_t)(site+8)-(uint32_t)(cursor+4);memcpy(cursor,&delta,4);
 site[0]=0xe9;delta=(uint32_t)code-(uint32_t)(site+5);memcpy(site+1,&delta,4);memset(site+5,0x90,3);FlushInstructionCache(GetCurrentProcess(),code,128);return code;
}
