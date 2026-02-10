-- Creación de la Base de Datos
CREATE DATABASE IF NOT EXISTS SonicWave_DB;
USE SonicWave_DB;

-- ==========================================
-- 1. ESTRUCTURA ORGANIZACIONAL Y USUARIOS
-- ==========================================

CREATE TABLE Roles (
    rol_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_rol VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(255)
);

CREATE TABLE Empleados (
    empleado_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    telefono VARCHAR(20),
    rol_id INT,
    fecha_contratacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rol_id) REFERENCES Roles(rol_id)
);

CREATE TABLE Clientes (
    cliente_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    telefono VARCHAR(20),
    fecha_registro DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Direcciones (
    direccion_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    calle VARCHAR(255) NOT NULL,
    ciudad VARCHAR(100) NOT NULL,
    codigo_postal VARCHAR(20) NOT NULL,
    pais VARCHAR(50) NOT NULL,
    tipo ENUM('Envio', 'Facturacion') DEFAULT 'Envio',
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id) ON DELETE CASCADE
);

-- ==========================================
-- 2. CATÁLOGO DE PRODUCTOS (AUDÍFONOS)
-- ==========================================

CREATE TABLE Proveedores (
    proveedor_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_empresa VARCHAR(150) NOT NULL,
    contacto_nombre VARCHAR(100),
    telefono VARCHAR(20),
    email VARCHAR(150)
);

CREATE TABLE Categorias (
    categoria_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL, 
    descripcion TEXT
);

CREATE TABLE Productos (
    producto_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    sku VARCHAR(50) UNIQUE NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10, 2) NOT NULL,
    categoria_id INT,
    proveedor_id INT,
    imagen_url VARCHAR(255),
    activo BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (categoria_id) REFERENCES Categorias(categoria_id),
    FOREIGN KEY (proveedor_id) REFERENCES Proveedores(proveedor_id)
);

CREATE TABLE Specs_Tecnicas (
    spec_id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT UNIQUE,
    impedancia VARCHAR(50),     
    frecuencia VARCHAR(50),      
    tipo_conexion ENUM('Cableado', 'Bluetooth', 'Hibrido'),
    duracion_bateria VARCHAR(50),
    cancelacion_ruido BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (producto_id) REFERENCES Productos(producto_id) ON DELETE CASCADE
);

-- ==========================================
-- 3. LOGÍSTICA E INVENTARIO
-- ==========================================

CREATE TABLE Almacenes (
    almacen_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(255)
);

CREATE TABLE Inventario (
    inventario_id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT,
    almacen_id INT,
    stock_actual INT DEFAULT 0,
    stock_minimo INT DEFAULT 5,
    ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (producto_id) REFERENCES Productos(producto_id),
    FOREIGN KEY (almacen_id) REFERENCES Almacenes(almacen_id),
    UNIQUE(producto_id, almacen_id)
);

-- ==========================================
-- 4. VENTAS Y PEDIDOS
-- ==========================================

CREATE TABLE Estados_Pedido (
    estado_id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_estado VARCHAR(50) NOT NULL
);

CREATE TABLE Pedidos (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT,
    fecha_pedido DATETIME DEFAULT CURRENT_TIMESTAMP,
    total DECIMAL(10, 2) NOT NULL,
    estado_id INT DEFAULT 1,
    direccion_envio_id INT,
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id),
    FOREIGN KEY (estado_id) REFERENCES Estados_Pedido(estado_id),
    FOREIGN KEY (direccion_envio_id) REFERENCES Direcciones(direccion_id)
);

CREATE TABLE Detalle_Pedido (
    detalle_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT,
    producto_id INT,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    subtotal DECIMAL(10, 2) GENERATED ALWAYS AS (cantidad * precio_unitario) STORED,
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id) ON DELETE CASCADE,
    FOREIGN KEY (producto_id) REFERENCES Productos(producto_id)
);

-- ==========================================
-- 5. FACTURACIÓN Y ENVÍOS
-- ==========================================

CREATE TABLE Pagos (
    pago_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT,
    metodo_pago ENUM('Tarjeta', 'PayPal', 'Transferencia', 'Crypto'),
    monto DECIMAL(10, 2) NOT NULL,
    fecha_pago DATETIME DEFAULT CURRENT_TIMESTAMP,
    estado_pago ENUM('Aprobado', 'Rechazado', 'Pendiente') DEFAULT 'Pendiente',
    transaccion_ref VARCHAR(100),
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id)
);

CREATE TABLE Envios (
    envio_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT UNIQUE,
    paqueteria VARCHAR(100),
    numero_guia VARCHAR(100),
    fecha_despacho DATETIME,
    fecha_entrega_estimada DATE,
    costo_envio DECIMAL(10, 2),
    FOREIGN KEY (pedido_id) REFERENCES Pedidos(pedido_id)
);

CREATE TABLE Resenas (
    resena_id INT AUTO_INCREMENT PRIMARY KEY,
    producto_id INT,
    cliente_id INT,
    calificacion TINYINT CHECK (calificacion BETWEEN 1 AND 5),
    comentario TEXT,
    fecha DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (producto_id) REFERENCES Productos(producto_id),
    FOREIGN KEY (cliente_id) REFERENCES Clientes(cliente_id)
);

-- Inserción de Estados
INSERT INTO Estados_Pedido (nombre_estado) VALUES 
('Pendiente'), 
('Procesando'), 
('Enviado'), 
('Entregado'), 
('Cancelado');