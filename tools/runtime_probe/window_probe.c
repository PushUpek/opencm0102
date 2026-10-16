/* Inspect/capture only visible windows owned by the verified test-game PID. */
#include <windows.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
static DWORD target;static HWND windows[32];static unsigned count;
static BOOL CALLBACK collect(HWND window,LPARAM unused) {
 (void)unused;DWORD pid;GetWindowThreadProcessId(window,&pid);
 if(pid==target && IsWindowVisible(window) && count<32)windows[count++]=window;
 return TRUE;
}
static void string_json(const char *s){putchar('"');for(;*s;s++){unsigned char c=*s;if(c=='"'||c=='\\')printf("\\%c",c);else if(c<32)printf("\\u%04x",c);else putchar(c);}putchar('"');}
static const char *capture_stage;static DWORD capture_error;
static int capture(HWND window,const char *path) {
 capture_stage="client_rect";capture_error=0;
 RECT r;if(!GetClientRect(window,&r))return 0;
 int width=r.right,height=r.bottom;if(width<1||height<1||width>4096||height>4096)return 0;
 capture_stage="get_dc";
 HDC source=GetDC(window);if(!source)return 0;
 capture_stage="create_bitmap";
 HDC copy=CreateCompatibleDC(source);HBITMAP bitmap=CreateCompatibleBitmap(source,width,height);
 if(!copy||!bitmap){if(copy)DeleteDC(copy);if(bitmap)DeleteObject(bitmap);ReleaseDC(window,source);return 0;}
 HGDIOBJ old=SelectObject(copy,bitmap);
 capture_stage="bitblt";
 int ok=BitBlt(copy,0,0,width,height,source,0,0,SRCCOPY|CAPTUREBLT);
 if(!ok){capture_error=GetLastError();capture_stage="wm_printclient";DWORD_PTR printed=0;ok=SendMessageTimeoutA(window,WM_PRINTCLIENT,(WPARAM)copy,PRF_CLIENT|PRF_ERASEBKGND,SMTO_ABORTIFHUNG|SMTO_BLOCK,1000,&printed)!=0;}
 SelectObject(copy,old);
 BITMAPINFO info={0};info.bmiHeader.biSize=sizeof(BITMAPINFOHEADER);info.bmiHeader.biWidth=width;info.bmiHeader.biHeight=-height;info.bmiHeader.biPlanes=1;info.bmiHeader.biBitCount=32;info.bmiHeader.biCompression=BI_RGB;
 size_t bytes=(size_t)width*height*4;unsigned char *pixels=malloc(bytes);
 if(!pixels)ok=0;
 if(ok){capture_stage="get_dibits";ok=GetDIBits(copy,bitmap,0,height,pixels,&info,DIB_RGB_COLORS)==height;if(!ok)capture_error=GetLastError();}
 if(ok){capture_stage="write_bmp";FILE *f=fopen(path,"wb");if(!f)ok=0;else {BITMAPFILEHEADER header={0};header.bfType=0x4d42;header.bfOffBits=sizeof(header)+sizeof(info.bmiHeader);header.bfSize=header.bfOffBits+bytes;ok=fwrite(&header,1,sizeof(header),f)==sizeof(header)&&fwrite(&info.bmiHeader,1,sizeof(info.bmiHeader),f)==sizeof(info.bmiHeader)&&fwrite(pixels,1,bytes,f)==bytes;if(fclose(f))ok=0;}}
 free(pixels);DeleteObject(bitmap);DeleteDC(copy);ReleaseDC(window,source);if(ok)capture_stage="complete";return ok;
}
int main(int argc,char **argv) {
 if(argc!=3){fprintf(stderr,"usage: window_probe PID output-prefix\n");return 1;}
 target=strtoul(argv[1],NULL,0);EnumWindows(collect,0);
 printf("{\"pid\":%lu,\"windows\":[",target);
 for(unsigned i=0;i<count;i++) {
  char title[512]={0},path[4096];RECT r={0};GetWindowTextA(windows[i],title,sizeof(title));GetClientRect(windows[i],&r);
  if(snprintf(path,sizeof(path),"%s-%u.bmp",argv[2],i)>=(int)sizeof(path))return 2;
  int captured=capture(windows[i],path);
  printf("%s{\"handle\":%lu,\"title\":",i?",":"",(unsigned long)(uintptr_t)windows[i]);string_json(title);
  printf(",\"width\":%ld,\"height\":%ld,\"minimized\":%s,\"captured\":%s",r.right,r.bottom,IsIconic(windows[i])?"true":"false",captured?"true":"false");printf(",\"capture_stage\":\"%s\",\"capture_error\":%lu}",capture_stage,capture_error);
 }
 printf("]}\n");return 0;
}
