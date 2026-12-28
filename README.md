## Opción 1: Usar solo el Optimizador (rápido, sin playbook)

Abrí **PowerShell como Administrador** y pegá este comando:

```powershell
irm [https://raw.githubusercontent.com/matiashrb/pc-optimizer/main/run.ps1](https://raw.githubusercontent.com/matiashrb/pc-optimizer/main/run.ps1) | iex
```

Descarga la última versión del panel y lo abre automáticamente sin instalar nada extra.

---

## Opción 2: Instalar el Playbook completo (AME Wizard)

Incluye limpieza profunda, permisos máximos de administrador, desactivación completa de Windows Defender en Modo Seguro y el panel instalado en el Escritorio.

1. Descargá **`PCOptimizer Playbook.apbx`** desde la última versión:
   👉 **[Descargar Playbook (última versión)](https://github.com/matiashrb/pc-optimizer/releases/latest)**
2. Abrí **AME Wizard** y arrastrá el archivo `.apbx` adentro.
3. Seguí los pasos en pantalla y dejá que reinicie automáticamente.
