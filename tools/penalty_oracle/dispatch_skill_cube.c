#define main unused_penalty_main
#include "main.c"
#undef main

static void rebase(unsigned char *image, uint32_t offset, uint32_t expected) {
 uint32_t address;
 memcpy(&address,image+offset,4);
 if(address!=expected)die("unexpected CRT relocation");
 address=(uint32_t)image+address-0x400000;
 memcpy(image+offset,&address,4);
}

int main(int argc,char **argv) {
 if(argc!=4)die("usage: exe input output");
 unsigned char *image=map_image(argv[1]);
 rebase(image,0x54606f,0xde2f84);
 rebase(image,0x54607c,0xad6c28);
 rebase(image,0x54608c,0xde2f84);
 rebase(image,0x546099,0xad6c28);
 rebase(image,0x5461f5,0xad6c20);
 double exponent;
 memcpy(&exponent,image+0x568930,8);
 if(exponent!=3.)die("unexpected exponent");
 FILE *in=fopen(argv[2],"rb"),*out=fopen(argv[3],"wb");
 if(!in||!out)die("open");
 void *power=image+0x545ff0,*ftol=image+0x545640;
 unsigned short previous,control=0x027f;
 __asm__ volatile("fnstcw %0\n fldcw %1":"=m"(previous):"m"(control));
 int32_t row[4];
 while(fread(row,sizeof(row),1,in)==1) {
  int32_t result;
  memcpy(image+0x9e2f84,row+3,4);
  __asm__ volatile("flds %1\n fldl %2\n call *%%edi\n fiaddl %3\n fiaddl %4\n call *%%esi"
   :"=a"(result):"m"(row[0]),"m"(exponent),"m"(row[1]),"m"(row[2]),"D"(power),"S"(ftol)
   :"ecx","edx","memory","cc","st","st(1)","st(2)","st(3)");
  if(fwrite(row,sizeof(row),1,out)!=1||fwrite(&result,4,1,out)!=1)die("write");
 }
 __asm__ volatile("fldcw %0"::"m"(previous));
 if(!feof(in)||fclose(in)||fclose(out))die("close");
 return 0;
}
