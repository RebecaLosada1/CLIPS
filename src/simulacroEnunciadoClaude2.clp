(deftemplate oav-u
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor)
)

(deftemplate oav-m
	(slot objeto (type SYMBOL))
	(slot atributo (type SYMBOL))
	(slot valor)
)

(defrule eliminar_duplicados
	(declare (salience 10000))
	?a <- (oav-u (objeto ?x) (atributo ?y) (valor ?z))
	?b <- (oav-u (objeto ?x) (atributo ?y) (valor ?t))
	(test (<(fact-index ?a) (fact-index ?b)))
=>
	(retract ?a)
)

(deffacts univaluado
	;lucia
	(oav-u (objeto lucia) (atributo nota_media) (valor 9))
	(oav-u (objeto lucia) (atributo ingresos) (valor 35000))
	(oav-u (objeto lucia) (atributo hermanos) (valor 1))
	(oav-u (objeto lucia) (atributo creditos) (valor 60))
	
	;mario
	(oav-u (objeto mario) (atributo nota_media) (valor 7))
	(oav-u (objeto mario) (atributo ingresos) (valor 15000))
	(oav-u (objeto mario) (atributo hermanos) (valor 2))
	(oav-u (objeto mario) (atributo creditos) (valor 50))
	
	;sara
	(oav-u (objeto sara) (atributo nota_media) (valor 8))
	(oav-u (objeto sara) (atributo ingresos) (valor 40000))
	(oav-u (objeto sara) (atributo hermanos) (valor 3))
	(oav-u (objeto sara) (atributo creditos) (valor 30))
	
	;pablo
	(oav-u (objeto pablo) (atributo nota_media) (valor 6))
	(oav-u (objeto pablo) (atributo ingresos) (valor 30000))
	(oav-u (objeto pablo) (atributo hermanos) (valor 0))
	(oav-u (objeto pablo) (atributo creditos) (valor 40))
	
	;beca_excelencia
	(oav-u (objeto beca_excelencia) (atributo cuantia) (valor 3000))
	(oav-u (objeto beca_excelencia) (atributo tramita) (valor rectorado))
	
	;beca_ayuda
	(oav-u (objeto beca_ayuda) (atributo cuantia) (valor 2500))
	(oav-u (objeto beca_ayuda) (atributo tramita) (valor secretaria))

	;beca_ayuda_reducida
	(oav-u (objeto beca_ayuda_reducida) (atributo cuantia) (valor 1200))
	(oav-u (objeto beca_ayuda_reducida) (atributo tramita) (valor secretaria))
)

(deffacts multivaluado
	;mario
	(oav-m (objeto mario) (atributo circunstancias) (valor residencia_lejana))
	
	;sara
	(oav-m (objeto sara) (atributo circunstancias) (valor familia_numerosa))
	(oav-m (objeto sara) (atributo circunstancias) (valor discapacidad))
)

(defrule es_excelente
	(oav-u (objeto ?x) (atributo nota_media) (valor ?a&:(> ?a 8.5)))
=>
	(assert (oav-u (objeto ?x) (atributo es_excelente) (valor si)))
)

(defrule tiene_necesidad_economica
	(or
		(oav-u (objeto ?x) (atributo ingresos) (valor ?a&:(< ?a 20000)))
		(oav-m (objeto ?x) (atributo circunstancias) (valor discapacidad))
		(oav-m (objeto ?x) (atributo circunstancias) (valor familia_numerosa))	
	)
=>
	(assert (oav-u (objeto ?x) (atributo necesidad_economica) (valor si)))
)

(defrule cumple_minimo_academico
	(oav-u (objeto ?x) (atributo creditos) (valor ?a&:(> ?a 45)))
=>
	(assert (oav-u (objeto ?x) (atributo cumple_minimo_academico) (valor si)))
)

(defrule beca_excelencia
	(declare (salience -100))
	(oav-u (objeto ?x) (atributo cumple_minimo_academico) (valor si))
	(oav-u (objeto ?x) (atributo es_excelente) (valor si))	
	(not (oav-u (objeto ?x) (atributo necesidad_economica) (valor si)))
=>
	(assert (oav-u (objeto ?x) (atributo beca) (valor beca_excelencia)))
)

(defrule beca_ayuda
	(oav-u (objeto ?x) (atributo cumple_minimo_academico) (valor si))
	(oav-u (objeto ?x) (atributo necesidad_economica) (valor si))
=>
	(assert (oav-u (objeto ?x) (atributo beca) (valor beca_ayuda)))
)
	
(defrule beca_ayuda_reducida
	(declare (salience -100))
	(oav-u (objeto ?x) (atributo necesidad_economica) (valor si))
	(not (oav-u (objeto ?x) (atributo cumple_minimo_academico) (valor si)))
=>
	(assert (oav-u (objeto ?x) (atributo beca) (valor beca_ayuda_reducida)))
)

	
(defrule informe_con_decision
	(declare (salience -10000))
	(oav-u (objeto ?x) (atributo beca) (valor ?b))
	(oav-u (objeto ?b) (atributo cuantia) (valor ?c))
	(oav-u (objeto ?b) (atributo tramita) (valor ?t))
=>
	(printout t "El estudiante " ?x ": resolucion " ?b ", cuantia " ?c ", tramitada por " ?t "." crlf)
)

(defrule informe_sin_decision
	(declare (salience -10000))
	(oav-u (objeto ?x) (atributo nota_media) (valor ?n))
	(not (oav-u (objeto ?x) (atributo beca)))
=>
	(printout t "Al estudiante " ?x " no se le ha asignado ninguna resolucion." crlf)
)
	
	
