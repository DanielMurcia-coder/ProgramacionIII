defmodule Reserva do
    defstruct codigo: nil,
            fecha_reserva: nil,
            fecha_entrada: nil,
            total: 0,
            tipo_habitacion: nil,
            cliente: nil,
            habitaciones: []

    def nueva(attrs) do
    %Reserva{
        codigo: Map.get(attrs, :codigo),
        fecha_reserva: Map.get(attrs, :fecha_reserva, Date.utc_today()),
        fecha_entrada: Map.get(attrs, :fecha_entrada),
        total: Map.get(attrs, :total, 0),
        tipo_habitacion: Map.get(attrs, :tipo_habitacion),
        cliente: Map.get(attrs, :cliente),
        habitaciones: Map.get(attrs, :habitaciones, [])
    }
    end

    defstruct numero: nil, tipo: nil

    def nueva(numero, tipo) do
        %Habitacion{numero: numero, tipo: tipo}
    end

    def validar(%Reserva{fecha_entrada: nil}) do
    {:error, "Fecha de entrada es requerida"}
    end

    def validar(%Reserva{total: total}) when total <= 0 do
    {:error, "El total debe ser mayor a 0"}
    end

    def validar(%Reserva{cliente: nil}) do
    {:error, "El cliente es requerido"}
    end

    def validar(%Reserva{tipo_habitacion: nil}) do
    {:error, "El tipo de habitación es requerido"}
    end

    def validar(reserva) do
    {:ok, reserva}
    end

    # Convierte una reserva a una línea CSV (solo datos principales)
    def to_csv_line(%Reserva{
        codigo: codigo,
        fecha_reserva: fecha_reserva,
        fecha_entrada: fecha_entrada,
        total: total,
        tipo_habitacion: tipo_habitacion,
        cliente: cliente
        }) do
    [
        codigo,
        Date.to_iso8601(fecha_reserva),
        Date.to_iso8601(fecha_entrada),
        to_string(total),
        tipo_habitacion,
        cliente
    ]
    |> Enum.join(",")
    end

    # Guarda una reserva en el archivo CSV
    def guardar_en_csv(reserva, archivo \\ "reservas.csv") do
    linea = to_csv_line(reserva)
    File.write(archivo, linea <> "\n", [:append, :utf8])
    end  
    # Crea una reserva interactiva con entrada del usuario
    def registrar_reserva do
    IO.puts("\n=== Registro de Nueva Reserva ===")

    codigo = Util.ingresar("Código de reserva: ", :texto)
    cliente = Util.ingresar("Nombre del cliente: ", :texto)
    tipo_habitacion = Util.ingresar("Tipo de habitación (Sencilla/Doble): ", :texto)
    total = Util.ingresar("Total ($): ", :entero)

    IO.puts("Fecha de entrada (formato: YYYY-MM-DD)")
    fecha_entrada_str = Util.ingresar("Ej: 2025-06-15: ", :texto)
    fecha_entrada = case Date.from_iso8601(fecha_entrada_str) do
        {:ok, date} -> date
        {:error, _} ->
        IO.puts("Fecha inválida. Usando hoy.")
        Date.utc_today()
    end

    # Crear lista de habitaciones (simplificado: una sola habitación)
    num_hab = Util.ingresar("Número de habitación: ", :entero)
    habitacion = Habitacion.nueva(num_hab, tipo_habitacion)
    habitaciones = [habitacion]

    reserva = nueva(%{
        codigo: codigo,
        fecha_entrada: fecha_entrada,
        total: total,
        tipo_habitacion: tipo_habitacion,
        cliente: cliente,
        habitaciones: habitaciones
    })

    case validar(reserva) do
        {:ok, r} ->
        guardar_en_csv(r)
        IO.puts("\n Reserva guardada exitosamente en reservas.csv")
        r
        {:error, msg} ->
        IO.puts("\n Error al crear la reserva: #{msg}")
        nil
    end
    end 

    # Función principal para ejecutar el registro de reserva
    def main do
    IO.puts("Sistema de Gestión de Reservas")
    registrar_reserva()
    end
end
Reserva.main
