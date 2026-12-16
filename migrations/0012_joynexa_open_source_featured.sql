-- Joynexa: selección curada de juegos completos de código abierto.
-- Se conservan metadatos y enlaces oficiales; Joynexa no redistribuye binarios ni assets.
ALTER TABLE games ADD COLUMN source_url TEXT;
ALTER TABLE games ADD COLUMN license_id TEXT;
ALTER TABLE games ADD COLUMN project_homepage TEXT;

-- Retirar del catálogo público los minijuegos de la antigua colección genérica.
UPDATE games SET status='rejected' WHERE id LIKE 'ext-gh-%' AND status='approved';

INSERT OR IGNORE INTO games
 (id,slug,title,description,category,launch_url,thumbnail_url,developer_name,status,catalog_tier,
  delivery_mode,platform,download_url,price_cents,source_url,license_id,project_homepage)
VALUES
 ('oss-openttd','openttd','OpenTTD','Simulador de transporte y gestión a gran escala: diseña redes ferroviarias, rutas, puertos y aeropuertos, administra empresas y expande tu red en mapas enormes.','simulation','https://www.openttd.org/','', 'OpenTTD Team','approved','featured','download','multi','https://www.openttd.org/downloads/openttd-releases/latest',0,'https://github.com/OpenTTD/OpenTTD','GPL-2.0 (código; basesets con licencias propias)','https://www.openttd.org/'),
 ('oss-supertuxkart','supertuxkart','SuperTuxKart','Carreras de karts 3D con modo historia, circuitos originales, multijugador local y en línea, contrarreloj y desafíos.','racing','https://www.supertuxkart.net/','', 'SuperTuxKart Team','approved','featured','download','multi','https://www.supertuxkart.net/Download',0,'https://github.com/supertuxkart/stk-code','GPL-3.0 (código; assets con licencias propias)','https://www.supertuxkart.net/'),
 ('oss-luanti','luanti','Luanti','Plataforma voxel de mundo abierto: explora mundos, construye, juega experiencias creadas por la comunidad, instala mods y entra a servidores multijugador.','sandbox','https://www.luanti.org/','', 'Luanti Team','approved','featured','download','multi','https://www.luanti.org/downloads/',0,'https://github.com/luanti-org/luanti','LGPL-2.1+ (motor; juegos y mods con licencias propias)','https://www.luanti.org/'),
 ('oss-thrive','thrive','Thrive','Simulación de evolución: comienza como un organismo microscópico, adapta tu especie y avanza hacia formas de vida más complejas en un ecosistema simulado. Proyecto en desarrollo activo.','simulation','https://www.revolutionarygamesstudio.com/','', 'Revolutionary Games Studio','approved','featured','download','multi','https://www.revolutionarygamesstudio.com/releases/',0,'https://github.com/Revolutionary-Games/Thrive','GPL-3.0 (código) · CC BY-SA 3.0 (assets)','https://www.revolutionarygamesstudio.com/');