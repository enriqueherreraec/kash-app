# Kash App 💸

KASH App es una aplicación móvil desarrollada en Flutter que permite registrar y administrar gastos personales de forma rápida, organizada y sencilla. El sistema permite almacenar información financiera localmente mediante SQLite, facilitando el control económico del usuario incluso sin conexión a internet.

---

# 📱 Descripción del proyecto

La aplicación fue diseñada con el objetivo de ayudar a los usuarios a organizar sus gastos diarios mediante herramientas simples de registro, visualización y análisis financiero. El sistema permite crear categorías personalizadas, registrar montos, visualizar estadísticas y consultar historiales de gastos dentro de una interfaz intuitiva y moderna.

El proyecto utiliza Flutter como framework principal para el desarrollo multiplataforma y SQLite como sistema de persistencia local de datos.

---

# ✨ Funcionalidades principales

- Registro de gastos personales
- Gestión de categorías
- Edición de registros
- Eliminación de gastos
- Visualización de estadísticas financieras
- Almacenamiento offline mediante SQLite
- Interfaz moderna e intuitiva
- Historial de movimientos registrados
- Clasificación de gastos por categorías
- Visualización gráfica de información financiera

---

# 🛠 Tecnologías utilizadas

| Tecnología | Descripción |
|---|---|
| Flutter | Framework principal de desarrollo |
| Dart | Lenguaje de programación |
| SQLite | Base de datos local |
| sqflite | Manejo de SQLite en Flutter |
| fl_chart | Generación de gráficos estadísticos |
| intl | Formato de fechas y localización |

---

# 📂 Estructura del proyecto

```bash
lib/
├── screens/
│   ├── home_screen.dart
│   ├── expenses_screen.dart
│   ├── add_expense_screen.dart
│   ├── categories_screen.dart
│   └── stats_screen.dart
│
├── utils/
│   └── category_style.dart
│
└── main.dart
```

---

# ⚙️ Instalación y ejecución

## 1. Clonar el repositorio

```bash
git clone https://github.com/enriqueherreraec/kash-app.git
```

---

## 2. Ingresar al proyecto

```bash
cd kash-app
```

---

## 3. Instalar dependencias

```bash
flutter pub get
```

---

## 4. Ejecutar la aplicación

```bash
flutter run
```

---

# 🗄 Base de datos

La aplicación utiliza SQLite como sistema de almacenamiento local, permitiendo guardar la información financiera directamente en el dispositivo móvil sin necesidad de conexión a internet.

## Tablas principales

### expenses

Almacena la información de los gastos registrados.

| Campo | Tipo |
|---|---|
| id | INTEGER |
| title | TEXT |
| amount | REAL |
| category | TEXT |
| date | TEXT |

---

### categories

Almacena las categorías personalizadas del sistema.

| Campo | Tipo |
|---|---|
| id | INTEGER |
| name | TEXT |
| icon | TEXT |
| color | INTEGER |

---

# 📊 Módulos del sistema

| Módulo | Función |
|---|---|
| Inicio | Visualización general del sistema |
| Registro | Ingreso de gastos |
| Categorías | Gestión de categorías |
| Estadísticas | Visualización gráfica |
| Historial | Consulta de registros almacenados |

---

# 📈 Estadísticas

El sistema incorpora gráficos estadísticos para representar visualmente la distribución de gastos por categorías y facilitar el análisis financiero del usuario.

Las estadísticas permiten:

- Identificar categorías con mayor gasto
- Visualizar distribución financiera
- Consultar comportamiento mensual
- Mejorar el control económico personal

---

# 🎯 Objetivo del proyecto

Desarrollar una aplicación móvil que permita registrar, organizar y visualizar gastos personales mediante una interfaz sencilla y almacenamiento local, facilitando el control financiero del usuario.

---

# 🚀 Características técnicas

- Desarrollo multiplataforma
- Persistencia local con SQLite
- Navegación entre pantallas
- Interfaz responsiva
- Gestión dinámica de categorías
- Integración de gráficos estadísticos
- Validaciones de formularios
- Arquitectura organizada por pantallas

---

# 📄 Licencia

Proyecto desarrollado con fines académicos y educativos.
