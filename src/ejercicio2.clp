;;;====================================================================
;;; EJERCICIO 2 - Sistema de produccion O-A-V: Sistema Cardiovascular
;;; Ingenieria de Conocimiento - Grado en Ingenieria Informatica (UVa)
;;;
;;; AVISO: este sistema es un ejercicio academico. En ningun caso se
;;; afirma ni se sugiere que pueda usarse para diagnosis medica real.
;;;
;;; Solo se representa el contenido de los parrafos 13, 15, 16 y 17.
;;;====================================================================

;;;====================================================================
;;; 0. SOLUCION DEL EJERCICIO 1 (semantica univaluada)
;;;====================================================================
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
;;; 1. DECLARACION DE ATRIBUTOS UNIVALUADOS
;;;    (los no declarados -sintoma, evidencia, diagnostico- son multivaluados)
;;;====================================================================
(deffacts atributos-univaluados
  (univaluado es-un)
  (univaluado sexo)
  (univaluado edad)
  (univaluado anios-fumando)
  (univaluado obeso)
  (univaluado presion-sistolica)
  (univaluado presion-diastolica)
  (univaluado presion-pulso)
  (univaluado grupo-riesgo)
  (univaluado afecta-a)
  (univaluado tipo))

;;;====================================================================
;;; 2. CONOCIMIENTO DE ENFERMEDADES (parrafo 13)
;;;    Cada enfermedad indica a que afecta; el tipo "cardiovascular"
;;;    se infiere con una regla (cualquier desarreglo del corazon o de
;;;    los vasos sanguineos es una enfermedad cardiovascular).
;;;====================================================================
(deffacts enfermedades
  (OAV (objeto aneurisma-arteria-abdominal) (atributo es-un)    (valor enfermedad))
  (OAV (objeto aneurisma-arteria-abdominal) (atributo afecta-a) (valor vasos-sanguineos))
  (OAV (objeto estenosis-arterial)          (atributo es-un)    (valor enfermedad))
  (OAV (objeto estenosis-arterial)          (atributo afecta-a) (valor vasos-sanguineos))
  (OAV (objeto arteriosclerosis)            (atributo es-un)    (valor enfermedad))
  (OAV (objeto arteriosclerosis)            (atributo afecta-a) (valor vasos-sanguineos))
  (OAV (objeto regurgitacion-aortica)       (atributo es-un)    (valor enfermedad))
  (OAV (objeto regurgitacion-aortica)       (atributo afecta-a) (valor corazon)))

;;;====================================================================
;;; 3. DATOS DE LOS PACIENTES (tabla 2) - todos conocidos al inicio
;;;====================================================================
(deffacts pacientes
  ;; ---- Carmen ----
  (OAV (objeto Carmen) (atributo es-un)              (valor paciente))
  (OAV (objeto Carmen) (atributo sexo)               (valor mujer))
  (OAV (objeto Carmen) (atributo edad)               (valor 10))
  (OAV (objeto Carmen) (atributo anios-fumando)      (valor 0))
  (OAV (objeto Carmen) (atributo sintoma)            (valor febricula))
  (OAV (objeto Carmen) (atributo sintoma)            (valor dolor-abdominal))
  (OAV (objeto Carmen) (atributo evidencia)          (valor rumor-diastolico))
  (OAV (objeto Carmen) (atributo presion-sistolica)  (valor 130))
  (OAV (objeto Carmen) (atributo presion-diastolica) (valor 60))
  ;; ---- Ismael ----
  (OAV (objeto Ismael) (atributo es-un)              (valor paciente))
  (OAV (objeto Ismael) (atributo sexo)               (valor hombre))
  (OAV (objeto Ismael) (atributo edad)               (valor 70))
  (OAV (objeto Ismael) (atributo anios-fumando)      (valor 15))
  (OAV (objeto Ismael) (atributo sintoma)            (valor febricula))
  (OAV (objeto Ismael) (atributo sintoma)            (valor dolor-abdominal))
  (OAV (objeto Ismael) (atributo sintoma)            (valor calambres-piernas-al-andar))
  (OAV (objeto Ismael) (atributo evidencia)          (valor rumor-abdominal))
  (OAV (objeto Ismael) (atributo evidencia)          (valor masa-pulsante-abdomen))
  (OAV (objeto Ismael) (atributo presion-sistolica)  (valor 150))
  (OAV (objeto Ismael) (atributo presion-diastolica) (valor 95)))

;;;====================================================================
;;; 4. REGLAS
;;;====================================================================

;;; R1 - Parrafo 13: afecta al corazon o a los vasos => cardiovascular
(defrule R1-enfermedad-cardiovascular
  (OAV (objeto ?e) (atributo afecta-a) (valor corazon|vasos-sanguineos))
  =>
  (assert (OAV (objeto ?e) (atributo tipo) (valor cardiovascular))))

;;; R2 - Parrafo 9/16: presion del pulso = sistolica - diastolica
(defrule R2-presion-del-pulso
  (OAV (objeto ?p) (atributo presion-sistolica)  (valor ?s))
  (OAV (objeto ?p) (atributo presion-diastolica) (valor ?d))
  =>
  (assert (OAV (objeto ?p) (atributo presion-pulso) (valor (- ?s ?d)))))

;;; R3-R5 - Parrafo 17: grupo de riesgo = obeso O fumador > 10 anios O edad > 55
(defrule R3-riesgo-obesidad
  (OAV (objeto ?p) (atributo obeso) (valor si))
  =>
  (assert (OAV (objeto ?p) (atributo grupo-riesgo) (valor si))))

(defrule R4-riesgo-tabaquismo
  (OAV (objeto ?p) (atributo anios-fumando) (valor ?a&:(> ?a 10)))
  =>
  (assert (OAV (objeto ?p) (atributo grupo-riesgo) (valor si))))

(defrule R5-riesgo-edad
  (OAV (objeto ?p) (atributo edad) (valor ?e&:(> ?e 55)))
  =>
  (assert (OAV (objeto ?p) (atributo grupo-riesgo) (valor si))))

;;; R6 - Parrafo 15: dolor abdominal + rumor abdominal + masa pulsante
;;;      => aneurisma de la arteria abdominal
(defrule R6-diagnostico-aneurisma-abdominal
  (OAV (objeto ?p) (atributo sintoma)   (valor dolor-abdominal))
  (OAV (objeto ?p) (atributo evidencia) (valor rumor-abdominal))
  (OAV (objeto ?p) (atributo evidencia) (valor masa-pulsante-abdomen))
  =>
  (assert (OAV (objeto ?p) (atributo diagnostico) (valor aneurisma-arteria-abdominal))))

;;; R7 - Parrafo 16: sistolica > 130 y presion del pulso > 50 y
;;;      (rumor sistolico o dilatacion del corazon) => regurgitacion aortica
(defrule R7-diagnostico-regurgitacion-aortica
  (OAV (objeto ?p) (atributo presion-sistolica) (valor ?s&:(> ?s 130)))
  (OAV (objeto ?p) (atributo presion-pulso)     (valor ?pp&:(> ?pp 50)))
  (OAV (objeto ?p) (atributo evidencia) (valor rumor-sistolico|dilatacion-corazon))
  =>
  (assert (OAV (objeto ?p) (atributo diagnostico) (valor regurgitacion-aortica))))

;;; R8 - Parrafo 17: calambres en las piernas al andar => estenosis arterial
(defrule R8-diagnostico-estenosis-arterial
  (OAV (objeto ?p) (atributo sintoma) (valor calambres-piernas-al-andar))
  =>
  (assert (OAV (objeto ?p) (atributo diagnostico) (valor estenosis-arterial))))

;;; R9 - Parrafo 17: estenosis + grupo de riesgo => arteriosclerosis
(defrule R9-diagnostico-arteriosclerosis
  (OAV (objeto ?p) (atributo diagnostico) (valor estenosis-arterial))
  (OAV (objeto ?p) (atributo grupo-riesgo) (valor si))
  =>
  (assert (OAV (objeto ?p) (atributo diagnostico) (valor arteriosclerosis))))

;;;====================================================================
;;; 5. INFORME AL USUARIO (salida estandar)
;;;    Salience negativa: se ejecuta cuando ya no queda nada por inferir.
;;;====================================================================
(deffunction describir-zona (?zona)
  (if (eq ?zona corazon)
      then "al corazon"
      else "a los vasos sanguineos"))

(defrule informe-con-diagnostico
  (declare (salience -10))
  (OAV (objeto ?p) (atributo es-un)       (valor paciente))
  (OAV (objeto ?p) (atributo diagnostico) (valor ?e))
  (OAV (objeto ?e) (atributo tipo)        (valor ?t))
  (OAV (objeto ?e) (atributo afecta-a)    (valor ?z))
  =>
  (printout t "El paciente " ?p " sufre " ?e ", enfermedad de tipo " ?t
              " que afecta " (describir-zona ?z) "." crlf))

(defrule informe-sin-diagnostico
  (declare (salience -10))
  (OAV (objeto ?p) (atributo es-un) (valor paciente))
  (not (OAV (objeto ?p) (atributo diagnostico)))
  =>
  (printout t "Al paciente " ?p " no se le ha asignado ningun diagnostico de enfermedad cardiovascular." crlf))
