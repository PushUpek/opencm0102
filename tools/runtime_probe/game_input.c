/* Verify game HWND/PID/title before focusing it and sending real mouse/keyboard input.
 * Mouse actions move the host cursor; inspect a fresh screenshot before each action. */
#include <windows.h>
#include <stdint.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
int main(int argc,char **argv){
 if(argc>=3 && !strcmp(argv[3],"find")){HWND h=FindWindowA(NULL,"Championship Manager 01/02");DWORD pid=0;if(h)GetWindowThreadProcessId(h,&pid);printf("hwnd=%lu pid=%lu\n",(unsigned long)(uintptr_t)h,(unsigned long)pid);return 0;}
 if(argc>=4 && !strcmp(argv[3],"rect")){HWND window=(HWND)(uintptr_t)strtoul(argv[2],NULL,0);RECT r;if(!GetClientRect(window,&r))return 3;printf("client %ld %ld\n",(long)r.right,(long)r.bottom);return 0;}
 if(argc<5)return 1;
 DWORD expected=strtoul(argv[1],NULL,0),actual=0;HWND window=(HWND)(uintptr_t)strtoul(argv[2],NULL,0);
 GetWindowThreadProcessId(window,&actual);char title[128]={0};GetWindowTextA(window,title,sizeof(title));
 if(actual!=expected || !IsWindowVisible(window) || strcmp(title,"Championship Manager 01/02")){fprintf(stderr,"game window identity mismatch\n");return 2;}
 if(!strcmp(argv[3],"drag") && argc==8){
 int x=atoi(argv[4]),y=atoi(argv[5]),end_x=atoi(argv[6]),end_y=atoi(argv[7]);RECT r;
 if(!GetClientRect(window,&r)||x<0||y<0||end_x<0||end_y<0||x>=r.right||end_x>=r.right||y>=r.bottom||end_y>=r.bottom)return 3;
 if(!SetForegroundWindow(window) && GetForegroundWindow()!=window)return 8;
 POINT start={x,y},end={end_x,end_y};if(!ClientToScreen(window,&start)||!ClientToScreen(window,&end)||!SetCursorPos(start.x,start.y))return 9;
 INPUT event={0};event.type=INPUT_MOUSE;event.mi.dwFlags=MOUSEEVENTF_LEFTDOWN;if(SendInput(1,&event,sizeof(event))!=1)return 10;
 Sleep(80);for(int step=1;step<=10;step++){SetCursorPos(start.x+(end.x-start.x)*step/10,start.y+(end.y-start.y)*step/10);Sleep(30);}
 event.mi.dwFlags=MOUSEEVENTF_LEFTUP;if(SendInput(1,&event,sizeof(event))!=1)return 11;
 }else if((!strcmp(argv[3],"click") || !strcmp(argv[3],"right")) && argc==6){int x=atoi(argv[4]),y=atoi(argv[5]);RECT r;if(!GetClientRect(window,&r)||x<0||y<0||x>=r.right||y>=r.bottom)return 3;
 if(!SetForegroundWindow(window) && GetForegroundWindow()!=window)return 8;
 POINT point={x,y};if(!ClientToScreen(window,&point)||!SetCursorPos(point.x,point.y))return 9;
 INPUT event={0};event.type=INPUT_MOUSE;int right=!strcmp(argv[3],"right");event.mi.dwFlags=right?MOUSEEVENTF_RIGHTDOWN:MOUSEEVENTF_LEFTDOWN;
 if(SendInput(1,&event,sizeof(event))!=1)return 10;
 Sleep(80);event.mi.dwFlags=right?MOUSEEVENTF_RIGHTUP:MOUSEEVENTF_LEFTUP;if(SendInput(1,&event,sizeof(event))!=1)return 11;
  }else if(!strcmp(argv[3],"post") && argc==6){int x=atoi(argv[4]),y=atoi(argv[5]);RECT r;if(!GetClientRect(window,&r)||x<0||y<0||x>=r.right||y>=r.bottom)return 3;LPARAM lp=MAKELPARAM(x,y);if(!PostMessageA(window,WM_LBUTTONDOWN,MK_LBUTTON,lp))return 10;Sleep(120);if(!PostMessageA(window,WM_LBUTTONUP,0,lp))return 11;
}else if(!strcmp(argv[3],"text") && argc==5){
 if(strlen(argv[4])>32)return 12;
 for(const unsigned char *c=(const unsigned char *)argv[4];*c;c++)if(*c<32||*c>126)return 13;
 if(!SetForegroundWindow(window) && GetForegroundWindow()!=window)return 8;
 for(const unsigned char *c=(const unsigned char *)argv[4];*c;c++){
  INPUT event={0};event.type=INPUT_KEYBOARD;event.ki.wScan=*c;event.ki.dwFlags=KEYEVENTF_UNICODE;
  if(SendInput(1,&event,sizeof(event))!=1)return 14;
  event.ki.dwFlags=KEYEVENTF_UNICODE|KEYEVENTF_KEYUP;if(SendInput(1,&event,sizeof(event))!=1)return 15;Sleep(120);
 }
 }else if(!strcmp(argv[3],"key") && argc==5){unsigned key=strtoul(argv[4],NULL,0);if(key!=VK_ESCAPE&&key!=VK_RETURN&&key!=VK_TAB&&key!=VK_SPACE&&key!=VK_DELETE)return 5;
 if(!SetForegroundWindow(window) && GetForegroundWindow()!=window)return 8;
 INPUT event={0};event.type=INPUT_KEYBOARD;event.ki.wVk=key;
 if(SendInput(1,&event,sizeof(event))!=1)return 6;
 Sleep(80);event.ki.dwFlags=KEYEVENTF_KEYUP;if(SendInput(1,&event,sizeof(event))!=1)return 6;

 }else return 7;
 puts("input sent to verified game window");return 0;
}
