using System;
using System.ComponentModel;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("PC Optimizer")]
[assembly: AssemblyProduct("PC Optimizer")]
[assembly: AssemblyDescription("Lanzador de PC Optimizer (optimizador de Windows para gaming)")]
[assembly: AssemblyVersion("8.0.0.0")]
[assembly: AssemblyFileVersion("8.0.0.0")]

// Lanzador de un solo archivo: lleva PCOptimizer.ps1 adentro, lo deja en
// %LOCALAPPDATA%\PCOptimizer y lo abre como administrador sin ventana de consola.
static class Program
{
    const string ScriptName = "PCOptimizer.ps1";

    [STAThread]
    static void Main()
    {
        try
        {
            string dir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "PCOptimizer");
            Directory.CreateDirectory(dir);
            string ps1 = Path.Combine(dir, ScriptName);

            byte[] data;
            using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream(ScriptName))
            {
                if (s == null) throw new InvalidOperationException("Falta " + ScriptName + " dentro del ejecutable.");
                data = new byte[s.Length];
                int read = 0;
                while (read < data.Length)
                {
                    int n = s.Read(data, read, data.Length - read);
                    if (n <= 0) break;
                    read += n;
                }
            }

            // solo reescribe si cambio (asi una version nueva del .exe actualiza el script)
            bool write = true;
            if (File.Exists(ps1))
            {
                try
                {
                    byte[] cur = File.ReadAllBytes(ps1);
                    if (cur.Length == data.Length)
                    {
                        write = false;
                        for (int i = 0; i < cur.Length; i++) { if (cur[i] != data[i]) { write = true; break; } }
                    }
                }
                catch { }
            }
            if (write) File.WriteAllBytes(ps1, data);

            ProcessStartInfo psi = new ProcessStartInfo();
            psi.FileName = "powershell.exe";
            psi.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File \"" + ps1 + "\"";
            psi.WorkingDirectory = dir;
            psi.UseShellExecute = true;
            psi.Verb = "runas";
            psi.WindowStyle = ProcessWindowStyle.Hidden;
            try { Process.Start(psi); }
            catch (Win32Exception) { /* el usuario cancelo el aviso de administrador */ }
        }
        catch (Exception ex)
        {
            MessageBox.Show("No se pudo iniciar PC Optimizer:\n\n" + ex.Message, "PC Optimizer", MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }
}
