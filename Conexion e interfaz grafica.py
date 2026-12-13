import oracledb
import tkinter as tk
from tkinter import messagebox, ttk

# Datos de conexión
DB_USER = "system"         
DB_PASSWORD = "Loquendo1" 
DB_DSN = "localhost:1521/XEPDB1" 

# Función para probar solo la conexión
def probar_conexion():
    try:
        conexion = oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)
        messagebox.showinfo("Conexión Exitosa", "¡Python se conectó correctamente a la base de datos Oracle de VetCare!")
        conexion.close()
    except oracledb.Error as e:
        messagebox.showerror("Error de Conexión", f"No se pudo conectar:\n{e}")

# Función que conecta a Oracle y llena la tabla
def cargar_citas():
    try:
        conexion = oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)
        cursor = conexion.cursor()
        
        ref_cursor = cursor.var(oracledb.DB_TYPE_CURSOR)
        cursor.callproc("sp_reporte_citas", [ref_cursor])

        # Borrar datos anteriores de la tabla visual
        for fila in tabla.get_children():
            tabla.delete(fila)

        # Insertar los datos nuevos en la tabla visual
        contador = 0
        for fila in ref_cursor.getvalue():
            tabla.insert("", tk.END, values=(fila[0], fila[1], fila[2], fila[5]))
            contador += 1
            
        if contador == 0:
            messagebox.showinfo("Sin datos", "No hay citas registradas.")
            
    except oracledb.Error as e:
        messagebox.showerror("Error de Oracle", f"Fallo en la conexión:\n{e}")
    except Exception as e:
        messagebox.showerror("Error", f"Ocurrió un problema:\n{e}")
    finally:
        if 'cursor' in locals():
            cursor.close()
        if 'conexion' in locals():
            conexion.close()

# Función para cerrar el programa
def salir():
    ventana.destroy()

# Crear la ventana principal
ventana = tk.Tk()
ventana.title("VetCare - Reporte de Citas")
ventana.geometry("750x480")
ventana.config(padx=20, pady=20)

# Título de la ventana
tk.Label(ventana, text="Sistema Veterinaria VetCare", font=("Arial", 16, "bold")).pack(pady=10)

# Marco para agrupar los botones
frame_botones = tk.Frame(ventana)
frame_botones.pack(pady=10)

# Botón para probar la conexión
btn_probar = tk.Button(frame_botones, text="1. Probar Conexión a Oracle", bg="lightyellow", font=("Arial", 10, "bold"), command=probar_conexion)
btn_probar.grid(row=0, column=0, padx=10)

# Botón para ejecutar el reporte
btn_cargar = tk.Button(frame_botones, text="2. Cargar Reporte de Citas", bg="lightblue", font=("Arial", 10, "bold"), command=cargar_citas)
btn_cargar.grid(row=0, column=1, padx=10)

# Botón para salir (NUEVO)
btn_salir = tk.Button(frame_botones, text="3. Salir", bg="#ff6b6b", fg="white", font=("Arial", 10, "bold"), command=salir)
btn_salir.grid(row=0, column=2, padx=10)

# Configurar la tabla donde se verán los datos
columnas = ("id", "mascota", "veterinario", "estado")
tabla = ttk.Treeview(ventana, columns=columnas, show="headings", height=10)

tabla.heading("id", text="ID Cita")
tabla.heading("mascota", text="Mascota")
tabla.heading("veterinario", text="Veterinario")
tabla.heading("estado", text="Estado")

tabla.column("id", width=80, anchor="center")
tabla.column("mascota", width=200, anchor="center")
tabla.column("veterinario", width=200, anchor="center")
tabla.column("estado", width=150, anchor="center")

tabla.pack(fill=tk.BOTH, expand=True)

# Ejecutar la ventana
ventana.mainloop()