import oracledb

# Datos de conexión a Oracle
DB_USER = "system"         
DB_PASSWORD = "Loquendo1" 
DB_DSN = "localhost:1521/XEPDB1" 

def probar_conexion():
    try:
        print("Conectando a la base de datos Oracle...")
        connection = oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)
        print("¡Conexión exitosa a VetCare!\n")

        cursor = connection.cursor()

        # CORRECCIÓN AQUÍ: Usar DB_TYPE_CURSOR en lugar de CURSOR
        ref_cursor = cursor.var(oracledb.DB_TYPE_CURSOR)

        print("Ejecutando el procedimiento sp_reporte_citas...\n")
        cursor.callproc("sp_reporte_citas", [ref_cursor])

        # Mostrar resultados
        print("--- Reporte de Citas ---")
        contador = 0
        
        # Recorrer el cursor de salida
        for fila in ref_cursor.getvalue():
            print(f"Cita: {fila[0]} | Mascota: {fila[1]} | Vet: {fila[2]} | Estado: {fila[5]}")
            contador += 1
            
        if contador == 0:
            print("No se encontraron citas registradas.")
            
    except oracledb.Error as e:
        print(f"\n[ERROR DE ORACLE]: {e}")
    except Exception as e:
        print(f"\n[ERROR GENERAL]: {e}")
    finally:
        if 'cursor' in locals():
            cursor.close()
        if 'connection' in locals():
            connection.close()
            print("\nConexión cerrada correctamente.")

if __name__ == "__main__":
    probar_conexion()
    input("\nPresiona ENTER para cerrar esta ventana...")