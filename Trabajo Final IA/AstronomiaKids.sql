-- Crear base de dato
/* =====================
   TABLAS DE USUARIOS
   ===================== */

-- Tabla de usuarios (niños, padres, maestros)
CREATE TABLE Usuarios (
    ID_Usuario INT PRIMARY KEY IDENTITY(1,1),
    Nickname NVARCHAR(50) NOT NULL,
    Edad INT CHECK (Edad BETWEEN 4 AND 18), -- rango para niños
    Rol NVARCHAR(20) CHECK (Rol IN ('Nino','Padre','Maestro','Admin')) NOT NULL,
    Email NVARCHAR(100) NULL, -- solo padres/maestros
    FechaRegistro DATETIME DEFAULT GETDATE()
);

-- Relación entre niño y padre/maestro
CREATE TABLE Relacion_Usuario (
    ID_Relacion INT PRIMARY KEY IDENTITY(1,1),
    ID_Nino INT NOT NULL,
    ID_Adulto INT NOT NULL,
    TipoRelacion NVARCHAR(20) CHECK (TipoRelacion IN ('Padre','Madre','Profesor')),
    FOREIGN KEY (ID_Nino) REFERENCES Usuarios(ID_Usuario),
    FOREIGN KEY (ID_Adulto) REFERENCES Usuarios(ID_Usuario)
);

/* =====================
   TABLAS DE CONTENIDO
   ===================== */

CREATE TABLE Categorias (
    ID_Categoria INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(50) NOT NULL
);

CREATE TABLE Contenidos (
    ID_Contenido INT PRIMARY KEY IDENTITY(1,1),
    Titulo NVARCHAR(200) NOT NULL,
    Texto NVARCHAR(MAX) NOT NULL,
    Nivel NVARCHAR(20) CHECK (Nivel IN ('Basico','Intermedio')),
    ID_Categoria INT,
    FechaPublicacion DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ID_Categoria) REFERENCES Categorias(ID_Categoria)
);

CREATE TABLE Glosario (
    ID_Termino INT PRIMARY KEY IDENTITY(1,1),
    Palabra NVARCHAR(50) NOT NULL,
    Definicion NVARCHAR(300) NOT NULL
);

/* =====================
   TABLAS DE ACTIVIDADES
   ===================== */

CREATE TABLE Quizzes (
    ID_Pregunta INT PRIMARY KEY IDENTITY(1,1),
    Pregunta NVARCHAR(300) NOT NULL,
    OpcionA NVARCHAR(200),
    OpcionB NVARCHAR(200),
    OpcionC NVARCHAR(200),
    OpcionD NVARCHAR(200),
    RespuestaCorrecta CHAR(1) CHECK (RespuestaCorrecta IN ('A','B','C','D')),
    ID_Categoria INT,
    FOREIGN KEY (ID_Categoria) REFERENCES Categorias(ID_Categoria)
);

CREATE TABLE Juegos (
    ID_Juego INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(300),
    Enlace NVARCHAR(200),
    PuntosOtorga INT DEFAULT 10
);

/* =====================
   TABLAS DE PROGRESO
   ===================== */

CREATE TABLE Progreso (
    ID_Progreso INT PRIMARY KEY IDENTITY(1,1),
    ID_Usuario INT NOT NULL,
    ID_Contenido INT NULL,
    ID_Pregunta INT NULL,
    ID_Juego INT NULL,
    Puntaje INT DEFAULT 0,
    Fecha DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ID_Usuario) REFERENCES Usuarios(ID_Usuario),
    FOREIGN KEY (ID_Contenido) REFERENCES Contenidos(ID_Contenido),
    FOREIGN KEY (ID_Pregunta) REFERENCES Quizzes(ID_Pregunta),
    FOREIGN KEY (ID_Juego) REFERENCES Juegos(ID_Juego)
);

CREATE TABLE Logros (
    ID_Logro INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100),
    Descripcion NVARCHAR(300),
    Icono NVARCHAR(200) NULL
);

CREATE TABLE Usuario_Logros (
    ID_Usuario INT,
    ID_Logro INT,
    FechaObtenido DATETIME DEFAULT GETDATE(),
    PRIMARY KEY (ID_Usuario, ID_Logro),
    FOREIGN KEY (ID_Usuario) REFERENCES Usuarios(ID_Usuario),
    FOREIGN KEY (ID_Logro) REFERENCES Logros(ID_Logro)
);

/* =====================
   TABLAS DE MULTIMEDIA
   ===================== */

CREATE TABLE Multimedia (
    ID_Media INT PRIMARY KEY IDENTITY(1,1),
    Tipo NVARCHAR(20) CHECK (Tipo IN ('Imagen','Video','Modelo3D')),
    Ruta NVARCHAR(200) NOT NULL,
    Descripcion NVARCHAR(200) NULL,
    ID_Contenido INT,
    FOREIGN KEY (ID_Contenido) REFERENCES Contenidos(ID_Contenido)
);

/* =====================
   TABLAS DE COMENTARIOS (OPCIONAL)
   ===================== */

CREATE TABLE Comentarios (
    ID_Comentario INT PRIMARY KEY IDENTITY(1,1),
    ID_Usuario INT NOT NULL,
    ID_Contenido INT NOT NULL,
    Texto NVARCHAR(500) NOT NULL,
    Fecha DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (ID_Usuario) REFERENCES Usuarios(ID_Usuario),
    FOREIGN KEY (ID_Contenido) REFERENCES Contenidos(ID_Contenido)
);
CREATE TABLE Usuarios (
    ID_Usuario INT PRIMARY KEY IDENTITY(1,1),
    Nickname NVARCHAR(50) NOT NULL UNIQUE,
    Edad INT CHECK (Edad BETWEEN 4 AND 18),
    Rol NVARCHAR(20) CHECK (Rol IN ('Nino','Padre','Maestro','Admin')) NOT NULL,
    Email NVARCHAR(100) NULL, -- opcional, sobre todo para padres/maestros
    PasswordHash NVARCHAR(200) NOT NULL, -- contraseña cifrada (ej: SHA256 o bcrypt)
    FechaRegistro DATETIME DEFAULT GETDATE()
    PasswordHash NVARCHAR(200) NOT NULL;
);
