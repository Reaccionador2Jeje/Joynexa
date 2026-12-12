-- Joynexa Play: original mini-games created for the platform.
-- These games are served from Joynexa itself; no third-party game code is mirrored.
INSERT OR IGNORE INTO games
 (id,slug,title,description,category,launch_url,developer_name,status,embed_url,embed_enabled,catalog_tier)
VALUES
 ('jx-mini-snake','joynexa-snake','Joynexa Snake','El clásico juego de la serpiente, con controles táctiles y teclado.','arcade','/games/arcade/index.html?game=snake','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=snake',1,'featured'),
 ('jx-mini-memory','joynexa-memory','Memory Match','Encuentra las ocho parejas y entrena tu memoria.','puzzle','/games/arcade/index.html?game=memory','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=memory',1,'classic'),
 ('jx-mini-ttt','joynexa-tres-en-raya','Tres en raya','Duelo local para dos jugadores en un tablero clásico.','strategy','/games/arcade/index.html?game=ttt','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=ttt',1,'classic'),
 ('jx-mini-2048','joynexa-2048','Joynexa 2048','Combina fichas iguales y alcanza la mayor puntuación posible.','puzzle','/games/arcade/index.html?game=numbers','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=numbers',1,'featured'),
 ('jx-mini-simon','joynexa-simon','Simon Colors','Memoriza secuencias de colores cada vez más largas.','arcade','/games/arcade/index.html?game=simon','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=simon',1,'classic'),
 ('jx-mini-tap','joynexa-tap-challenge','Tap Challenge','Consigue tantos clics como puedas durante diez segundos.','arcade','/games/arcade/index.html?game=tap','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=tap',1,'classic'),
 ('jx-mini-color','joynexa-color-match','Color Match','Pon a prueba tu atención identificando coincidencias de color.','puzzle','/games/arcade/index.html?game=color','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=color',1,'classic'),
 ('jx-mini-guess','joynexa-number-guess','Number Guess','Descubre el número secreto con pistas de mayor o menor.','puzzle','/games/arcade/index.html?game=guess','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=guess',1,'classic'),
 ('jx-mini-pong','joynexa-pong','Joynexa Pong','Enfréntate a la computadora en este clásico de paletas.','arcade','/games/arcade/index.html?game=pong','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=pong',1,'featured'),
 ('jx-mini-breakout','joynexa-breakout','Joynexa Breakout','Rompe todos los bloques y mantén la pelota en juego.','arcade','/games/arcade/index.html?game=breakout','AtDev · Joynexa Originals','approved','/games/arcade/index.html?game=breakout',1,'classic');
