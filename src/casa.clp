(deffacts hechos_iniciales
    (live outside true)
    (light l1 true)
    (light l2 true)
    (lit l1 false)
    (lit l2 true)
    (ok l1 true)
    (ok l2 true)
    (conectado l1 w0)
    (conectado l2 w4)
    (estado s1 down)
    (estado s2 up)
    (estado s3 up)
    (ok s1 true)
    (ok s2 true)
    (ok s3 true)
    (ok cb1 true)
    (ok cb2 true)
    (conectado p1 w3)
    (conectado p2 w6)
    (conectado w5 outside)
)

;reglas generales
(defrule bombilla_encendida
    (light ?p true)
    (ok ?p true)
    (live ?p true)
=>
    (assert(lit ?p true))
)

(defrule comunicar_encendido_bombilla
    (declare (salience -10000))         ;para que se imprima al final
    (lit ?l1 true)
=>
    (printout t "la bombilla " ?l1 " esta encendida" crlf)
)

(defrule cables_conectados
    (conectado ?c ?m)
    (live ?m true)
=>
    (assert(live ?c true))
)

(defrule diferencial_cb2_correcto
    (ok cb2 true)
=>
    (assert(conectado w6 w5))
)

(defrule diferencial_cb1_correcto
    (ok cb1 true)
=>
    (assert(conectado w3 w5))
)

(defrule interruptor_s2_cables_w0_w1
    (estado s2 up)
    (ok s2 true)
=>
    (assert(conectado w0 w1))
)

(defrule interruptor_s2_cables_w0_w2
    (estado s2 down)
    (ok s2 true)
=>
    (assert(conectado w0 w2))
)

(defrule interruptor_s1_cables_w1_w3
    (estado s1 up)
    (ok s1 true)
=>
    (assert(conectado w3 w1))
)

(defrule interruptor_s1_cables_w2_w3
    (estado s1 down)
    (ok s1 true)
=>
    (assert(conectado w3 w2))
)

(defrule interruptor_s3_cables_w4_w3
    (estado s3 up)
    (ok s3 true)
=>
    (assert(conectado w4 w3))
)