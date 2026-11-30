# Sistema de Control de Asistencia a Charlas — UNSAAC (CC Talks)

Aplicación móvil desarrollada en **Flutter** bajo **Clean Architecture** con soporte **Offline-First (SQLite)**, lectura inicial desde catálogo **CSV (`assets/charlas_cc_unsaac.csv`)**, generación/escaneo de **códigos QR dinámicos** y gestión de comprobantes en PDF/imagen.

- **Estudiante:** Jhoel Alex Luicho Quispe
- **Código:** 224871
- **Escuela Profesional:** Ingeniería Informática y de Sistemas — UNSAAC
- **Asignatura:** Desarrollo de Software II (Semestre 2026-2)

## Arquitectura del Proyecto

```text
lib/
├── core/           # Constantes, tema Material 3, SQLite singleton y monitor de red
├── domain/         # Entidades puras (Usuario, Charla, Asistencia) y contratos de repositorio
├── data/           # Modelos, SQLite DataSource, parser CSV y cliente REST/JSON
└── presentation/   # Providers (estado) y pantallas para Docente y Estudiante