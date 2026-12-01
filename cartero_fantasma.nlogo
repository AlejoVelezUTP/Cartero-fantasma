;; =====================================================
;;  EL CARTERO FANTASMA  -  Villa Olvido
;;  Proyecto Unidad III - NetLogo - UTP
;; =====================================================

globals [
  nivel vidas puntaje recuerdos estado mensaje
  bolsa pendientes entregadas capacidad
  retardo invulnerable
  ritmo-perros ritmo-gente ritmo-jefe
  radio-persecucion prob-persecucion
  limite-tiempo tiempo-restante ultimo-timer
  vision mult-tiempo extra-ritmo
  repetir? final-creada?
  jugador inicio-x inicio-y
  c-calle c-acera c-bloque
]

breed [ casas casa ]
breed [ arboles arbol ]
breed [ torres torre ]
breed [ cartas carta ]
breed [ perros perro ]
breed [ gente persona ]
breed [ olvidos olvido ]
breed [ carteros cartero ]
breed [ destellos destello ]
breed [ gotas gota ]

patches-own [ terreno color-base parque? ]
casas-own [ numero recibida? ]
cartas-own [ casa-num ]
destellos-own [ vida ]

;; -----------------------------------------------------
;;  INICIO
;; -----------------------------------------------------

to setup
  clear-all
  set estado "intro"
  set nivel 1
  set puntaje 0
  set recuerdos 0
  set repetir? false
  set final-creada? false
  set bolsa []
  set jugador nobody
  set inicio-x -3
  set inicio-y -10
  set mensaje "Bienvenido a Villa Olvido."
  ajustar-dificultad
  reset-ticks
  mostrar-portada
  cargar-nivel
end

to ajustar-dificultad
  if dificultad = "Fácil"   [ set vidas 6  set mult-tiempo 1.3  set extra-ritmo 1 ]
  if dificultad = "Normal"  [ set vidas 4  set mult-tiempo 1.0  set extra-ritmo 0 ]
  if dificultad = "Difícil" [ set vidas 3  set mult-tiempo 0.8  set extra-ritmo -1 ]
end

to saltar-nivel
  if estado != "jugando" [ stop ]
  if nivel < 5 [
    set nivel nivel + 1
    set repetir? true
    cargar-nivel
  ]
end

to ayuda
  user-message (word
    "CÓMO JUGAR\n\n"
    "1. Presiona 'Iniciar' y luego 'Jugar'. Haz clic sobre el mundo para activar el teclado.\n"
    "2. Muévete con W (arriba), A (izquierda), S (abajo) y D (derecha), o con los botones.\n"
    "3. Camina sobre una carta para recogerla. Cada carta lleva el número de una casa.\n"
    "4. Acércate a esa casa y la carta se entrega sola: la casa se ilumina.\n"
    "5. Evita perros, multitud y al Olvido: te quitan una vida.\n"
    "6. Los charcos marrones y azules te frenan.\n"
    "7. Entrega todas las cartas antes de que se acabe el tiempo."
  )
end

;; -----------------------------------------------------
;;  HISTORIA
;; -----------------------------------------------------

to mostrar-portada
  user-message (word
    "EL CARTERO FANTASMA\n"
    "Una historia de Villa Olvido\n\n"
    "Hace muchos años, el cartero de Villa Olvido murió bajo la lluvia sin entregar\n"
    "la última carta de su bolsa. Desde esa noche el pueblo empezó a perder la memoria:\n"
    "cada carta sin entregar es un recuerdo que se apaga.\n\n"
    "Esta noche el cartero despierta convertido en fantasma.\n"
    "Su misión: devolverle a cada casa lo que olvidó."
  )
end

to mostrar-intro-nivel
  if nivel = 1 [
    user-message (word
      "NIVEL 1: EL BARRIO DORMIDO\n\n"
      "Las casas duermen y las calles están en silencio.\n"
      "Recoge las cartas y llévalas a la casa con el mismo número.\n"
      "Cuidado: los perros guardianes ladran a los fantasmas.\n\n"
      "Meta: entregar " pendientes " cartas."
    )
  ]
  if nivel = 2 [
    user-message (word
      "NIVEL 2: LA NOCHE DE LLUVIA\n\n"
      "La lluvia convierte las calles en lodo. Aunque eres un fantasma,\n"
      "los recuerdos mojados pesan: los charcos te frenan.\n"
      "Los perros ahora te olfatean de cerca.\n\n"
      "Meta: entregar " pendientes " cartas."
    )
  ]
  if nivel = 3 [
    user-message (word
      "NIVEL 3: LA NIEBLA\n\n"
      "Una niebla espesa baja del cerro. Solo ves lo que alumbra tu farol.\n"
      "Las cartas y los perros aparecen de repente.\n"
      "Tu farol te susurra la dirección de la carta más cercana.\n\n"
      "Meta: entregar " pendientes " cartas."
    )
  ]
  if nivel = 4 [
    user-message (word
      "NIVEL 4: EL MERCADO\n\n"
      "En la plaza aún camina gente que no recuerda adónde iba.\n"
      "No puedes atravesarlos: rodéalos. Y el reloj de la torre corre más rápido.\n\n"
      "Meta: entregar " pendientes " cartas a tiempo."
    )
  ]
  if nivel = 5 [
    user-message (word
      "NIVEL 5: LA TORRE DEL RELOJ\n\n"
      "El Olvido, la sombra que borra memorias, custodia la torre.\n"
      "Si te toca, te quita una carta de la bolsa.\n"
      "Entrega " pendientes " cartas. Entonces aparecerá la CARTA DORADA:\n"
      "llévala a la Torre del Reloj antes de que sea tarde."
    )
  ]
end

to mostrar-fin-nivel
  if nivel = 1 [
    user-message "Las ventanas se encienden. Doña Rosa recuerda el nombre de su hijo.\nPero el cielo se oscurece: empieza a llover..."
  ]
  if nivel = 2 [
    user-message "La lluvia se calma, pero una niebla densa cubre el pueblo.\nAlgo antiguo se acerca..."
  ]
  if nivel = 3 [
    user-message "La niebla se abre y oyes voces lejanas: el mercado nocturno.\nAllí queda la gente que más olvidó."
  ]
  if nivel = 4 [
    user-message "El reloj de la torre suena trece veces.\nEl Olvido despierta y te espera en la plaza central."
  ]
end

;; -----------------------------------------------------
;;  CARGA DE NIVELES
;; -----------------------------------------------------

to cargar-nivel
  clear-turtles
  clear-patches
  clear-drawing
  set bolsa []
  set entregadas 0
  set retardo 0
  set invulnerable 0
  set final-creada? false
  configurar-nivel
  trazar-mapa
  if nivel = 2 [ crear-lodo 40 ]
  pintar-mundo
  poblar-nivel
  crear-jugador
  ifelse repetir?
  [ set repetir? false ]
  [ mostrar-intro-nivel ]
  set tiempo-restante limite-tiempo * mult-tiempo
  set mensaje (word "Nivel " nivel ": entrega " pendientes " cartas. Cada carta indica su casa.")
  set estado "jugando"
  set ultimo-timer timer
  if vision < 50 [ aplicar-vision ]
end

to configurar-nivel
  set vision 99
  set radio-persecucion 0
  set prob-persecucion 0
  set ritmo-gente 3
  set ritmo-jefe 4
  if nivel = 1 [
    set pendientes 4  set capacidad 3  set limite-tiempo 150  set ritmo-perros 5
    set c-calle (list 58 64 92)  set c-acera (list 86 92 124)  set c-bloque (list 26 34 48)
  ]
  if nivel = 2 [
    set pendientes 5  set capacidad 3  set limite-tiempo 180  set ritmo-perros 5
    set radio-persecucion 3  set prob-persecucion 30
    set c-calle (list 50 62 78)  set c-acera (list 74 88 108)  set c-bloque (list 24 36 42)
  ]
  if nivel = 3 [
    set pendientes 5  set capacidad 3  set limite-tiempo 200  set ritmo-perros 5
    set radio-persecucion 4  set prob-persecucion 40  set vision 7
    set c-calle (list 66 60 90)  set c-acera (list 98 90 126)  set c-bloque (list 32 28 46)
  ]
  if nivel = 4 [
    set pendientes 6  set capacidad 3  set limite-tiempo 160  set ritmo-perros 5
    set radio-persecucion 4  set prob-persecucion 35  set ritmo-gente 3
    set c-calle (list 92 72 62)  set c-acera (list 124 100 84)  set c-bloque (list 46 32 30)
  ]
  if nivel = 5 [
    set pendientes 3  set capacidad 4  set limite-tiempo 240  set ritmo-perros 5
    set radio-persecucion 5  set prob-persecucion 45  set vision 10
    set c-calle (list 56 40 66)  set c-acera (list 88 62 100)  set c-bloque (list 32 20 40)
  ]
  set ritmo-perros max (list 2 (ritmo-perros + extra-ritmo))
  set ritmo-jefe max (list 2 (ritmo-jefe + extra-ritmo))
end

to-report plano-nivel
  if nivel = 1 [ report [ "CCPCC" "CPCPC" "CCPCC" ] ]
  if nivel = 2 [ report [ "CPCPC" "CCOCC" "CPCPC" ] ]
  if nivel = 3 [ report [ "CPCPC" "PCPCP" "CPCPC" ] ]
  if nivel = 4 [ report [ "CCCCC" "OOOOO" "CCCCC" ] ]
  report [ "CPCPC" "PCRCP" "CPCPC" ]
end

to trazar-mapa
  ask patches [
    set terreno "calle"
    set parque? false
  ]
  ask patches with [ pxcor = min-pxcor or pxcor = max-pxcor or pycor = min-pycor or pycor = max-pycor ] [
    set terreno "obstaculo"
  ]
  let plano plano-nivel
  foreach [ 0 1 2 ] [ r ->
    foreach [ 0 1 2 3 4 ] [ c ->
      let tipo item c (item r plano)
      let x0 (-14 + 6 * c)
      let y0 (4 - 6 * r)
      if tipo = "C" or tipo = "P" or tipo = "R" [
        ask patches with [ pxcor >= x0 and pxcor <= x0 + 3 and pycor >= y0 and pycor <= y0 + 3 ] [
          set terreno "obstaculo"
        ]
      ]
      if tipo = "O" [
        ask patches with [ pxcor >= x0 and pxcor <= x0 + 3 and pycor >= y0 and pycor <= y0 + 3 ] [
          set terreno "plaza"
        ]
      ]
      if tipo = "C" [
        create-casas 1 [
          set shape "casa"
          set size 3.8
          set color (list (150 + random 90) (130 + random 90) (110 + random 90))
          set recibida? false
          set numero 0
          setxy (x0 + 1.5) (y0 + 1.5)
        ]
      ]
      if tipo = "P" [
        ask patches with [ pxcor >= x0 and pxcor <= x0 + 3 and pycor >= y0 and pycor <= y0 + 3 ] [
          set parque? true
        ]
        create-arboles 4 [
          set shape "arbol"
          set size 1.8 + random-float 0.8
          setxy (x0 + random-float 3) (y0 + random-float 3)
        ]
      ]
      if tipo = "R" [
        create-torres 1 [
          set shape "torre"
          set size 4.6
          set color (list 200 190 170)
          setxy (x0 + 1.5) (y0 + 1.5)
        ]
      ]
    ]
  ]
end

to crear-lodo [ n ]
  ask n-of n patches with [ terreno = "calle" and distancexy inicio-x inicio-y > 4 ] [
    set terreno "lodo"
  ]
  ask patches with [ terreno = "plaza" and random 100 < 45 ] [
    set terreno "lodo"
  ]
end

to-report con-ruido [ base amp ]
  report map [ v -> max (list 0 (min (list 255 (v + random (2 * amp + 1) - amp)))) ] base
end

to pintar-mundo
  ask patches [
    let col c-calle
    if terreno = "calle" and any? neighbors4 with [ terreno = "obstaculo" ] [ set col c-acera ]
    if terreno = "plaza" [
      ifelse ((pxcor + pycor) mod 2) = 0
      [ set col c-acera ]
      [ set col map [ v -> v - 10 ] c-acera ]
    ]
    if terreno = "lodo" [
      ifelse random 2 = 0
      [ set col (list 96 70 46) ]
      [ set col (list 62 82 112) ]
    ]
    if terreno = "obstaculo" [
      ifelse parque?
      [ set col (list 30 70 50) ]
      [ set col c-bloque ]
    ]
    if pxcor = min-pxcor or pxcor = max-pxcor or pycor = min-pycor or pycor = max-pycor [
      set col (list 12 14 20)
    ]
    set color-base con-ruido col 3
    set pcolor color-base
  ]
end

;; -----------------------------------------------------
;;  POBLAR EL NIVEL
;; -----------------------------------------------------

to poblar-nivel
  numerar-casas
  repartir-cartas
  if nivel = 1 [ crear-perros 2 ]
  if nivel = 2 [ crear-perros 3  crear-lluvia 45 ]
  if nivel = 3 [ crear-perros 3 ]
  if nivel = 4 [ crear-perros 2  crear-gente 14 ]
  if nivel = 5 [ crear-perros 2  crear-lluvia 70  crear-jefe ]
  if dificultad = "Difícil" [ crear-perros 1 ]
end

to numerar-casas
  let n 1
  ask casas [
    set numero n
    set n n + 1
  ]
end

to repartir-cartas
  let elegidas n-of pendientes casas
  ask elegidas [
    set label numero
    set label-color yellow
  ]
  foreach sort elegidas [ c -> crear-carta ([numero] of c) ]
end

to crear-carta [ num ]
  let dmin ifelse-value (num = 0) [ 14 ] [ 6 ]
  create-cartas 1 [
    set casa-num num
    set color white
    ifelse num = 0
    [ set shape "carta-dorada"  set size 1.9  set label "TORRE" ]
    [ set shape "carta"  set size 1.4  set label (word "#" num) ]
    set label-color white
    move-to one-of patches with [
      (terreno = "calle" or terreno = "plaza")
      and distancexy inicio-x inicio-y > dmin
      and not any? cartas-here
    ]
  ]
end

to crear-perros [ n ]
  create-perros n [
    set shape "perro"
    set size 1.7
    set color white
    move-to one-of patches with [
      (terreno = "calle" or terreno = "plaza")
      and distancexy inicio-x inicio-y > 9
      and not any? perros-here
    ]
    set heading one-of [ 0 90 180 270 ]
  ]
end

to crear-gente [ n ]
  create-gente n [
    set shape "persona"
    set size 1.4
    set color (list (110 + random 120) (110 + random 120) (110 + random 120))
    move-to one-of patches with [
      (terreno = "calle" or terreno = "plaza")
      and distancexy inicio-x inicio-y > 5
      and not any? gente-here
    ]
    set heading one-of [ 0 90 180 270 ]
  ]
end

to crear-jefe
  create-olvidos 1 [
    set shape "olvido"
    set size 2.6
    set color white
    move-to one-of patches with [
      (terreno = "calle" or terreno = "plaza")
      and distancexy inicio-x inicio-y > 16
    ]
    set heading one-of [ 0 90 180 270 ]
  ]
end

to crear-lluvia [ n ]
  create-gotas n [
    set shape "gota"
    set size 0.9
    set color white
    setxy random-xcor random-ycor
  ]
end

to crear-jugador
  create-carteros 1 [
    set shape "cartero"
    set size 1.5
    set color white
    setxy inicio-x inicio-y
    set jugador self
  ]
end

;; -----------------------------------------------------
;;  CICLO PRINCIPAL
;; -----------------------------------------------------

to go
  if estado != "jugando" [ stop ]
  actualizar-tiempo
  if estado != "jugando" [ stop ]
  if invulnerable > 0 [ set invulnerable invulnerable - 1 ]
  if retardo > 0 [ set retardo retardo - 1 ]
  ask jugador [ set hidden? (invulnerable > 0 and (invulnerable mod 4) < 2) ]
  if (ticks mod ritmo-perros) = 0 [ mover-perros ]
  if nivel = 4 and (ticks mod ritmo-gente) = 0 [ mover-gente ]
  if nivel = 5 and (ticks mod ritmo-jefe) = 0 [ mover-jefe ]
  mover-lluvia
  animar-destellos
  revisar-colisiones
  revisar-nivel
  if estado = "jugando" [
    if (nivel = 3 or nivel = 5) and (ticks mod 15) = 0 [ actualizar-pista ]
    if vision < 50 [ aplicar-vision ]
  ]
  tick
  wait 0.05
end

to actualizar-tiempo
  let dt min (list 0.5 (timer - ultimo-timer))
  set ultimo-timer timer
  set tiempo-restante tiempo-restante - dt
  if tiempo-restante <= 0 [
    set tiempo-restante 0
    tiempo-agotado
  ]
end

to tiempo-agotado
  set vidas vidas - 1
  ifelse vidas <= 0
  [ perder "Se acabó el tiempo y la noche terminó. El pueblo siguió olvidando." ]
  [
    user-message "¡Se acabó el tiempo! Pierdes una vida.\nLa noche vuelve a empezar este nivel."
    set repetir? true
    cargar-nivel
  ]
end

;; -----------------------------------------------------
;;  MOVIMIENTO DEL JUGADOR
;; -----------------------------------------------------

to mover [ mx my ]
  if estado != "jugando" [ stop ]
  if retardo > 0 [ stop ]
  let objetivo-p [ patch-at mx my ] of jugador
  if objetivo-p = nobody [ stop ]
  if [ terreno ] of objetivo-p = "obstaculo" [ stop ]
  if any? gente-on objetivo-p [ stop ]
  ask jugador [ move-to objetivo-p ]
  if [ terreno ] of objetivo-p = "lodo" [
    set retardo 3
    set mensaje "El lodo te frena..."
  ]
  recoger-cartas
  verificar-entregas
  revisar-colisiones
  if estado = "jugando" and vision < 50 [ aplicar-vision ]
end

to recoger-cartas
  if estado != "jugando" [ stop ]
  let c one-of cartas with [ distance jugador < 0.6 ]
  if c != nobody [
    ifelse length bolsa < capacidad
    [
      let n [ casa-num ] of c
      set bolsa lput n bolsa
      ask c [ die ]
      set puntaje puntaje + 20
      ifelse n = 0
      [ set mensaje "¡Tienes la carta dorada! Llévala a la Torre del Reloj." ]
      [ set mensaje (word "Recogiste la carta #" n ". Busca la casa con ese número.") ]
    ]
    [ set mensaje "Tu bolsa está llena. Entrega alguna carta primero." ]
  ]
end

to verificar-entregas
  if estado != "jugando" [ stop ]
  ask casas with [ not recibida? and member? numero bolsa and distance jugador <= 3.6 ] [
    set recibida? true
    set shape "casa-luz"
    set label ""
    set bolsa remove numero bolsa
    set entregadas entregadas + 1
    set recuerdos recuerdos + 1
    set puntaje puntaje + 100
    set mensaje frase-recuerdo numero
    hatch-destellos 8 [
      set shape "estrella"
      set size 0.9
      set color yellow
      set label ""
      set vida 14
      set heading random 360
    ]
  ]
  if nivel = 5 and not final-creada? and entregadas >= pendientes [ crear-carta-final ]
  if nivel = 5 and member? 0 bolsa and any? torres with [ distance jugador <= 3.6 ] [ victoria-final ]
end

to-report frase-recuerdo [ n ]
  let frases [
    "Doña Rosa recordó el nombre de su hijo."
    "Don Julián volvió a silbar el tango de su juventud."
    "La pequeña Valeria recordó el rostro de su abuela."
    "El panadero recordó la receta de su pan."
    "Una familia recordó el día de su boda."
    "El viejo Tomás recordó por qué guardaba una llave."
    "Una madre recordó una canción de cuna."
    "Dos hermanos recordaron que no estaban peleados."
  ]
  report item (n mod length frases) frases
end

;; -----------------------------------------------------
;;  ENEMIGOS
;; -----------------------------------------------------

to-report libre-hacia? [ d ]
  let p patch-at-heading-and-distance d 1
  if p = nobody [ report false ]
  if [ terreno ] of p = "obstaculo" [ report false ]
  if any? (turtle-set perros-on p gente-on p olvidos-on p) [ report false ]
  if breed = gente and any? carteros-on p [ report false ]
  report true
end

to-report distancia-dir [ d ]
  report [ distance jugador ] of patch-at-heading-and-distance d 1
end

to mover-perros
  ask perros [
    let opciones filter [ d -> libre-hacia? d ] [ 0 90 180 270 ]
    if not empty? opciones [
      let atras (heading + 180) mod 360
      if length opciones > 1 [ set opciones remove atras opciones ]
      let dir one-of opciones
      if member? heading opciones and random 100 < 65 [ set dir heading ]
      if radio-persecucion > 0 and distance jugador <= radio-persecucion and random 100 < prob-persecucion [
        set dir first sort-by [ [a b] -> distancia-dir a < distancia-dir b ] opciones
      ]
      set heading dir
      move-to patch-at-heading-and-distance dir 1
    ]
  ]
end

to mover-gente
  ask gente [
    if random 100 < 70 [
      let opciones filter [ d -> libre-hacia? d ] [ 0 90 180 270 ]
      if not empty? opciones [
        let dir one-of opciones
        set heading dir
        move-to patch-at-heading-and-distance dir 1
      ]
    ]
  ]
end

to mover-jefe
  ask olvidos [
    let opciones filter [ d -> libre-hacia? d ] [ 0 90 180 270 ]
    if not empty? opciones [
      let atras (heading + 180) mod 360
      if length opciones > 1 [ set opciones remove atras opciones ]
      let dir one-of opciones
      if random 100 < 82 [ set dir first sort-by [ [a b] -> distancia-dir a < distancia-dir b ] opciones ]
      set heading dir
      move-to patch-at-heading-and-distance dir 1
    ]
  ]
end

to revisar-colisiones
  if estado != "jugando" [ stop ]
  if invulnerable > 0 [ stop ]
  if any? (turtle-set perros olvidos) with [ distance jugador < 0.5 ] [ golpe ]
end

to golpe
  set vidas vidas - 1
  set invulnerable 50
  if nivel = 5 and not empty? bolsa [ robar-carta ]
  ifelse vidas <= 0
  [ perder "Los guardianes de la noche te alcanzaron. El pueblo quedó en silencio." ]
  [
    set mensaje "¡Te atraparon! Vuelves a la oficina de correos y pierdes una vida."
    ask jugador [ move-to patch inicio-x inicio-y ]
    if vision < 50 [ aplicar-vision ]
  ]
end

to robar-carta
  let n last bolsa
  set bolsa but-last bolsa
  crear-carta n
end

;; -----------------------------------------------------
;;  EFECTOS Y AMBIENTE
;; -----------------------------------------------------

to mover-lluvia
  ask gotas [
    let ny ycor - 0.8
    ifelse ny < min-pycor + 0.6
    [ setxy random-xcor (max-pycor - 0.6) ]
    [ setxy xcor ny ]
  ]
end

to animar-destellos
  ask destellos [
    fd 0.25
    set vida vida - 1
    if vida <= 0 [ die ]
  ]
end

to aplicar-vision
  ask patches [
    let d distance jugador
    let f 1
    ifelse d <= vision
    [ set f 1 - 0.35 * d / vision ]
    [ set f max (list 0.06 (0.65 - 0.18 * (d - vision))) ]
    set pcolor map [ v -> round (v * f) ] color-base
  ]
  ask (turtle-set cartas gente) [
    set hidden? (distance jugador > vision)
  ]
end

to-report direccion-a [ obj ]
  let difx ([ xcor ] of obj) - ([ xcor ] of jugador)
  let dify ([ ycor ] of obj) - ([ ycor ] of jugador)
  ifelse abs difx > abs dify
  [ report ifelse-value (difx > 0) [ "este" ] [ "oeste" ] ]
  [ report ifelse-value (dify > 0) [ "norte" ] [ "sur" ] ]
end

to actualizar-pista
  if estado != "jugando" [ stop ]
  ifelse member? 0 bolsa and any? torres
  [
    set mensaje (word "Lleva la carta dorada a la Torre del Reloj, hacia el " (direccion-a one-of torres) ".")
  ]
  [
    ifelse any? cartas
    [
      let c min-one-of cartas [ distance jugador ]
      set mensaje (word "Tu farol siente una carta hacia el " (direccion-a c) ", a unos " (round ([ distance jugador ] of c)) " pasos.")
    ]
    [
      if not empty? bolsa [
        let objetivos casas with [ not recibida? and member? numero bolsa ]
        if any? objetivos [
          let h min-one-of objetivos [ distance jugador ]
          set mensaje (word "La casa " ([ numero ] of h) " te espera hacia el " (direccion-a h) ".")
        ]
      ]
    ]
  ]
end

;; -----------------------------------------------------
;;  FIN DE NIVEL / DEL JUEGO
;; -----------------------------------------------------

to revisar-nivel
  if estado != "jugando" [ stop ]
  if nivel < 5 and entregadas >= pendientes [ ganar-nivel ]
end

to ganar-nivel
  set estado "transicion"
  let bono (round tiempo-restante) * 2 + vidas * 50
  set puntaje puntaje + bono
  user-message (word "¡NIVEL " nivel " COMPLETADO!\nBono por tiempo y vidas: +" bono " puntos.")
  mostrar-fin-nivel
  set nivel nivel + 1
  cargar-nivel
end

to crear-carta-final
  set final-creada? true
  crear-carta 0
  set ritmo-jefe max (list 2 (ritmo-jefe - 1))
  let c one-of cartas with [ casa-num = 0 ]
  set mensaje (word "¡Apareció la carta dorada! Está hacia el " (direccion-a c) ". El Olvido se enfurece.")
end

to victoria-final
  set estado "fin"
  set puntaje puntaje + 500 + vidas * 100
  user-message (word
    "Abres la carta dorada. Es tu propia carta:\n\n"
    "   «Para mí, el cartero. Gracias por no rendirte.\n"
    "    Ya puedes descansar.»\n\n"
    "El reloj de la torre da la hora exacta. El Olvido se disuelve en la lluvia\n"
    "y Villa Olvido recuerda todo: nombres, canciones, rostros.\n\n"
    "¡FELICITACIONES!\n"
    "Recuerdos devueltos: " recuerdos "\n"
    "Puntaje final: " puntaje
  )
end

to perder [ razon ]
  set estado "fin"
  user-message (word
    "FIN DEL CAMINO\n\n" razon "\n\n"
    "Nivel alcanzado: " nivel "\n"
    "Recuerdos devueltos: " recuerdos "\n"
    "Puntaje: " puntaje "\n\n"
    "Presiona 'Iniciar' para intentarlo de nuevo."
  )
end

;; -----------------------------------------------------
;;  MONITORES
;; -----------------------------------------------------

to-report nombre-nivel
  if nivel < 1 [ report "-" ]
  report (word nivel ". " (item (nivel - 1) [ "El barrio dormido" "La noche de lluvia" "La niebla" "El mercado" "La torre del reloj" ]))
end

to-report texto-entregas
  if nivel < 1 [ report "-" ]
  report (word entregadas " / " pendientes)
end

to-report texto-bolsa
  if not is-list? bolsa [ report "-" ]
  if empty? bolsa [ report "vacía" ]
  report reduce [ [a b] -> (word a "  " b) ] (map [ n -> ifelse-value (n = 0) [ "TORRE" ] [ (word "#" n) ] ] bolsa)
end
@#$#@#$#@
GRAPHICS-WINDOW
210
10
898
459
-1
-1
20.0
1
10
1
1
1
0
1
1
1
-17
16
-11
10
0
0
1
ticks
30.0

BUTTON
10
10
100
43
Iniciar
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
105
10
200
43
Jugar
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

CHOOSER
10
50
200
95
dificultad
dificultad
"Fácil" "Normal" "Difícil"
1

BUTTON
75
105
135
145
W ▲
mover 0 1
NIL
1
T
OBSERVER
NIL
W
NIL
NIL
1

BUTTON
10
150
70
190
◀ A
mover -1 0
NIL
1
T
OBSERVER
NIL
A
NIL
NIL
1

BUTTON
75
150
135
190
S ▼
mover 0 -1
NIL
1
T
OBSERVER
NIL
S
NIL
NIL
1

BUTTON
140
150
200
190
D ▶
mover 1 0
NIL
1
T
OBSERVER
NIL
D
NIL
NIL
1

BUTTON
10
200
200
233
Ayuda
ayuda
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

MONITOR
10
245
200
290
Nivel
nombre-nivel
0
1
11

MONITOR
10
295
100
340
Vidas
vidas
0
1
11

MONITOR
105
295
200
340
Tiempo
round tiempo-restante
0
1
11

MONITOR
10
345
100
390
Entregadas
texto-entregas
0
1
11

MONITOR
105
345
200
390
Puntaje
puntaje
0
1
11

MONITOR
10
395
200
440
Bolsa
texto-bolsa
0
1
11

MONITOR
10
445
200
490
Recuerdos
recuerdos
0
1
11

MONITOR
210
468
898
513
Narrador
mensaje
0
1
11

BUTTON
10
497
200
530
Saltar nivel
saltar-nivel
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1
@#$#@#$#@
## QUÉ ES

El Cartero Fantasma: videojuego de 5 niveles en NetLogo. Eres el fantasma de un cartero que debe devolverle los recuerdos a Villa Olvido entregando sus cartas.

## CÓMO USARLO

1. Elige la dificultad, presiona Iniciar y luego Jugar.
2. Muévete con W A S D (haz clic sobre el mundo primero).
3. Recoge cartas y llévalas a la casa con el mismo número.
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

cartero
false
0
Polygon -1 true false 60 270 60 140 70 90 100 55 150 40 200 55 230 90 240 140 240 270 210 240 180 270 150 240 120 270 90 240
Polygon -13345367 false false 60 270 60 140 70 90 100 55 150 40 200 55 230 90 240 140 240 270 210 240 180 270 150 240 120 270 90 240
Circle -16777216 true false 95 110 38
Circle -16777216 true false 167 110 38
Polygon -13345367 true false 85 70 215 70 200 22 100 22
Rectangle -2674135 true false 85 58 215 70
Rectangle -13345367 true false 70 70 235 82
Circle -1184463 true false 140 32 20
Rectangle -6459832 true false 190 160 262 228
Rectangle -1184463 true false 218 178 234 194

perro
false
0
Polygon -6459832 true false 60 125 25 70 45 62 78 120
Rectangle -6459832 true false 60 120 220 190
Rectangle -6459832 true false 65 190 90 245
Rectangle -6459832 true false 105 190 125 245
Rectangle -6459832 true false 160 190 180 245
Rectangle -6459832 true false 195 190 220 245
Circle -6459832 true false 190 80 80
Polygon -16777216 true false 205 92 195 45 238 85
Rectangle -6459832 true false 250 112 288 146
Circle -16777216 true false 276 116 16
Circle -2674135 true false 226 100 14
Polygon -1 true false 255 146 263 164 272 146
Rectangle -2674135 true false 196 150 214 160

carta
false
0
Rectangle -1 true false 35 75 265 225
Rectangle -16777216 false false 35 75 265 225
Line -16777216 false 35 75 150 165
Line -16777216 false 265 75 150 165
Circle -2674135 true false 130 138 40

carta-dorada
false
0
Rectangle -1184463 true false 25 65 275 235
Rectangle -6459832 false false 25 65 275 235
Line -6459832 false 25 65 150 165
Line -6459832 false 275 65 150 165
Circle -2674135 true false 128 135 44
Polygon -955883 true false 150 10 160 50 200 50 168 72 180 112 150 88 120 112 132 72 100 50 140 50

casa
false
0
Rectangle -6459832 true false 215 55 245 125
Rectangle -7500403 true true 30 130 270 280
Polygon -6459832 true false 5 138 150 25 295 138
Rectangle -16777216 true false 125 195 175 280
Rectangle -13345367 true false 50 160 100 210
Rectangle -13345367 true false 200 160 250 210
Line -16777216 false 75 160 75 210
Line -16777216 false 225 160 225 210

casa-luz
false
0
Circle -1 true false 218 30 24
Circle -1 true false 238 8 20
Rectangle -6459832 true false 215 55 245 125
Rectangle -7500403 true true 30 130 270 280
Polygon -6459832 true false 5 138 150 25 295 138
Rectangle -955883 true false 125 195 175 280
Rectangle -1184463 true false 50 160 100 210
Rectangle -1184463 true false 200 160 250 210
Line -6459832 false 75 160 75 210
Line -6459832 false 225 160 225 210
Circle -2674135 true false 140 90 20

persona
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

olvido
false
0
Circle -8630108 true false 10 100 120
Circle -8630108 true false 170 100 120
Circle -8630108 true false 100 10 110
Circle -8630108 true false 100 180 110
Circle -8630108 true false 40 40 220
Circle -16777216 true false 70 70 160
Circle -1 true false 100 110 40
Circle -1 true false 165 110 40
Circle -2674135 true false 112 122 18
Circle -2674135 true false 177 122 18
Polygon -1 true false 100 190 130 205 150 190 170 205 200 190 190 230 150 215 110 230

torre
false
0
Rectangle -6459832 true false 70 270 230 297
Rectangle -7500403 true true 90 110 210 275
Polygon -2674135 true false 78 115 150 12 222 115
Circle -1 true false 105 140 90
Circle -16777216 false false 105 140 90
Line -16777216 false 150 185 150 152
Line -16777216 false 150 185 172 196
Rectangle -16777216 true false 135 235 165 275
Rectangle -16777216 true false 130 118 140 135
Rectangle -16777216 true false 160 118 170 135

arbol
false
0
Rectangle -6459832 true false 130 180 170 285
Circle -10899396 true false 70 20 160
Circle -14835848 true false 35 90 130
Circle -14835848 true false 135 90 130

estrella
false
0
Polygon -1184463 true false 150 15 180 110 285 110 200 170 230 270 150 210 70 270 100 170 15 110 120 110

gota
false
0
Line -11221820 false 165 60 135 240
Line -13791810 false 166 60 136 240
@#$#@#$#@
NetLogo 6.2.2
@#$#@#$#@

@#$#@#$#@

@#$#@#$#@

@#$#@#$#@

@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
