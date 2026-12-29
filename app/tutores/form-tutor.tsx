// Este componente escucha el envío del formulario en el navegador.
"use client";

import { useRouter } from "next/navigation";
// `type` importa SubmitEvent solo para el chequeo de TypeScript.
import { type SubmitEvent, useState } from "react";
import { rpc } from "@/lib/rpc";

// Formulario de alta. El usuario escribe el nombre y oRPC lo envía al servidor.
export function FormTutor() {
  const router = useRouter(); // Da acceso a refresh() para volver a pedir la lista.
  const [error, setError] = useState(""); // El texto empieza vacío. setError lo actualiza.

  // El evento de envío trae una referencia al formulario donde registramos onSubmit.
  async function guardar(evento: SubmitEvent<HTMLFormElement>) {
    evento.preventDefault(); // Cancela el envío normal del navegador.
    const formulario = evento.currentTarget; // Es el elemento <form> de abajo.
    const datos = new FormData(formulario); // El navegador reúne los campos por su atributo name.
    const fullName = datos.get("fullName"); // Lee el campo name="fullName".

    // get() puede devolver texto, un archivo o null. Para el alta necesitamos texto.
    if (typeof fullName !== "string") {
      setError("Ingresá el nombre del tutor.");
      return;
    }

    setError(""); // Borra el aviso del intento anterior.

    try {
      // Envía el nombre a oRPC y espera la validación y el guardado del servidor.
      await rpc.patients.crearTutor({ fullName });
      formulario.reset(); // Restablece el campo a su valor inicial vacío.
      router.refresh(); // Vuelve a leer la lista para mostrar el alta.
    } catch {
      // Si el pedido falla, conserva lo escrito y muestra el aviso.
      setError("No se pudo guardar. Revisá el nombre.");
    }
  }

  return (
    <form onSubmit={guardar}>
      {/* htmlFor conecta la etiqueta con el id. name es la clave que lee FormData. */}
      <label htmlFor="fullName">Nombre del tutor: </label>
      <input className="border" id="fullName" name="fullName" required minLength={2} maxLength={100} />
      <button type="submit" className="border px-2">Guardar</button>
      {/* Muestra el aviso solo cuando hay un mensaje. */}
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
