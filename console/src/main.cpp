#include <SDL.h>
#include <SDL_ttf.h>
#include <algorithm>
#include <array>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>
#if defined(__linux__)
#include <unistd.h>
#include <sys/types.h>
#include <sys/wait.h>
#endif

namespace fs = std::filesystem;
namespace {
constexpr int BASE_W=1280, BASE_H=720;
struct Item { const char* title; const char* detail; SDL_Color color; };
const std::array<Item,5> ITEMS{{
 {"Biblioteca","Juegos y aplicaciones instalados",{48,105,190,255}},
 {"Tienda","Descubre juegos para Joynexa",{112,75,177,255}},
 {"Ajustes","Pantalla, audio y controles",{36,132,112,255}},
 {"Terminal","Herramientas del sistema",{145,91,45,255}},
 {"Escritorio","Volver a tu entorno Linux",{67,91,116,255}}
}};
struct Preferences {
 bool fullscreen=false;
 bool tvMode=false;
 int uiScale=100;
 int windowWidth=1280;
 int windowHeight=720;
};
class App {
 SDL_Window* win=nullptr;
 SDL_Renderer* ren=nullptr;
 TTF_Font* font=nullptr;
 TTF_Font* small=nullptr;
 std::vector<SDL_GameController*> pads;
 int selected=0;
 bool running=true;
 bool preferencesDirty=false;
 Preferences prefs;
 enum class Page { Home, Library, Store, Settings, About } page=Page::Home;
 std::string status="Bienvenido a Joynexa Console 0.2.0";
 std::string configPath;
 std::string sessionName="desconocida";

 std::string configFile() {
  const char* xdg=std::getenv("XDG_CONFIG_HOME");
  const char* home=std::getenv("HOME");
  fs::path base=xdg&&*xdg?fs::path(xdg):(home&&*home?fs::path(home)/".config":fs::temp_directory_path());
  return (base/"joynexa"/"console.conf").string();
 }
 void loadPreferences() {
  configPath=configFile();
  std::ifstream in(configPath);
  std::string key; int value;
  while(in>>key>>value) {
   if(key=="fullscreen") prefs.fullscreen=value!=0;
   else if(key=="tv_mode") prefs.tvMode=value!=0;
   else if(key=="ui_scale") prefs.uiScale=std::clamp(value,80,130);
   else if(key=="window_width") prefs.windowWidth=std::clamp(value,800,3840);
   else if(key=="window_height") prefs.windowHeight=std::clamp(value,450,2160);
  }
  if(const char* tv=std::getenv("JOYNEXA_TV_MODE");tv&&std::string(tv)=="1") prefs.tvMode=true;
 }
 void savePreferences() {
  try {
   fs::path p(configPath); fs::create_directories(p.parent_path());
   fs::path tmp=p; tmp += ".tmp";
   std::ofstream out(tmp,std::ios::trunc);
   if(!out){status="No se pudieron guardar los ajustes";return;}
   out<<"fullscreen "<<(prefs.fullscreen?1:0)<<"\n"
      <<"tv_mode "<<(prefs.tvMode?1:0)<<"\n"
      <<"ui_scale "<<prefs.uiScale<<"\n"
      <<"window_width "<<prefs.windowWidth<<"\n"
      <<"window_height "<<prefs.windowHeight<<"\n";
   out.close();
   if(!out){status="Error escribiendo ajustes";return;}
   fs::rename(tmp,p);
   status="Ajustes guardados";
  } catch(const std::exception& e) { status=std::string("Error guardando ajustes: ")+e.what(); }
 }
 void detectSession() {
  const char* desktop=std::getenv("XDG_CURRENT_DESKTOP");
  const char* session=std::getenv("XDG_SESSION_DESKTOP");
  if(desktop&&*desktop)sessionName=desktop;
  else if(session&&*session)sessionName=session;
  else if(std::getenv("WAYLAND_DISPLAY"))sessionName="Wayland";
  else if(std::getenv("DISPLAY"))sessionName="X11";
  else sessionName="sin sesión gráfica";
 }
 TTF_Font* openFont(int size) {
  const char* paths[]={"/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
   "/usr/share/fonts/truetype/liberation2/LiberationSans-Regular.ttf",
   "/usr/share/fonts/truetype/freefont/FreeSans.ttf"};
  for(auto p:paths) if(auto* f=TTF_OpenFont(p,size)) return f;
  return nullptr;
 }
 void text(const std::string& s,int x,int y,TTF_Font* f,SDL_Color c={238,242,250,255}) {
  SDL_Surface* surf=TTF_RenderUTF8_Blended(f,s.c_str(),c); if(!surf)return;
  SDL_Texture* tex=SDL_CreateTextureFromSurface(ren,surf);
  if(tex){SDL_Rect r{x,y,surf->w,surf->h};SDL_RenderCopy(ren,tex,nullptr,&r);SDL_DestroyTexture(tex);}
  SDL_FreeSurface(surf);
 }
 void rect(SDL_Rect r,SDL_Color c){SDL_SetRenderDrawColor(ren,c.r,c.g,c.b,c.a);SDL_RenderFillRect(ren,&r);}
 void move(int d) { if(page==Page::Home)selected=(selected+d+5)%5; }
 void launchTerminal() {
#if defined(__linux__)
  const char* term=std::getenv("TERMINAL");
  const char* candidates[]={term,"x-terminal-emulator","xfce4-terminal","lxterminal","xterm"};
  for(auto c:candidates) {
   if(!c||!*c)continue;
   pid_t p=fork();
   if(p==0){execlp(c,c,(char*)nullptr);_exit(127);}
   if(p>0){status=std::string("Solicitada apertura de ")+c;return;}
  }
  status="No se encontro terminal. Instala xterm o un emulador.";
#else
  status="Terminal no disponible en esta plataforma.";
#endif
 }
 void activate() {
  if(page!=Page::Home){page=Page::Home;return;}
  switch(selected) {
   case 0:page=Page::Library;break;
   case 1:page=Page::Store;break;
   case 2:page=Page::Settings;break;
   case 3:launchTerminal();break;
   case 4:running=false;break;
  }
 }
 void changeScale(int delta) {
  prefs.uiScale=std::clamp(prefs.uiScale+delta,80,130);
  status="Escala de interfaz: "+std::to_string(prefs.uiScale)+"%";
  savePreferences();
 }
 void toggleFullscreen() {
  prefs.fullscreen=!prefs.fullscreen;
  SDL_SetWindowFullscreen(win,prefs.fullscreen?SDL_WINDOW_FULLSCREEN_DESKTOP:0);
  savePreferences();
 }
 void handleSettingsKey(SDL_Keycode key) {
  switch(key) {
   case SDLK_LEFT:case SDLK_MINUS:changeScale(-5);break;
   case SDLK_RIGHT:case SDLK_PLUS:case SDLK_EQUALS:changeScale(5);break;
   case SDLK_t:prefs.tvMode=!prefs.tvMode;savePreferences();status=std::string("Modo TV ")+(prefs.tvMode?"activado":"desactivado");break;
   case SDLK_f:toggleFullscreen();break;
   case SDLK_s:savePreferences();break;
   default:break;
  }
 }
 void event(const SDL_Event& e) {
  if(e.type==SDL_QUIT)running=false;
  if(e.type==SDL_KEYDOWN&&!e.key.repeat) {
   if(page==Page::Settings)handleSettingsKey(e.key.keysym.sym);
   switch(e.key.keysym.sym) {
    case SDLK_LEFT:move(-1);break;case SDLK_RIGHT:move(1);break;
    case SDLK_UP:move(-1);break;case SDLK_DOWN:move(1);break;
    case SDLK_RETURN:case SDLK_SPACE:activate();break;
    case SDLK_ESCAPE:if(page!=Page::Home)page=Page::Home;else running=false;break;
    case SDLK_q:running=false;break;
    case SDLK_F11:toggleFullscreen();break;
    case SDLK_F1:page=Page::About;break;
    default:break;
   }
  }
  if(e.type==SDL_CONTROLLERBUTTONDOWN) {
   switch(e.cbutton.button) {
    case SDL_CONTROLLER_BUTTON_DPAD_LEFT:case SDL_CONTROLLER_BUTTON_DPAD_UP:
     if(page==Page::Settings)changeScale(-5);else move(-1);break;
    case SDL_CONTROLLER_BUTTON_DPAD_RIGHT:case SDL_CONTROLLER_BUTTON_DPAD_DOWN:
     if(page==Page::Settings)changeScale(5);else move(1);break;
    case SDL_CONTROLLER_BUTTON_A:activate();break;
    case SDL_CONTROLLER_BUTTON_B:if(page!=Page::Home)page=Page::Home;else running=false;break;
    case SDL_CONTROLLER_BUTTON_START:page=Page::Home;break;
    default:break;
   }
  }
  if(e.type==SDL_CONTROLLERDEVICEADDED&&SDL_IsGameController(e.cdevice.which)) {
   if(auto* p=SDL_GameControllerOpen(e.cdevice.which)) {
    pads.push_back(p);status="Mando conectado ("+std::to_string(pads.size())+")";
   }
  }
  if(e.type==SDL_CONTROLLERDEVICEREMOVED) {
   for(auto it=pads.begin();it!=pads.end();) {
    if(SDL_JoystickInstanceID(SDL_GameControllerGetJoystick(*it))==e.cdevice.which) {
     SDL_GameControllerClose(*it);it=pads.erase(it);
    } else ++it;
   }
   status="Mando desconectado ("+std::to_string(pads.size())+" activos)";
  }
  if(e.type==SDL_WINDOWEVENT&&e.window.event==SDL_WINDOWEVENT_SIZE_CHANGED) {
   prefs.windowWidth=e.window.data1;prefs.windowHeight=e.window.data2;
  }
 }
 void drawHome(int w,int h) {
  text("Tu espacio de juego",50,137,font);
  int gap=16,left=50,top=205;
  int cw=std::max(150,(w-2*left-4*gap)/5);
  int ch=std::min(270,h/2);
  for(int i=0;i<5;i++) {
   SDL_Rect r{left+i*(cw+gap),top,cw,ch};
   if(i==selected)rect({r.x-4,r.y-4,r.w+8,r.h+8},{235,241,255,255});
   rect(r,ITEMS[i].color);
   text(ITEMS[i].title,r.x+14,r.y+25,font);
   text(ITEMS[i].detail,r.x+14,r.y+72,small);
   if(i==selected)text("SELECCIONADO",r.x+14,r.y+r.h-34,small);
  }
  text("Flechas / D-pad: navegar    ENTER / A: abrir    F11: pantalla completa    Q: salir",50,h-78,small,{170,181,199,255});
 }
 void drawPanel(int h) {
  if(page==Page::Library) {
   text("Biblioteca",55,165,font);
   text("Aun no hay juegos registrados. El gestor de biblioteca se incorporara en la siguiente entrega.",55,225,small,{190,200,218,255});
  } else if(page==Page::Store) {
   text("Joynexa Store",55,165,font);
   text("Catalogo en desarrollo. Solo se publicaran juegos con distribucion autorizada.",55,225,small,{190,200,218,255});
  } else if(page==Page::Settings) {
   text("Ajustes",55,150,font);
   text("ESC / B: volver   |   F: pantalla completa   |   T: modo TV   |   S: guardar",55,205,small,{170,181,199,255});
   text("Escala de interfaz: "+std::to_string(prefs.uiScale)+"%  (izquierda/derecha o +/-)",55,265,small);
   text(std::string("Modo TV: ")+(prefs.tvMode?"ACTIVADO":"DESACTIVADO"),55,310,small);
   text(std::string("Pantalla completa: ")+(prefs.fullscreen?"ACTIVADA":"DESACTIVADA"),55,355,small);
   text("Resolucion de ventana: "+std::to_string(prefs.windowWidth)+" x "+std::to_string(prefs.windowHeight),55,400,small);
   text("Sesion detectada: "+sessionName,55,445,small);
   text("Configuracion: "+configPath,55,490,small,{145,158,180,255});
  } else if(page==Page::About) {
   text("Acerca de Joynexa Console",55,165,font);
   text("Version 0.2.0 - Shell Linux hibrida para PC y TV.",55,225,small);
   text("SDL2 + SDL2_ttf | Navegacion por teclado y mandos SDL.",55,265,small);
   text("Sesion detectada: "+sessionName,55,305,small);
  }
  text("ENTER / B / ESC: volver",55,h-80,small,{170,181,199,255});
 }
 void draw() {
  int w,h;SDL_GetRendererOutputSize(ren,&w,&h);
  SDL_SetRenderDrawColor(ren,12,16,26,255);SDL_RenderClear(ren);
  text("JOYNEXA",48,34,font,{105,184,255,255});
  text(prefs.tvMode?"CONSOLE  /  TV MODE":"CONSOLE  /  HYBRID GAMING ENVIRONMENT",50,73,small,{145,158,180,255});
  text("0.2.0",w-100,48,small,{145,158,180,255});
  if(page==Page::Home)drawHome(w,h);else drawPanel(h);
  rect({0,h-32,w,32},{21,27,40,255});
  text(status,20,h-26,small,{155,174,201,255});
  SDL_RenderPresent(ren);
 }
public:
 bool init() {
  loadPreferences();detectSession();
  if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_GAMECONTROLLER|SDL_INIT_EVENTS)!=0){std::cerr<<SDL_GetError()<<'\n';return false;}
  if(TTF_Init()!=0){std::cerr<<TTF_GetError()<<'\n';return false;}
  Uint32 flags=SDL_WINDOW_RESIZABLE;
  if(prefs.fullscreen)flags|=SDL_WINDOW_FULLSCREEN_DESKTOP;
  win=SDL_CreateWindow("Joynexa Console",SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,
   prefs.windowWidth,prefs.windowHeight,flags);
  if(!win){std::cerr<<SDL_GetError()<<'\n';return false;}
  ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC);
  if(!ren)ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_SOFTWARE);
  if(!ren){std::cerr<<SDL_GetError()<<'\n';return false;}
  font=openFont(std::max(20,25*prefs.uiScale/100));
  small=openFont(std::max(13,16*prefs.uiScale/100));
  if(!font||!small){std::cerr<<"No se encontro una fuente TTF. Instala fonts-dejavu-core.\n";return false;}
  for(int i=0;i<SDL_NumJoysticks();++i)if(SDL_IsGameController(i))
   if(auto*p=SDL_GameControllerOpen(i))pads.push_back(p);
  SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS,"1");
  return true;
 }
 int run() {
  while(running) {
   SDL_Event e;while(SDL_PollEvent(&e))event(e);
   draw();SDL_Delay(8);
  }
  savePreferences();
  return 0;
 }
 ~App() {
  for(auto*p:pads)SDL_GameControllerClose(p);
  if(font)TTF_CloseFont(font);if(small)TTF_CloseFont(small);
  if(ren)SDL_DestroyRenderer(ren);if(win)SDL_DestroyWindow(win);
  TTF_Quit();SDL_Quit();
 }
};
}
int main(){App app;if(!app.init())return 1;return app.run();}
