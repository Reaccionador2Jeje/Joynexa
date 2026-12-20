#include <SDL.h>
#include <SDL_ttf.h>
#include <algorithm>
#include <array>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>
#if defined(__linux__)
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>
#endif

namespace {
struct Item { const char* title; const char* detail; SDL_Color color; };
constexpr int BASE_W=1280, BASE_H=720;
const std::array<Item,5> ITEMS{{
 {"Biblioteca","Juegos y aplicaciones instalados",{48,105,190,255}},
 {"Tienda","Descubre juegos para Joynexa",{112,75,177,255}},
 {"Ajustes","Pantalla, audio y controles",{36,132,112,255}},
 {"Terminal","Herramientas del sistema",{145,91,45,255}},
 {"Escritorio","Volver a tu entorno Linux",{67,91,116,255}}
}};
class App {
 SDL_Window* win=nullptr; SDL_Renderer* ren=nullptr; TTF_Font* font=nullptr; TTF_Font* small=nullptr;
 std::vector<SDL_GameController*> pads; int selected=0; bool fullscreen=false; bool running=true;
 enum class Page { Home, Library, Store, Settings } page=Page::Home;
 std::string status="Bienvenido a Joynexa Console 0.1.0";
 TTF_Font* openFont(int size) {
  const char* paths[]={"/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf","/usr/share/fonts/truetype/liberation2/LiberationSans-Regular.ttf","/usr/share/fonts/truetype/freefont/FreeSans.ttf"};
  for(auto p:paths) if(auto* f=TTF_OpenFont(p,size)) return f; return nullptr;
 }
 void text(const std::string& s,int x,int y,TTF_Font* f,SDL_Color c={238,242,250,255}) {
  SDL_Surface* surf=TTF_RenderUTF8_Blended(f,s.c_str(),c); if(!surf)return;
  SDL_Texture* tex=SDL_CreateTextureFromSurface(ren,surf);
  if(tex){SDL_Rect r{x,y,surf->w,surf->h};SDL_RenderCopy(ren,tex,nullptr,&r);SDL_DestroyTexture(tex);} SDL_FreeSurface(surf);
 }
 void rect(SDL_Rect r,SDL_Color c){SDL_SetRenderDrawColor(ren,c.r,c.g,c.b,c.a);SDL_RenderFillRect(ren,&r);}
 void move(int d){ if(page!=Page::Home)return; selected=(selected+d+5)%5; }
 void launchTerminal(){
#if defined(__linux__)
  const char* term=std::getenv("TERMINAL");
  const char* candidates[]={term,"x-terminal-emulator","xfce4-terminal","lxterminal","xterm"};
  for(auto c:candidates){if(!c||!*c)continue; pid_t p=fork(); if(p==0){execlp(c,c,(char*)nullptr);_exit(127);} if(p>0){status="Terminal lanzada";return;}}
  status="No se encontro terminal. Instala xterm o un emulador.";
#else
  status="Terminal no disponible en esta plataforma.";
#endif
 }
 void activate(){
  if(page!=Page::Home){page=Page::Home;return;}
  switch(selected){
   case 0: page=Page::Library;break;
   case 1: page=Page::Store;break;
   case 2: page=Page::Settings;break;
   case 3: launchTerminal();break;
   case 4: running=false;break;
  }
 }
 void event(const SDL_Event& e){
  if(e.type==SDL_QUIT)running=false;
  if(e.type==SDL_KEYDOWN&&!e.key.repeat){
   switch(e.key.keysym.sym){
    case SDLK_LEFT:move(-1);break; case SDLK_RIGHT:move(1);break;
    case SDLK_UP:move(-1);break; case SDLK_DOWN:move(1);break;
    case SDLK_RETURN:case SDLK_SPACE:activate();break;
    case SDLK_ESCAPE:if(page!=Page::Home)page=Page::Home;else running=false;break;
    case SDLK_q:running=false;break;
    case SDLK_F11:fullscreen=!fullscreen;SDL_SetWindowFullscreen(win,fullscreen?SDL_WINDOW_FULLSCREEN_DESKTOP:0);break;
    default:break;
   }
  }
  if(e.type==SDL_CONTROLLERBUTTONDOWN){
   switch(e.cbutton.button){
    case SDL_CONTROLLER_BUTTON_DPAD_LEFT:case SDL_CONTROLLER_BUTTON_DPAD_UP:move(-1);break;
    case SDL_CONTROLLER_BUTTON_DPAD_RIGHT:case SDL_CONTROLLER_BUTTON_DPAD_DOWN:move(1);break;
    case SDL_CONTROLLER_BUTTON_A:activate();break;
    case SDL_CONTROLLER_BUTTON_B:if(page!=Page::Home)page=Page::Home;else running=false;break;
    default:break;
   }
  }
  if(e.type==SDL_CONTROLLERDEVICEADDED&&SDL_IsGameController(e.cdevice.which)){
   if(auto* p=SDL_GameControllerOpen(e.cdevice.which)){pads.push_back(p);status="Mando conectado";}
  }
  if(e.type==SDL_CONTROLLERDEVICEREMOVED)status="Mando desconectado";
 }
 void draw(){
  int w,h;SDL_GetRendererOutputSize(ren,&w,&h);
  SDL_SetRenderDrawColor(ren,12,16,26,255);SDL_RenderClear(ren);
  text("JOYNEXA",48,34,font,{105,184,255,255});
  text("CONSOLE  /  HYBRID GAMING ENVIRONMENT",50,73,small,{145,158,180,255});
  text("0.1.0",w-100,48,small,{145,158,180,255});
  if(page==Page::Home){
   text("Tu espacio de juego",50,137,font);
   int gap=16,left=50,top=205,cw=std::max(150,(w-2*left-4*gap)/5),ch=std::min(270,h/2);
   for(int i=0;i<5;i++){
    SDL_Rect r{left+i*(cw+gap),top,cw,ch};
    if(i==selected)rect({r.x-4,r.y-4,r.w+8,r.h+8},{235,241,255,255});
    rect(r,ITEMS[i].color);
    text(ITEMS[i].title,r.x+14,r.y+25,font);
    text(ITEMS[i].detail,r.x+14,r.y+72,small);
    if(i==selected)text("SELECCIONADO",r.x+14,r.y+r.h-34,small);
   }
   text("Flechas / D-pad: navegar    ENTER / A: abrir    F11: pantalla completa    Q: salir",50,h-78,small,{170,181,199,255});
  }else{
   const char* title=page==Page::Library?"Biblioteca":page==Page::Store?"Joynexa Store":"Ajustes";
   const char* desc=page==Page::Library?"Aun no hay juegos registrados. La biblioteca persistente llega en la siguiente version.":page==Page::Store?"Catalogo en desarrollo. Se admitiran juegos con distribucion autorizada.":"La configuracion de pantalla, audio y mandos se incorporara en la siguiente version.";
   text(title,55,165,font);text(desc,55,225,small,{190,200,218,255});
   text("ENTER / B / ESC: volver",55,h-80,small,{170,181,199,255});
  }
  rect({0,h-32,w,32},{21,27,40,255});text(status,20,h-26,small,{155,174,201,255});
  SDL_RenderPresent(ren);
 }
public:
 bool init(){
  if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_GAMECONTROLLER|SDL_INIT_EVENTS)!=0){std::cerr<<SDL_GetError()<<'\n';return false;}
  if(TTF_Init()!=0){std::cerr<<TTF_GetError()<<'\n';return false;}
  win=SDL_CreateWindow("Joynexa Console",SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,BASE_W,BASE_H,SDL_WINDOW_RESIZABLE);
  if(!win){std::cerr<<SDL_GetError()<<'\n';return false;}
  ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC);
  if(!ren)ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_SOFTWARE);
  if(!ren){std::cerr<<SDL_GetError()<<'\n';return false;}
  font=openFont(25);small=openFont(16);
  if(!font||!small){std::cerr<<"No se encontro una fuente TTF. Instala fonts-dejavu-core.\n";return false;}
  for(int i=0;i<SDL_NumJoysticks();++i)if(SDL_IsGameController(i))if(auto*p=SDL_GameControllerOpen(i))pads.push_back(p);
  return true;
 }
 int run(){while(running){SDL_Event e;while(SDL_PollEvent(&e))event(e);draw();}return 0;}
 ~App(){for(auto*p:pads)SDL_GameControllerClose(p);if(font)TTF_CloseFont(font);if(small)TTF_CloseFont(small);if(ren)SDL_DestroyRenderer(ren);if(win)SDL_DestroyWindow(win);TTF_Quit();SDL_Quit();}
};
}
int main(){App app;if(!app.init())return 1;return app.run();}
