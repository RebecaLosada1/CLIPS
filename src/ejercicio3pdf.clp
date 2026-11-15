(defrule motor-no-arranca-potencia
	(motor no_arranca)
	=>
	(assert (potencia desconectada))
)

(defrule motor-no-arranca-combustible
	(motor no_arranca)
	=>
	(assert (combustible_en_motor falso))
)

(defrule motor-se-para
	(motor se_para)
	=>
	(assert (combustible_en_motor falso))
)

(defrule potencia-desconectada-bateria
	(potencia desconectada)
	=>
	(assert (bateria baja))
)
(defrule potencia-desconectada-fusible
	(potencia desconectada)
	=>
	(assert (fusible fundido))
)

(defrule inspeccion-fusible-roto
	(inspeccion_fusible roto)
	=>
	(assert (fusible fundido))
)

(defrule indicador-bateria-cero
	(indicador_bateria cero)
	=>
	(assert (bateria baja))
)

(defrule no-combustible-motor
	(combustible_en_motor falso)
	=>
	(assert (deposito_combustible vacio))
)

(defrule indicador-combustible-cero
	(indicador_combustible cero)
	=>
	(assert (deposito_combustible vacio))
)



;(deffacts escenario1
;	(motor no_arranca)
;	(indicador_bateria cero)
;)

(deffacts escenario2
    (motor se_para)
    (indicador_combustible cero)
)