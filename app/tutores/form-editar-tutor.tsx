// El formulario escucha eventos y guarda su estado en el navegador.
"use client";

import { ORPCError } from "@orpc/client";
import { useRouter } from "next/navigation";
import { type SubmitEvent, useState } from "react";
import { rpc } from "@/lib/rpc";

// La página entrega el ID del tutor y el nombre que figura en la base.
type Props = { id: string; nombreActual: string };

export function FormEditarTutor({ id, nombreActual }: Props) {
  const router = useRouter(); // Permite volver a pedir la lista al servidor.
  const [error, setError] = useState(""); // Texto que mostramos si falla el guardado.
  const [guardando, setGuardando] = useState(false); // Desactiva el botón durante el pedido.

  async function guardar(evento: SubmitEvent<HTMLFormElement>) {
    evento.preventDefault(); // Evita que el navegador envíe el formulario y recargue la página.
    const valor = new FormData(evento.currentTarget).get("fullName"); // Lee lo escrito en el campo.
    const fullName = typeof valor === "string" ? valor.trim() : ""; // Quita espacios de los extremos.

    // También se considera vacío un nombre compuesto solo por espacios.
    if (fullName.length < 2) {
      setError("Ingresá un nombre de al menos dos caracteres.");
      return;
    }

    setError(""); // Limpia el aviso del intento anterior.
    setGuardando(true);

    try {
      // Enviamos el ID y el nombre nuevo. El servidor obtiene la clínica de la sesión.
      await rpc.patients.editarTutor({ id, fullName });
      router.refresh(); // Si se guardó, vuelve a leer la lista desde el servidor.
    } catch (error) {
      // Mostramos el mensaje previsto para NOT_FOUND y uno genérico para otros fallos.
      setError(
        error instanceof ORPCError && error.code === "NOT_FOUND"
          ? error.message
          : "No se pudo guardar el cambio.",
      );
    } finally {
      setGuardando(false); // Habilita el botón tanto si se guardó como si hubo un error.
    }
  }

  return (
    <form onSubmit={guardar}>
      {/* La etiqueta identifica la fila y el campo arranca con el nombre guardado. */}
      <label>
        Editar nombre de {nombreActual}{" "}
        <input className="border" name="fullName" defaultValue={nombreActual} required maxLength={100} />
      </label>{" "}
      <button type="submit" className="border px-2" disabled={guardando}>
        {guardando ? "Guardando…" : "Guardar cambio"}
      </button>
      {/* El aviso aparece solo si hay un error y se anuncia a lectores de pantalla. */}
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
