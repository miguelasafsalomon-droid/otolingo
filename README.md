# Otolingo — curso de otomí con audio en cada tarjeta

Proyecto en **PHP + MySQL** (listo para XAMPP). Une lo mejor de tus tres proyectos:

| De dónde | Qué se tomó |
|---|---|
| `Duolingo_otomi` (base de datos) | Estructura `curso → unidad → ejercicio → respuesta_usuario → progreso`, usuarios y vocabulario de animales/saludos |
| `duolingo` | Tarjetas con imagen que suenan al tocarlas, grabaciones reales (Roxa, Naranxa, Boxo), colores, cultura de San Nicolás Peralta, juegos |
| `holaaaaaa` | Ruta de lecciones bloqueadas/abiertas, vidas, racha diaria, XP, perfil con foto, memorama y sopa de letras, mascota capibara |

## Cómo instalarlo (XAMPP)
1. Copia la carpeta `otolingo` a `C:\xampp\htdocs\`.
2. Enciende **Apache** y **MySQL**.
3. En phpMyAdmin → *Importar* → elige `database/otolingo.sql` (crea la base `otolingo`).
4. Si tu MySQL tiene contraseña, edita `config/db.php`.
5. Abre `http://localhost/otolingo/`.

## Qué incluye
- **31 tarjetas** (palabras) en 5 unidades y **14 lecciones** con **182 ejercicios**. **Cada tarjeta tiene su audio** (`assets/audio/`).
- Cada lección empieza con las tarjetas nuevas (tócalas para escucharlas) y luego 5 tipos de ejercicio: elegir, escuchar, unir parejas, escribir y dictado. Al comprobar, siempre se reproduce el audio de la respuesta correcta.
- Teclado con **ä ë ï ö ü ñ '** para escribir en otomí; acepta las variantes registradas y perdona acentos faltantes.
- 5 vidas, racha diaria, XP, 9 logros, perfil con foto, y 3 juegos con audio (memorama, escucha y elige, sopa de letras) con ranking.
- Seguridad: contraseñas con `password_hash`, consultas preparadas, sesión con cookie HttpOnly, las respuestas se **validan en el servidor**, subida de foto verificada.

## ⚠️ Sobre el audio (importante)
- **3 palabras** usan tus **grabaciones reales** (Roxa, Naranxa, Boxo).
- Las demás tienen una **voz sintética en español como audio provisional**: sirve para probar que todo suena, pero **no es pronunciación otomí real**.
- Para ponerle la voz correcta a una palabra: graba el audio (mp3) y guárdalo con el mismo nombre en `assets/audio/<slug>.mp3` (por ejemplo `mixtu.mp3`). No hay que tocar código. El campo `audio_tipo` y el aviso de la lección te recuerdan cuáles faltan.

## ⚠️ Vocabulario por confirmar
Solo usé palabras que ya estaban en tus archivos; **no inventé ninguna**. Pero tus proyectos escriben distinto algunas palabras, así que elegí una forma principal y dejé las otras como variantes aceptadas al escribir. Conviene que un hablante o tu docente confirme cuál es la correcta:

| Español | Forma usada | Otras formas | Dónde aparece |
|---|---|---|---|
| Naranja | **Naranxa** | Naraxa | En unidad1.html aparecía como Naraxa |
| Rojo | **Theni** | Teni |  |
| Azul | **K'angi** | Kangi |  |
| Verde | **Paxi** | K'apaxi, Kanga | CONFLICTO: Paxi (juego.html), K'apaxi (unidad1.html), Kanga (juegoss.html) |
| Blanco | **T'axi** | Tho | CONFLICTO: T'axi (juego.html) vs Tho (juegoss.html) |
| Negro | **Bot'i** | Boti |  |
| Amarillo | **K'axti** | Kaxti |  |
| Morado | **Kjuföi** | Kjufoi |  |
| Pinto | **Bindo** | — | En juego.html se muestra como color beige/pinto |
| Gato | **Mixtu** | Mixu | Mixu (duo_otomi.sql) / Mixtu (unidad_animales.html) |
| Perro | **F'yo** | Yo, Fyo | F'yo (memorama) / Yo (consonantes.html) |
| Burro | **Juiji** | Juji | Juji (duo_otomi.sql) / Juiji (unidad_animales.html) |
| Pato | **Badu** | — | En duo_otomi.sql Badu es 'el que pone huevos'; en unidad_animales.html es Pato |
| Agua | **Deje** | Dehe | Deje (memorama) / Dehe (vocales.html) |
| Sol | **Jädi** | Jadi |  |
| Luna | **Zänä** | Zana |  |
| Noche | **T'ot'i** | Toti |  |
| Casa | **Nguu** | Ngu | Nguu (memorama) / Ngu (consonantes.html) |
| Mano | **Y'ë** | Ye |  |
| Uña | **Y'ofri** | Yofri |  |
| Maíz | **Dethä** | Detha |  |
| Buenos días | **Juari** | Humni ju me | Juari y 'Humni ju me' aparecen como 'buenos días' en duo_otomi.sql |

Todas las tarjetas están con `verificada = 0` en la base de datos; cámbialo a 1 cuando se confirmen.

## Agregar palabras o lecciones
1. Añade filas a `herramientas/vocabulario.csv` (una palabra por fila).
2. Define en `herramientas/construir.py` en qué lección va (lista `LECCIONES`).
3. Ejecuta `python3 herramientas/construir.py`. Regenera `database/otolingo.sql` y los audios faltantes (`pip install espeakng-loader` para los sintéticos). Reimporta el SQL.

## Lo que NO incluye (y por qué)
- **Abecedario/vocales/consonantes**: tus lecciones de letras eran del español y la tabla de letras otomíes de `holaaaaaa` no venía en el zip. 
- **Frases completas**: solo hay palabras sueltas confirmadas en tus archivos.
- No migré usuarios de los proyectos viejos (guardaban contraseñas en texto plano). Las cuentas nuevas se crean desde el registro.
- No usé las imágenes de la Pantera Rosa ni de Pocoyo que había en `duolingo/img` (personajes con derechos de autor); los colores se muestran con círculos de color y el pato con emoji.

## Estructura
```
otolingo/
├─ index.html, login.html, registro.html, aprender.html, leccion.html, perfil.html, cultura.html, juegos.html
├─ juegos/ (memorama, escucha, sopa)
├─ api/ (registro, login, ruta, leccion, completar_leccion, perfil, subir_foto, palabras, juego_guardar, ranking …)
├─ assets/ (css, js, img, audio)
├─ config/db.php · database/otolingo.sql · herramientas/ (CSV, constructor, voz)
└─ uploads/perfiles/ (fotos de usuarios)
```
