CREATE DATABASE pizzeriaaa;
USE pizzeriaaa;
 
CREATE TABLE clientes (
  id      INT AUTO_INCREMENT PRIMARY KEY ,
  nombre          VARCHAR(100) NOT NULL,
  telefono        VARCHAR(20),
  email           VARCHAR(100),
  fecha_registro  DATE DEFAULT (CURRENT_DATE)
);
 
-- CATEGORIAS (pizza, panzarotti, bebida, postre, otro)
CREATE TABLE categorias (
  id  INT AUTO_INCREMENT PRIMARY KEY ,
  nombre        VARCHAR(50) NOT NULL
);
 
-- PRODUCTOS (pizzas, panzarottis, bebidas, postres...)
-- elaborado = 1 significa que se prepara en cocina (pizza, panzarotti)
-- elaborado = 0 significa que no se prepara (bebida, postre)
CREATE TABLE productos (
  id  INT AUTO_INCREMENT PRIMARY KEY ,
  nombre        VARCHAR(100) NOT NULL,
  precio        DECIMAL(10,2) NOT NULL,
  id_categoria  INT NOT NULL,
  elaborado     BIT(1) DEFAULT 1,
  FOREIGN KEY (id_categoria) REFERENCES categorias(id)
);
 
-- INGREDIENTES (tabla separada para normalizar)
CREATE TABLE ingredientes (
  id  INT AUTO_INCREMENT PRIMARY KEY ,
  nombre          VARCHAR(100) NOT NULL
);
 
-- QUÉ INGREDIENTES TIENE CADA PRODUCTO
CREATE TABLE producto_ingrediente (
  id_producto     INT NOT NULL,
  id_ingrediente  INT NOT NULL,
  cantidad        VARCHAR(50),
  PRIMARY KEY (id_producto, id_ingrediente),
  FOREIGN KEY (id_producto)    REFERENCES productos(id),
  FOREIGN KEY (id_ingrediente) REFERENCES ingredientes(id)
);
 
-- ADICIONES (extras que el cliente puede pedir: extra queso, salsas...)
CREATE TABLE adiciones (
  id    INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL,
  precio_extra  DECIMAL(10,2) DEFAULT 0.00
);
 
-- COMBOS (varios productos juntos a precio especial)
CREATE TABLE combos (
  id      INT AUTO_INCREMENT PRIMARY KEY ,
  nombre        VARCHAR(100) NOT NULL,
  precio_combo  DECIMAL(10,2) NOT NULL
);
 
-- QUÉ PRODUCTOS TRAE CADA COMBO
CREATE TABLE combo_producto (
  id_combo     INT NOT NULL,
  id_producto  INT NOT NULL,
  cantidad     INT DEFAULT 1,
  PRIMARY KEY (id_combo, id_producto),
  FOREIGN KEY (id_combo)    REFERENCES combos(id),
  FOREIGN KEY (id_producto) REFERENCES productos(id)
);
 
-- MENÚ (productos disponibles en un período)
CREATE TABLE menu (
  id       INT AUTO_INCREMENT PRIMARY KEY ,
  nombre        VARCHAR(100) NOT NULL,
  fecha_inicio  DATE NOT NULL,
  fecha_fin     DATE
);
 
-- QUÉ PRODUCTOS ESTÁN EN EL MENÚ
CREATE TABLE menu_producto (
  id_menu      INT NOT NULL,
  id_producto  INT NOT NULL,
  PRIMARY KEY (id_menu, id_producto),
  FOREIGN KEY (id_menu)     REFERENCES menu(id),
  FOREIGN KEY (id_producto) REFERENCES productos(id)
);
 
-- QUÉ COMBOS ESTÁN EN EL MENÚ
CREATE TABLE menu_combo (
  id_menu   INT NOT NULL,
  id_combo  INT NOT NULL,
  PRIMARY KEY (id_menu, id_combo),
  FOREIGN KEY (id_menu)  REFERENCES menu(id),
  FOREIGN KEY (id_combo) REFERENCES combos(id)
);
 
-- PEDIDOS (tipo: 'local' = comer aquí, 'recoger' = llevar)
CREATE TABLE pedidos (
  id    INT PRIMARY KEY AUTO_INCREMENT,
  id_cliente   INT NOT NULL,
  fecha_pedido DATETIME DEFAULT NOW(),
  tipo         ENUM('local','recoger') NOT NULL,
  total        DECIMAL(10,2) DEFAULT 0.00,
  FOREIGN KEY (id_cliente) REFERENCES clientes(id)
);
 
-- QUÉ PRODUCTOS TIENE CADA PEDIDO
CREATE TABLE pedido_producto (
  id_detalle   INT PRIMARY KEY AUTO_INCREMENT,
  id_pedido    INT NOT NULL,
  id_producto  INT NOT NULL,
  cantidad     INT DEFAULT 1,
  precio_unit  DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_pedido)   REFERENCES pedidos(id),
  FOREIGN KEY (id_producto) REFERENCES productos(id)
);
 
-- ADICIONES DE CADA PRODUCTO EN EL PEDIDO
-- (ej: la pizza del pedido 1 lleva extra queso)
CREATE TABLE pedido_producto_adicion (
  id_detalle  INT NOT NULL,
  id_adicion  INT NOT NULL,
  cantidad    INT DEFAULT 1,
  PRIMARY KEY (id_detalle, id_adicion),
  FOREIGN KEY (id_detalle) REFERENCES pedido_producto(id_detalle),
  FOREIGN KEY (id_adicion) REFERENCES adiciones(id)
);
 
-- QUÉ COMBOS TIENE CADA PEDIDO
CREATE TABLE pedido_combo (
  id  INT AUTO_INCREMENT PRIMARY KEY ,
  id_pedido        INT NOT NULL,
  id_combo         INT NOT NULL,
  cantidad         INT DEFAULT 1,
  precio_unit      DECIMAL(10,2) NOT NULL,
  FOREIGN KEY (id_pedido) REFERENCES pedidos(id),
  FOREIGN KEY (id_combo)  REFERENCES combos(id)
);

SELECT
    p.nombre,
    SUM(pp.cantidad) AS total_vendido
FROM pedido_producto pp
INNER JOIN productos p ON pp.id_producto = p.id
GROUP BY p.id, p.nombre
ORDER BY total_vendido DESC
LIMIT 3;

SELECT 
    c.nombre AS combo,
    SUM(pc.cantidad * pc.precio_unit) AS ingresos_totales
FROM pedido_combo pc
JOIN combos c
ON pc.id_combo = c.id
GROUP BY c.id, c.nombre
ORDER BY ingresos_totales DESC;

SELECT
    tipo,
    COUNT(*) AS total_pedidos
FROM pedidos
GROUP BY tipo;

SELECT
    a.nombre,
    SUM(ppa.cantidad) AS veces_solicitada
FROM pedido_producto_adicion ppa
JOIN adiciones a ON ppa.id_adicion = a.id
GROUP BY a.id, a.nombre
ORDER BY veces_solicitada DESC;


SELECT
    c.nombre AS categoria,
    SUM(pp.cantidad) AS total_vendidos
FROM pedido_producto pp
JOIN productos p
ON pp.id_producto = p.id
JOIN categorias c
ON p.id_categoria = c.id
GROUP BY c.id, c.nombre;

SELECT
    cl.nombre,
    AVG(pp.cantidad) AS promedio_pizzas
FROM clientes cl
JOIN pedidos pe
ON cl.id = pe.id_cliente
JOIN pedido_producto pp
ON pe.id = pp.id_pedido
JOIN productos pr
ON pp.id_producto = pr.id
JOIN categorias c
ON pr.id_categoria = c.id
WHERE c.nombre='Pizza'
GROUP BY cl.id, cl.nombre;



