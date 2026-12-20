#include <SDL.h>
#include <SDL_ttf.h>
#include <algorithm>
#include <array>
#include <cstdlib>
#include <csignal>
#include <filesystem>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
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
 {"Biblioteca","Tus juegos y aplicaciones",{48,105,190,255}},
 {"Tienda","Descubre juegos autorizados",{112,75,177,255}},
 {"Ajustes","Pantalla, audio y controles",{36,132,112,255}},
 {"Terminal","Herramientas del sistema",{145,91,45,255}},
 {"Escritorio","Volver a tu entorno Linux",{67,91,116,255}}
}};
struct Preferences {
 bool fullscreen=false, tvMode=false;
 int uiScale=100, windowWidth=1280, windowHeight=720;
};
struct Game {
 std::string name, executable, arguments;
};
enum class Page { Home, Library, AddGame, Store, Settings, About };
class App {
 SDL_Window* win=nullptr;
 SDL_Renderer* ren=nullptr;
 TTF_Font* font=nullptr;
 TTF_Font* small=nullptr;
 std::vector<SDL_GameController*> pads;
 std::vector<Game> games;
 int selected=0, librarySelected=0, formField=0;
 bool running=true, adding=false;
 Preferences prefs;
 Page page=Page::Home;
 std::string status="Joynexa Console 0.3.0";
 std::string configPath, dataPath, sessionName="desconocida";
 std::string formName, formExecutable, formArguments;

 std::string configFile() {
  const char* xdg=std::getenv("XDG_CONFIG_HOME");
  const char* home=std::getenv("HOME");
  fs::path base=xdg&&*xdg?fs::path(xdg):(home&&*home?fs::path(home)/".config":fs::temp_directory_path());
  return (base/"joynexa"/"console.conf").string();
 }
 fs::path dataDirectory() {
  const char* xdg=std::getenv("XDG_DATA_HOME");
  const char* home=std::getenv("HOME");
  fs::path base=xdg&&*xdg?fs::path(xdg):(home&&*home?fs::path(home)/".local"/"share":fs::temp_directory_path());
  return base/"joynexa";
 }
 void loadPreferences() {
  configPath=configFile();
  std::ifstream in(configPath);
  std::string key; int value;
  while(in>>key>>value) {
   if(key=="fullscreen")prefs.fullscreen=value!=0;
   else if(key=="tv_mode")prefs.tvMode=value!=0;
   else if(key=="ui_scale")prefs.uiScale=std::clamp(value,80,130);
   else if(key=="window_width")prefs.windowWidth=std::clamp(value,800,3840);
   else if(key=="window_height")prefs.windowHeight=std::clamp(value,450,2160);
  }
  if(const char* tv=std::getenv("JOYNEXA_TV_MODE");tv&&std::string(tv)=="1")prefs.tvMode=true;
 }
 void savePreferences() {
  try {
   fs::path p(configPath);fs::create_directories(p.parent_path());
   fs::path tmp=p;tmp+=".tmp";
   std::ofstream out(tmp,std::ios::trunc);
   if(!out){status="No se pudieron guardar los ajustes";return;}
   out<<"fullscreen "<<(prefs.fullscreen?1:0)<<"\n"
      <<"tv_mode "<<(prefs.tvMode?1:0)<<"\n"
      <<"ui_scale "<<prefs.uiScale<<"\n"
      <<"window_width "<<prefs.windowWidth<<"\n"
      <<"window_height "<<prefs.windowHeight<<"\n";
   out.close();if(!out){status="Error escribiendo ajustes";return;}
   fs::rename(tmp,p);status="Ajustes guardados";
  } catch(const std::exception& e){status=std::string("Error guardando ajustes: ")+e.what();}
 }
 void loadLibrary() {
  try {
   fs::create_directories(dataDirectory());
   dataPath=(dataDirectory()/"library.db").string();
   std::ifstream in(dataPath);
   Game g;
   while(in>>std::quoted(g.name)>>std::quoted(g.executable)>>std::quoted(g.arguments)) {
    if(!g.name.empty()&&!g.executable.empty())games.push_back(g);
   }
   status="Biblioteca cargada: "+std::to_string(games.size())+" entradas";
  } catch(const std::exception& e){status=std::string("No se pudo cargar biblioteca: ")+e.what();}
 }
 bool saveLibrary() {
  try {
   fs::create_directories(dataDirectory());
   fs::path p(dataPath),tmp=p;tmp+=".tmp";
   std::ofstream out(tmp,std::ios::trunc);
   if(!out){status="No se pudo escribir la biblioteca";return false;}
   for(const auto& g:games)
    out<<std::quoted(g.name)<<' '<<std::quoted(g.executable)<<' '<<std::quoted(g.arguments)<<'\n';
   out.close();if(!out){status="Error guardando biblioteca";return false;}
   fs::rename(tmp,p);return true;
  } catch(const std::exception& e){status=std::string("Error guardando biblioteca: ")+e.what();return false;}
 }
 void detectSession() {
  const char* d=std::getenv("XDG_CURRENT_DESKTOP");
  const char* s=std::getenv("XDG_SESSION_DESKTOP");
  if(d&&*d)sessionName=d;else if(s&&*s)sessionName=s;
  else if(std::getenv("WAYLAND_DISPLAY"))sessionName="Wayland";
  else if(std::getenv("DISPLAY"))sessionName="X11";
  else sessionName="sin sesión gráfica";
 }
 TTF_Font* openFont(int size) {
  const char* paths[]={"/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
   "/usr/share/fonts/truetype/liberation2/LiberationSans-Regular.ttf",
   "/usr/share/fonts/truetype/freefont/FreeSans.ttf"};
  for(auto p:paths)if(auto* f=TTF_OpenFont(p,size))return f;
  return nullptr;
 }
 void text(const std::string& s,int x,int y,TTF_Font* f,SDL_Color c={238,242,250,255}) {
  SDL_Surface* surf=TTF_RenderUTF8_Blended(f,s.c_str(),c);if(!surf)return;
  SDL_Texture* tex=SDL_CreateTextureFromSurface(ren,surf);
  if(tex){SDL_Rect r{x,y,surf->w,surf->h};SDL_RenderCopy(ren,tex,nullptr,&r);SDL_DestroyTexture(tex);}
  SDL_FreeSurface(surf);
 }
 void rect(SDL_Rect r,SDL_Color c){SDL_SetRenderDrawColor(ren,c.r,c.g,c.b,c.a);SDL_RenderFillRect(ren,&r);}
 void move(int d){if(page==Page::Home)selected=(selected+d+5)%5;else if(page==Page::Library&&!games.empty())librarySelected=(librarySelected+d+static_cast<int>(games.size()))%static_cast<int>(games.size());}
 void launchTerminal() {
#if defined(__linux__)
  const char* term=std::getenv("TERMINAL");
  const char* candidates[]={term,"x-terminal-emulator","xfce4-terminal","lxterminal","xterm"};
  for(auto c:candidates)if(c&&*c){pid_t p=fork();if(p==0){execlp(c,c,(char*)nullptr);_exit(127);}if(p>0){status=std::string("Solicitada apertura de ")+c;return;}}
  status="No se encontro terminal. Instala xterm o un emulador.";
#else
  status="Terminal no disponible.";
#endif
 }
 std::vector<std::string> splitArguments(const std::string& input) {
  std::vector<std::string> out;std::string token;char quote=0;bool escaped=false;
  for(char c:input) {
   if(escaped){token+=c;escaped=false;continue;}
   if(c=='\\'&&quote!='"'){escaped=true;continue;}
   if((c=='"'||c=='\'')&&(quote==0||quote==c)){quote=quote?0:c;continue;}
   if((c==' '||c=='\t')&&!quote){if(!token.empty()){out.push_back(token);token.clear();}}
   else token+=c;
  }
  if(escaped)token+='\\';if(!token.empty())out.push_back(token);
  return out;
 }
 void launchGame(const Game& g) {
#if defined(__linux__)
  fs::path exe(g.executable);
  if(!exe.is_absolute()){status="La ruta del ejecutable debe ser absoluta";return;}
  if(!fs::exists(exe)||!fs::is_regular_file(exe)||access(exe.c_str(),X_OK)!=0) {
   status="Ejecutable no encontrado o sin permiso de ejecucion";return;
  }
  auto args=splitArguments(g.arguments);
  pid_t pid=fork();
  if(pid==0) {
   std::vector<char*> argv;argv.push_back(const_cast<char*>(exe.c_str()));
   for(auto& a:args)argv.push_back(a.data());
   argv.push_back(nullptr);
   execv(exe.c_str(),argv.data());_exit(127);
  }
  if(pid<0)status="No se pudo iniciar el juego";
  else status="Iniciado: "+g.name;
#else
  status="Lanzamiento de juegos solo disponible en Linux.";
#endif
 }
 void beginAdd() {
  formName.clear();formExecutable.clear();formArguments.clear();formField=0;
  page=Page::AddGame;SDL_StartTextInput();
 }
 std::string& activeField(){return formField==0?formName:(formField==1?formExecutable:formArguments);}
 void addCharacter(const char* value){activeField()+=value;}
 void backspaceField(){auto& s=activeField();if(!s.empty())s.pop_back();}
 void commitGame() {
  if(formName.empty()||formExecutable.empty()){status="Nombre y ejecutable son obligatorios";return;}
  fs::path exe(formExecutable);
  if(!exe.is_absolute()||!fs::exists(exe)||!fs::is_regular_file(exe)) {
   status="Indica una ruta absoluta a un archivo existente";return;
  }
  games.push_back({formName,formExecutable,formArguments});
  if(saveLibrary()){librarySelected=static_cast<int>(games.size())-1;status="Juego agregado a la biblioteca";page=Page::Library;SDL_StopTextInput();}
  else games.pop_back();
 }
 void removeSelectedGame() {
  if(games.empty())return;
  std::string name=games[librarySelected].name;
  games.erase(games.begin()+librarySelected);
  librarySelected=games.empty()?0:std::min(librarySelected,static_cast<int>(games.size())-1);
  if(saveLibrary())status="Eliminado: "+name;
 }
 void activate() {
  if(page==Page::Home) {
   switch(selected){case 0:page=Page::Library;break;case 1:page=Page::Store;break;case 2:page=Page::Settings;break;case 3:launchTerminal();break;case 4:running=false;break;}
  } else if(page==Page::Library) {
   if(!games.empty())launchGame(games[librarySelected]);
  } else if(page==Page::AddGame) {
   if(formField<2)formField++;else commitGame();
  } else page=Page::Home;
 }
 void changeScale(int d){prefs.uiScale=std::clamp(prefs.uiScale+d,80,130);status="Escala: "+std::to_string(prefs.uiScale)+"% (reinicia para aplicar)";savePreferences();}
 void toggleFullscreen(){prefs.fullscreen=!prefs.fullscreen;SDL_SetWindowFullscreen(win,prefs.fullscreen?SDL_WINDOW_FULLSCREEN_DESKTOP:0);savePreferences();}
 void handleKey(const SDL_Event& e) {
  SDL_Keycode k=e.key.keysym.sym;
  if(page==Page::AddGame) {
   if(k==SDLK_ESCAPE){page=Page::Library;SDL_StopTextInput();return;}
   if(k==SDLK_TAB||k==SDLK_RETURN){if(formField<2)formField++;else commitGame();return;}
   if(k==SDLK_BACKSPACE){backspaceField();return;}
   return;
  }
  if(page==Page::Settings) {
   if(k==SDLK_LEFT||k==SDLK_MINUS)changeScale(-5);
   if(k==SDLK_RIGHT||k==SDLK_PLUS||k==SDLK_EQUALS)changeScale(5);
   if(k==SDLK_t){prefs.tvMode=!prefs.tvMode;savePreferences();}
   if(k==SDLK_f)toggleFullscreen();
   if(k==SDLK_s)savePreferences();
  }
  if(page==Page::Library) {
   if(k==SDLK_n){beginAdd();return;}
   if(k==SDLK_DELETE||k==SDLK_BACKSPACE){removeSelectedGame();return;}
   if(k==SDLK_UP){move(-1);return;}if(k==SDLK_DOWN){move(1);return;}
  }
  switch(k) {
   case SDLK_LEFT:case SDLK_UP:move(-1);break;
   case SDLK_RIGHT:case SDLK_DOWN:move(1);break;
   case SDLK_RETURN:case SDLK_SPACE:activate();break;
   case SDLK_ESCAPE:if(page!=Page::Home)page=Page::Home;else running=false;break;
   case SDLK_q:running=false;break;
   case SDLK_F11:toggleFullscreen();break;
   case SDLK_F1:page=Page::About;break;
   default:break;
  }
 }
 void event(const SDL_Event& e) {
  if(e.type==SDL_QUIT)running=false;
  if(e.type==SDL_KEYDOWN&&!e.key.repeat)handleKey(e);
  if(e.type==SDL_TEXTINPUT&&page==Page::AddGame)addCharacter(e.text.text);
  if(e.type==SDL_CONTROLLERBUTTONDOWN) {
   switch(e.cbutton.button) {
    case SDL_CONTROLLER_BUTTON_DPAD_UP:move(-1);break;
    case SDL_CONTROLLER_BUTTON_DPAD_DOWN:move(1);break;
    case SDL_CONTROLLER_BUTTON_DPAD_LEFT:if(page==Page::Settings)changeScale(-5);else if(page==Page::AddGame)formField=(formField+2)%3;break;
    case SDL_CONTROLLER_BUTTON_DPAD_RIGHT:if(page==Page::Settings)changeScale(5);else if(page==Page::AddGame)formField=(formField+1)%3;break;
    case SDL_CONTROLLER_BUTTON_A:activate();break;
    case SDL_CONTROLLER_BUTTON_B:if(page==Page::AddGame){page=Page::Library;SDL_StopTextInput();}else if(page!=Page::Home)page=Page::Home;else running=false;break;
    case SDL_CONTROLLER_BUTTON_X:if(page==Page::Library)beginAdd();break;
    case SDL_CONTROLLER_BUTTON_Y:if(page==Page::Library)removeSelectedGame();break;
    case SDL_CONTROLLER_BUTTON_START:page=Page::Home;break;
    default:break;
   }
  }
  if(e.type==SDL_CONTROLLERDEVICEADDED&&SDL_IsGameController(e.cdevice.which))
   if(auto* p=SDL_GameControllerOpen(e.cdevice.which)){pads.push_back(p);status="Mando conectado";}
  if(e.type==SDL_CONTROLLERDEVICEREMOVED) {
   for(auto it=pads.begin();it!=pads.end();) {
    if(SDL_JoystickInstanceID(SDL_GameControllerGetJoystick(*it))==e.cdevice.which){SDL_GameControllerClose(*it);it=pads.erase(it);}else ++it;
   }
   status="Mando desconectado";
  }
  if(e.type==SDL_WINDOWEVENT&&e.window.event==SDL_WINDOWEVENT_SIZE_CHANGED){prefs.windowWidth=e.window.data1;prefs.windowHeight=e.window.data2;}
 }
 void drawHome(int w,int h) {
  text("Tu espacio de juego",50,137,font);
  int gap=16,left=50,top=205,cw=std::max(150,(w-2*left-4*gap)/5),ch=std::min(270,h/2);
  for(int i=0;i<5;i++){SDL_Rect r{left+i*(cw+gap),top,cw,ch};if(i==selected)rect({r.x-4,r.y-4,r.w+8,r.h+8},{235,241,255,255});rect(r,ITEMS[i].color);text(ITEMS[i].title,r.x+14,r.y+25,font);text(ITEMS[i].detail,r.x+14,r.y+72,small);if(i==selected)text("SELECCIONADO",r.x+14,r.y+r.h-34,small);}
  text("Flechas / D-pad: navegar    ENTER / A: abrir    F11: pantalla completa    Q: salir",50,h-78,small,{170,181,199,255});
 }
 void drawLibrary(int h) {
  text("Biblioteca",55,145,font);
  text("N / X: agregar   ENTER / A: iniciar   DELETE / Y: quitar   ESC / B: volver",55,190,small,{170,181,199,255});
  if(games.empty()){text("Todavia no hay juegos. Pulsa N para registrar una aplicacion Linux.",55,260,small);return;}
  int y=245;
  int start=std::max(0,librarySelected-7);
  for(int row=0;row<8&&start+row<static_cast<int>(games.size());row++) {
   int idx=start+row;
   SDL_Rect r{48,y+row*48,static_cast<int>(std::min(1050,BASE_W-100)),40};
   if(idx==librarySelected)rect(r,{43,67,99,255});
   text(games[idx].name,65,r.y+8,small);
   text(games[idx].executable,360,r.y+8,small,{155,174,201,255});
  }
  text(std::to_string(games.size())+" entradas guardadas",55,h-90,small,{145,158,180,255});
 }
 void drawAddGame(int h) {
  text("Agregar a la biblioteca",55,145,font);
  text("Escribe los datos. TAB / ENTER cambia de campo; en el ultimo campo guarda.",55,190,small,{170,181,199,255});
  const std::string labels[]={"Nombre visible","Ruta absoluta del ejecutable","Argumentos (opcional)"};
  const std::string values[]={formName,formExecutable,formArguments};
  for(int i=0;i<3;i++){int y=255+i*105;text(labels[i],60,y,small);SDL_Rect r{55,y+28,1100,48};rect(r,i==formField?SDL_Color{47,71,105,255}:SDL_Color{29,38,55,255});text(values[i].empty()?"(vacío)":values[i],70,y+42,small);}
  text("Ejemplo de ejecutable: /usr/games/supertux2",55,h-100,small,{145,158,180,255});
 }
 void drawPanel(int h) {
  if(page==Page::Library)drawLibrary(h);
  else if(page==Page::AddGame)drawAddGame(h);
  else if(page==Page::Store){text("Joynexa Store",55,165,font);text("Catalogo en desarrollo. Solo se publicaran juegos con distribucion autorizada.",55,225,small,{190,200,218,255});}
  else if(page==Page::Settings){
   text("Ajustes",55,150,font);
   text("ESC / B: volver   |   F: pantalla completa   |   T: modo TV   |   S: guardar",55,205,small,{170,181,199,255});
   text("Escala de interfaz: "+std::to_string(prefs.uiScale)+"% (izquierda/derecha o +/-)",55,265,small);
   text(std::string("Modo TV: ")+(prefs.tvMode?"ACTIVADO":"DESACTIVADO"),55,310,small);
   text(std::string("Pantalla completa: ")+(prefs.fullscreen?"ACTIVADA":"DESACTIVADA"),55,355,small);
   text("Resolucion: "+std::to_string(prefs.windowWidth)+" x "+std::to_string(prefs.windowHeight),55,400,small);
   text("Sesion: "+sessionName,55,445,small);text("Ajustes: "+configPath,55,490,small,{145,158,180,255});
  } else if(page==Page::About){
   text("Acerca de Joynexa Console",55,165,font);text("Version 0.3.0 - Biblioteca local y lanzador de aplicaciones.",55,225,small);text("SDL2 + SDL2_ttf | Datos locales por usuario.",55,265,small);
  }
  if(page!=Page::AddGame)text("ENTER / B / ESC: volver",55,h-80,small,{170,181,199,255});
 }
 void draw() {
  int w,h;SDL_GetRendererOutputSize(ren,&w,&h);SDL_SetRenderDrawColor(ren,12,16,26,255);SDL_RenderClear(ren);
  text("JOYNEXA",48,34,font,{105,184,255,255});
  text(prefs.tvMode?"CONSOLE / TV MODE":"CONSOLE / HYBRID GAMING ENVIRONMENT",50,73,small,{145,158,180,255});
  text("0.3.0",w-100,48,small,{145,158,180,255});
  if(page==Page::Home)drawHome(w,h);else drawPanel(h);
  rect({0,h-32,w,32},{21,27,40,255});text(status,20,h-26,small,{155,174,201,255});SDL_RenderPresent(ren);
 }
public:
 bool init() {
  loadPreferences();detectSession();
#if defined(__linux__)
  std::signal(SIGCHLD,SIG_IGN);
#endif
  if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_GAMECONTROLLER|SDL_INIT_EVENTS)!=0){std::cerr<<SDL_GetError()<<'\n';return false;}
  if(TTF_Init()!=0){std::cerr<<TTF_GetError()<<'\n';return false;}
  win=SDL_CreateWindow("Joynexa Console",SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,prefs.windowWidth,prefs.windowHeight,SDL_WINDOW_RESIZABLE|(prefs.fullscreen?SDL_WINDOW_FULLSCREEN_DESKTOP:0));
  if(!win){std::cerr<<SDL_GetError()<<'\n';return false;}
  ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_ACCELERATED|SDL_RENDERER_PRESENTVSYNC);if(!ren)ren=SDL_CreateRenderer(win,-1,SDL_RENDERER_SOFTWARE);
  if(!ren){std::cerr<<SDL_GetError()<<'\n';return false;}
  font=openFont(std::max(20,25*prefs.uiScale/100));small=openFont(std::max(13,16*prefs.uiScale/100));
  if(!font||!small){std::cerr<<"Instala fonts-dejavu-core.\n";return false;}
  for(int i=0;i<SDL_NumJoysticks();i++)if(SDL_IsGameController(i))if(auto*p=SDL_GameControllerOpen(i))pads.push_back(p);
  SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS,"1");
  loadLibrary();return true;
 }
 int run(){while(running){SDL_Event e;while(SDL_PollEvent(&e))event(e);draw();SDL_Delay(8);}savePreferences();return 0;}
 ~App(){SDL_StopTextInput();for(auto*p:pads)SDL_GameControllerClose(p);if(font)TTF_CloseFont(font);if(small)TTF_CloseFont(small);if(ren)SDL_DestroyRenderer(ren);if(win)SDL_DestroyWindow(win);TTF_Quit();SDL_Quit();}
};
}
int main(){App app;if(!app.init())return 1;return app.run();}
