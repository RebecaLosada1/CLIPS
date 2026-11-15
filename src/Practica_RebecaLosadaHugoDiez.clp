;oav-u: univaluado, oav-m:multivaluado

(deftemplate oav-u
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor))

(deftemplate oav-m
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor))


;solucion del ejercicio 1

(defrule eliminar_duplicados_univaluados
   (declare(salience 10000))                            ;tiene la mayor prioridad para que no se añadan hechos repetidos, elimina el primero y deja el segundo
   ?a <- (oav-u (objeto ?x) (atributo ?y) (valor ?z))
   ?b <- (oav-u (objeto ?x) (atributo ?y) (valor ?w))
   (test (<(fact-index ?a) (fact-index ?b)))
=>
   (retract ?a)
)

;hechos

(deffacts hechos-univaluados	
;carmen
    (oav-u (objeto Carmen) (atributo sexo) (valor mujer))
	 (oav-u (objeto Carmen) (atributo edad) (valor 10))
    (oav-u (objeto Carmen) (atributo anios_fumando) (valor 0))
    (oav-u (objeto Carmen) (atributo presion_sistolica) (valor 130))
    (oav-u (objeto Carmen) (atributo presion_diastolica) (valor 60))

;ismael
    (oav-u (objeto Ismael) (atributo sexo) (valor hombre))
    (oav-u (objeto Ismael) (atributo edad) (valor 70))
    (oav-u (objeto Ismael) (atributo anios_fumando) (valor 15))
    (oav-u (objeto Ismael) (atributo presion_sistolica) (valor 150))
    (oav-u (objeto Ismael) (atributo presion_diastolica) (valor 90))

;enfermedades
	 (oav-u (objeto aneurisma_arteria_abdominal) (atributo afecta_a) (valor vasos_sanguineos))
    (oav-u (objeto arteriosclerosis) (atributo afecta_a) (valor vasos_sanguineos))
    (oav-u (objeto estenosis_arterial) (atributo afecta_a) (valor vasos_sanguineos))
    (oav-u (objeto regurgitacion_aortica) (atributo afecta_a) (valor corazon))
)

(deffacts hechos-multivaluados
	;Carmen
	(oav-m (objeto Carmen) (atributo sintoma) (valor febricula))
	(oav-m (objeto Carmen) (atributo sintoma) (valor dolor_abdomen))
	(oav-m (objeto Carmen) (atributo evidencia) (valor rumor_diastolico))

	;Ismael
	(oav-m (objeto Ismael) (atributo sintoma) (valor febricula))
	(oav-m (objeto Ismael) (atributo sintoma) (valor dolor_abdomen))
	(oav-m (objeto Ismael) (atributo sintoma) (valor calambres_piernas))
	(oav-m (objeto Ismael) (atributo evidencia) (valor rumor_abdominal))
	(oav-m (objeto Ismael) (atributo evidencia) (valor masa_pulsante))
)


;reglas

(defrule Regla_aneurisma_arteria_abdominal
	(oav-m (objeto ?p) (atributo sintoma) (valor dolor_abdomen))
	(oav-m (objeto ?p) (atributo evidencia) (valor rumor_abdominal))
	(oav-m (objeto ?p) (atributo evidencia) (valor masa_pulsante))
=>
	(assert (oav-m (objeto ?p) (atributo enfermedad) (valor aneurisma_arteria_abdominal)))
)

(defrule Regla_regurgitacion_aortica
	(oav-u (objeto ?p) (atributo presion_sistolica) (valor ?s&:(> ?s 130)))
    (oav-u (objeto ?p) (atributo presion_pulso) (valor ?r&:(> ?r 50)))
    (or (oav-m (objeto ?p) (atributo evidencia) (valor rumor_sistolico))
        (oav-m (objeto ?p) (atributo evidencia) (valor dilatacion_corazon)))
=>
	(assert (oav-m (objeto ?p) (atributo enfermedad) (valor regurgitacion_aortica)))
)


(defrule Regla_estenosis
	(oav-m (objeto ?p) (atributo sintoma) (valor calambres_piernas))
=>
	(assert (oav-m (objeto ?p) (atributo enfermedad) (valor estenosis_arterial)))
)

(defrule Regla_arteriosclerosis
	(oav-m (objeto ?p) (atributo enfermedad) (valor estenosis_arterial))
	(oav-u (objeto ?p) (atributo es_grupo_riesgo) (valor si))
=>
	(assert (oav-m (objeto ?p) (atributo enfermedad) (valor arteriosclerosis)))
)


(defrule Regla_es_grupo_riesgo 
    (or 
        (oav-u (objeto ?p) (atributo es_obeso) (valor si)) 
        (oav-u (objeto ?p) (atributo anios_fumando) (valor ?w&:(> ?w 10))) 
        (oav-u (objeto ?p) (atributo edad) (valor ?e&:(> ?e 55)))
    )
    => 
    (assert (oav-u (objeto ?p) (atributo es_grupo_riesgo) (valor si))) 
)

(defrule Regla_pulso 
    (oav-u (objeto ?p) (atributo presion_sistolica) (valor ?s)) 
    (oav-u (objeto ?p) (atributo presion_diastolica) (valor ?d))
=> 
    (assert (oav-u (objeto ?p) (atributo presion_pulso) (valor (- ?s ?d)))) 
)

(defrule Regla_tipo_enfermedad 
    (or (oav-u (objeto ?e) (atributo afecta_a) (valor corazon)) 
    (oav-u (objeto ?e) (atributo afecta_a) (valor vasos_sanguineos))) 
=> 
    (assert (oav-u (objeto ?e) (atributo tipo) (valor cardiovascular))) 
)

(defrule Regla_informe_con_enfermedad
    (declare (salience -10000))  ;como imprime queremos que solo lo haga cuando todo este evaluado y no informe erroneamente antes de que se hayan disparado correctamente el resto de reglas
    (oav-m (objeto ?p) (atributo enfermedad) (valor ?y)) 
    (oav-u (objeto ?y) (atributo tipo) (valor ?t)) 
    (oav-u (objeto ?y) (atributo afecta_a) (valor ?z)) 
=> 
    (printout t "El paciente " ?p " sufre " ?y ", enfermedad de tipo " ?t " que afecta a " ?z "." crlf) 
)


(defrule Regla_informe_sin_enfermedad
    (declare (salience -10000))     ;mismo motivo que el informe con enfermedad 
    (oav-u (objeto ?p) (atributo sexo) (valor ?x)) 
    (not (oav-m (objeto ?p) (atributo enfermedad))) 
=> 
    (printout t "Al paciente " ?p " no se le ha asignado ningun diagnostico de enfermedad cardiovascular." crlf) 
)