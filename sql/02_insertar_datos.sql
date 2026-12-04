-- DATOS SINTETICOS. MariaDB 10.4. Ejecutar UNA SOLA VEZ sobre tablas vacias.
USE tayrona_reservas;
START TRANSACTION;

-- Tabla auxiliar temporal: numeros del 1 al 1000
CREATE TEMPORARY TABLE numeros (n INT PRIMARY KEY);
INSERT INTO numeros(n)
SELECT unidades.d + decenas.d*10 + centenas.d*100 + 1
FROM (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) unidades
CROSS JOIN (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) decenas
CROSS JOIN (SELECT 0 d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) centenas;

-- 50 sectores simulados: NO representan sectores oficiales.
INSERT INTO sector(nombre,descripcion,activo)
SELECT CONCAT('Sector simulado ',LPAD(n,3,'0')),
       'Sector academico ficticio para pruebas',1
FROM numeros WHERE n<=50;

-- 50 documentos de fuente completamente simulados.
INSERT INTO fuente_capacidad(referencia,fecha_publicacion,observaciones)
SELECT CONCAT('FUENTE-SIM-',LPAD(n,3,'0')),
 DATE_ADD('2026-01-01',INTERVAL (n-1) DAY),
 'Documento sintetico; no es una autorizacion oficial'
FROM numeros WHERE n<=50;

-- 50 capacidades, una por sector, vigentes durante 2027.
INSERT INTO capacidad_sector(id_sector,id_fuente,capacidad,fecha_inicio,fecha_fin)
SELECT s.id_sector,f.id_fuente,100 + (s.id_sector % 10)*25,
 '2027-01-01','2027-12-31'
FROM sector s JOIN fuente_capacidad f ON f.id_fuente=s.id_sector;

-- 1500 cupos diarios: 50 sectores por 30 dias.
INSERT INTO cupo_diario(id_sector,id_capacidad,fecha,capacidad_autorizada)
SELECT cs.id_sector,cs.id_capacidad,
 DATE_ADD('2027-01-01',INTERVAL (n.n-1) DAY),cs.capacidad
FROM capacidad_sector cs CROSS JOIN numeros n WHERE n.n<=30;

-- 50 estados: solo 3 operativos; otros 47 son etiquetas de ensayo.
-- Los estados de ensayo NO ocupan cupos y NO se asignan a reservas.
INSERT INTO estado_reserva(nombre,ocupa_cupo,descripcion)
VALUES ('ACTIVA',1,'Estado operativo: reserva que ocupa cupo'),
 ('CANCELADA',0,'Estado operativo: reserva cancelada'),
 ('VENCIDA',0,'Estado operativo: reserva vencida');
INSERT INTO estado_reserva(nombre,ocupa_cupo,descripcion)
SELECT CONCAT('PRUEBA_',LPAD(n,2,'0')),0,
 'Etiqueta sintetica para pruebas; no usar operativamente'
FROM numeros WHERE n<=47;

-- 50 categorias ficticias, una de ellas exenta.
INSERT INTO categoria_tarifa(nombre,descripcion)
SELECT CONCAT('Categoria simulada ',LPAD(n,2,'0')),
 'Categoria academica sin equivalencia oficial'
FROM numeros WHERE n<=50;

-- 50 tarifas, vigentes durante 2027.
INSERT INTO tarifa(id_categoria,importe,fecha_inicio,fecha_fin)
SELECT id_categoria,CASE WHEN id_categoria=50 THEN 0 ELSE 10000+id_categoria*500 END,
 '2027-01-01','2027-12-31' FROM categoria_tarifa;

-- 50 cierres simulados, uno por sector, en febrero (fuera de enero).
INSERT INTO cierre(fecha_inicio,fecha_fin,motivo)
SELECT DATE_ADD('2027-02-01',INTERVAL (n-1) DAY),
 DATE_ADD('2027-02-01',INTERVAL (n-1) DAY),
 CONCAT('Cierre ficticio de ensayo ',n)
FROM numeros WHERE n<=50;
INSERT INTO cierre_sector(id_cierre,id_sector)
SELECT id_cierre,id_cierre FROM cierre;

-- 500 reservas: fechas enero 2027, 10 por sector, 2 cupos cada una.
-- Se utilizan solo estados operativos: 80% activas, 10% canceladas, 10% vencidas.
INSERT INTO reserva(codigo,id_cupo,id_estado,id_tarifa,cantidad,fecha_reserva)
SELECT CONCAT('TAY-SIM-',LPAD(n.n,6,'0')),
 cd.id_cupo,
 CASE WHEN MOD(n.n,10)=0 THEN 2 WHEN MOD(n.n,10)=1 THEN 3 ELSE 1 END,
 s.id_sector,2,'2026-12-15 10:00:00'
FROM numeros n
JOIN sector s ON s.id_sector=FLOOR((n.n-1)/10)+1
JOIN cupo_diario cd ON cd.id_sector=s.id_sector
 AND cd.fecha=DATE_ADD('2027-01-01',INTERVAL MOD(n.n-1,10) DAY)
WHERE n.n<=500;

-- 400 ingresos: solo reservas activas, uno por reserva, 1 cupo utilizado.
INSERT INTO ingreso(id_reserva,cantidad,fecha_ingreso)
SELECT r.id_reserva,1,TIMESTAMP(cd.fecha,'09:00:00')
FROM reserva r JOIN estado_reserva e ON e.id_estado=r.id_estado
JOIN cupo_diario cd ON cd.id_cupo=r.id_cupo
WHERE e.nombre='ACTIVA';

-- 500 pagos sinteticos: los cancelados y vencidos quedan PENDIENTES.
INSERT INTO pago(id_reserva,importe,fecha_pago,estado)
SELECT r.id_reserva,
 CASE WHEN e.nombre='ACTIVA' THEN r.cantidad*t.importe ELSE 0 END,
 '2026-12-15 11:00:00',
 CASE WHEN e.nombre='ACTIVA' THEN 'CONFIRMADO' ELSE 'PENDIENTE' END
FROM reserva r JOIN estado_reserva e ON e.id_estado=r.id_estado
JOIN tarifa t ON t.id_tarifa=r.id_tarifa;

COMMIT;

-- Recuento exacto por tabla (no TABLE_ROWS, que es estimado).
SELECT 'sector' tabla,COUNT(*) total FROM sector UNION ALL
SELECT 'fuente_capacidad',COUNT(*) FROM fuente_capacidad UNION ALL
SELECT 'capacidad_sector',COUNT(*) FROM capacidad_sector UNION ALL
SELECT 'cupo_diario',COUNT(*) FROM cupo_diario UNION ALL
SELECT 'estado_reserva',COUNT(*) FROM estado_reserva UNION ALL
SELECT 'categoria_tarifa',COUNT(*) FROM categoria_tarifa UNION ALL
SELECT 'tarifa',COUNT(*) FROM tarifa UNION ALL
SELECT 'reserva',COUNT(*) FROM reserva UNION ALL
SELECT 'cierre',COUNT(*) FROM cierre UNION ALL
SELECT 'cierre_sector',COUNT(*) FROM cierre_sector UNION ALL
SELECT 'ingreso',COUNT(*) FROM ingreso UNION ALL
SELECT 'pago',COUNT(*) FROM pago;
