
(deftemplate OAV
  (slot objeto)
  (slot atributo)
  (slot valor))

(defrule garantizar-semantica-univaluada
  (declare (salience 10000))
  (univaluado ?a)
  ?viejo <- (OAV (objeto ?o) (atributo ?a))
  ?nuevo <- (OAV (objeto ?o) (atributo ?a))
  (test (< (fact-index ?viejo) (fact-index ?nuevo)))
  =>
  (retract ?viejo))

;;;====================================================================
;;; EJEMPLO DE PRUEBA
;;;   - color del semaforo: univaluado (cambia con las reglas)
;;;   - edad de juan: univaluado, con dos valores ya en los hechos iniciales
;;;   - aficion de juan: multivaluado (deben coexistir los dos valores)
;;;====================================================================
(deffacts atributos-univaluados
  (univaluado color)
  (univaluado edad))

(deffacts datos-ejemplo
  (OAV (objeto semaforo) (atributo color)  (valor rojo))
  (OAV (objeto juan)     (atributo edad)   (valor 30))
  (OAV (objeto juan)     (atributo edad)   (valor 31))   ; este es el ultimo
  (OAV (objeto juan)     (atributo aficion) (valor lectura))
  (OAV (objeto juan)     (atributo aficion) (valor ciclismo)))

(defrule rojo-a-verde
  (OAV (objeto semaforo) (atributo color) (valor rojo))
  =>
  (printout t "El semaforo pasa de rojo a verde" crlf)
  (assert (OAV (objeto semaforo) (atributo color) (valor verde))))

(defrule verde-a-amarillo
  (OAV (objeto semaforo) (atributo color) (valor verde))
  =>
  (printout t "El semaforo pasa de verde a amarillo" crlf)
  (assert (OAV (objeto semaforo) (atributo color) (valor amarillo))))

;;; Informe final (baja prioridad: se ejecuta cuando no queda nada mas)
(defrule informe-final
  (declare (salience -100))
  =>
  (printout t crlf "Hechos OAV finales:" crlf)
  (do-for-all-facts ((?f OAV)) TRUE
    (printout t "  (" ?f:objeto " " ?f:atributo " " ?f:valor ")" crlf)))
