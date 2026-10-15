/* Preserve the lifetime of the original local +0x1C before Handling reuses it.
 * The trampoline preserves EAX, flags, ESP and the FPU stack, then executes the
 * eight replaced original bytes (FSTP/MOV) before returning to 0x006ECF12. */
static void *save_context_before_handling(unsigned char *image) {
 const unsigned char original[]={0xdd,0x5c,0x24,0x1c,0x89,0x4c,0x24,0x34};
 unsigned char *site=image+0x2ecf0a;if(memcmp(site,original,8))die("context hook bytes");
 unsigned char *code=VirtualAlloc(NULL,64,MEM_RESERVE|MEM_COMMIT,PAGE_EXECUTE_READWRITE);if(!code)die("context hook allocation");
 const unsigned char capture[]={0x50,0x8b,0x44,0x24,0x20,0x89,0x86,0xd8,0x01,0,0,0x58};
 memcpy(code,capture,sizeof(capture));memcpy(code+sizeof(capture),original,8);
 unsigned char *ret=code+sizeof(capture)+8;ret[0]=0xe9;uint32_t delta=(uint32_t)(site+8)-(uint32_t)(ret+5);memcpy(ret+1,&delta,4);
 site[0]=0xe9;delta=(uint32_t)code-(uint32_t)(site+5);memcpy(site+1,&delta,4);memset(site+5,0x90,3);
 FlushInstructionCache(GetCurrentProcess(),code,64);return code;
}
