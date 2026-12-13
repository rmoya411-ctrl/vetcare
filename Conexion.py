import oracledb

# Datos de conexión a Oracle
DB_USER = "system"         
DB_PASSWORD = "Loquendo1" 
DB_DSN = "localhost:1521/XEPDB1" 

def probar_conexion():
    try:
        print("Conectando a la base de datos Oracle...")
        # Crear la conexión
        connection = oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)
        print("¡Conexión exitosa a VetCare!\n")

        cursor = connection.cursor()

        # Crear el cursor de salida para el procedimiento
        ref_cursor = cursor.var(oracledb.CURSOR)

        # Llamar al PROCEDIMIENTO ALMACENADO (sin SELECT directo)
        cursor.callproc("sp_reporte_citas", [ref_cursor])

        # Mostrar resultados devueltos por el procedimiento
        print("--- Reporte de Citas ---")
        for fila in ref_cursor:
            # fila[0]=IdCita, fila[1]=Mascota, fila[2]=Veterinario, fila[3]=FechaHora, fila[4]=Motivo, fila[5]=Estado
            print(f"Cita: {fila[0]} | Mascota: {fila[1]} | Vet: {fila[2]} | Estado: {fila[5]}")
            
    except oracledb.Error as e:
        print(f"Error en la conexión: {e}")
    finally:
        if 'cursor' in locals():
            cursor.close()
        if 'connection' in locals():
            connection.close()
            print("\nConexión cerrada correctamente.")

if __name__ == "__main__":
    probar_conexion()
    input("\nPresiona Enter para cerrar...")  
