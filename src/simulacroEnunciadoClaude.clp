;Simulacro enunciado de claude - concesion prestamos

(deftemplate oav-u
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor))
	
(deftemplate oav-m
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor))

(defrule eliminar_duplicados
	(declare (salience 10000))		;maxima prioridad para que ninguna regla use valor viejo
	?a <- (oav-u  (objeto ?x)(atributo ?y)(valor ?z))
	?b <- (oav-u  (objeto ?x)(atributo ?y)(valor ?w))
	(test (<(fact-index ?a) (fact-index ?b)))
=>
	(retract ?a)
)

;Dominio: 
;DD=O unión DA
;O = {Ana, Bruno, Clara, David, concedido, concedido_con_garantia, denegado}
;(Ana, Bruno, Clara, David) pertenece Cliente
;(concedido, concedido_con_garantia) pertenece a Decision
;DA = {
	;cliente.ingresos_netos_mensuales^s= {int}
	;cliente.gastos_fijos_mensuales^s= {int}
	;cliente.antiguedad_laboral^s={int}
	;cliente.ahorro_mensual^s={int}
	;cliente.tipo_contrato^s={indefinido, temporal}
	;cliente.tiene_aval^s={si, no}
	;cliente.incidencia^m=2^{impago_tarjeta, impago_coche, descubierto}
	;cliente.prestamo^s={concedido, concedido_con_garantia, denegado}
	;cliente.es_estable^s={si}
	;cliente.es_riesgo_alto^s={si}
	
	;decision.tipo^s={favorable, desfavorable}
	;decision.gestionada_por^s={oficina, riesgos}
;}

;Hechos:
(deffacts hechos_univaluados
	;ana
	(oav-u (objeto Ana) (atributo ingresos_netos_mensuales) (valor 2000))
	(oav-u (objeto Ana) (atributo gastos_fijos_mensuales) (valor 1500))
	(oav-u (objeto Ana) (atributo antiguedad_laboral) (valor 5))
	(oav-u (objeto Ana) (atributo tipo_contrato) (valor indefinido))
	(oav-u (objeto Ana) (atributo tiene_aval) (valor no))

	;bruno
	(oav-u (objeto Bruno) (atributo ingresos_netos_mensuales) (valor 1800))
	(oav-u (objeto Bruno) (atributo gastos_fijos_mensuales) (valor 1650))
	(oav-u (objeto Bruno) (atributo antiguedad_laboral) (valor 1))
	(oav-u (objeto Bruno) (atributo tipo_contrato) (valor temporal))
	(oav-u (objeto Bruno) (atributo tiene_aval) (valor si))

	;clara
	(oav-u (objeto Clara) (atributo ingresos_netos_mensuales) (valor 2500))
	(oav-u (objeto Clara) (atributo gastos_fijos_mensuales) (valor 2300))
	(oav-u (objeto Clara) (atributo antiguedad_laboral) (valor 8))
	(oav-u (objeto Clara) (atributo tipo_contrato) (valor indefinido))
	(oav-u (objeto Clara) (atributo tiene_aval) (valor no))

	;david
	(oav-u (objeto David) (atributo ingresos_netos_mensuales) (valor 3000))
	(oav-u (objeto David) (atributo gastos_fijos_mensuales) (valor 1000))
	(oav-u (objeto David) (atributo antiguedad_laboral) (valor 1))
	(oav-u (objeto David) (atributo tipo_contrato) (valor temporal))
	(oav-u (objeto David) (atributo tiene_aval) (valor no))

	;concedido
	(oav-u (objeto concedido) (atributo tipo) (valor favorable))
	(oav-u (objeto concedido) (atributo gestionada_por) (valor oficina)) 	

	;concedido_con_garantia
	(oav-u (objeto concedido_con_garantia) (atributo tipo) (valor favorable)) 	
	(oav-u (objeto concedido_con_garantia) (atributo gestionada_por) (valor riesgos)) 

	;denegado 
	(oav-u (objeto denegado) (atributo tipo) (valor desfavorable)) 	
	(oav-u (objeto denegado) (atributo gestionada_por) (valor riesgos))

)

(deffacts hechos_multivaluados
	;bruno
	(oav-m (objeto Bruno) (atributo incidencia) (valor descubierto))

	;clara
	(oav-m (objeto Clara) (atributo incidencia) (valor descubierto))
	(oav-m (objeto Clara) (atributo incidencia) (valor impago_tarjeta))
)


;Reglas:
(defrule ahorro_mensual
	(oav-u (objeto ?c) (atributo ingresos_netos_mensuales) (valor ?i))
	(oav-u (objeto ?c) (atributo gastos_fijos_mensuales) (valor ?g))
=>
	(assert (oav-u (objeto ?c) (atributo ahorro_mensual) (valor (- ?i ?g))))
)

(defrule riesgo_alto
	(or
		(oav-u (objeto ?c) (atributo ahorro_mensual) (valor ?a&:(< ?a 300)))
		(oav-m (objeto ?c) (atributo incidencia) (valor impago_tarjeta))
		(oav-m (objeto ?c) (atributo incidencia) (valor impago_coche))
	)
=>
	(assert (oav-u (objeto ?c) (atributo es_riesgo_alto) (valor si)))
)


(defrule es_estable
	(oav-u (objeto ?c) (atributo tipo_contrato) (valor indefinido))
	(oav-u (objeto ?c) (atributo antiguedad_laboral) (valor ?a&:(> ?a 2 )))
=>
	(assert (oav-u (objeto ?c) (atributo es_estable) (valor si)))
)

(defrule prestamo_concedido
	(declare (salience -100))		;como uso el not de es_riesgo_alto pongo esa salience para que primero se evalue es_riesgo_alto
	(oav-u (objeto ?c) (atributo es_estable) (valor si))
	(not(oav-u (objeto ?c) (atributo es_riesgo_alto) (valor si)))
=>
	(assert (oav-u(objeto ?c) (atributo prestamo) (valor concedido)))
)

(defrule prestamo_concedido_con_garantia
	(oav-u (objeto ?c) (atributo es_riesgo_alto) (valor si))
	(oav-u (objeto ?c) (atributo tiene_aval) (valor si))
=>
	(assert (oav-u(objeto ?c) (atributo prestamo) (valor concedido_con_garantia)))
)


(defrule prestamo_denegado
	(oav-u (objeto ?c) (atributo es_riesgo_alto) (valor si))
	(oav-u (objeto ?c) (atributo tiene_aval) (valor no))
=>
	(assert (oav-u (objeto ?c) (atributo prestamo) (valor denegado)))
)

;Informes
;Minima prioridad se ejecutan cuando todo esta evaluado

(defrule informe_con_decision
	(declare (salience -10000))
	(oav-u (objeto ?c) (atributo prestamo) (valor ?d))
	(oav-u (objeto ?d) (atributo tipo) (valor ?t))
	(oav-u (objeto ?d) (atributo gestionada_por) (valor ?g))
=>
	(printout t "El cliente " ?c " decision: " ?d ", de tipo: " ?t ", gestionada por: " ?g"." crlf)
)

(defrule informe_sin_decision
	(declare (salience -10000))
	(oav-u (objeto ?c) (atributo tipo_contrato) (valor ?t))
	(not (oav-u (objeto ?c)(atributo prestamo)))
=>
	(printout t "A el cliente " ?c " no se le ha asignado ninguna decision. " crlf)
)





