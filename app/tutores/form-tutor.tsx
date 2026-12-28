"use client";

import { useRouter } from "next/navigation";
import { type FormEvent, useState } from "react";
import { rpc } from "@/lib/rpc";

export function FormTutor() {
  const router = useRouter();
  const [error, setError] = useState("");

  async function guardar(evento: FormEvent<HTMLFormElement>) {
    evento.preventDefault(); // que el navegador no recargue la página
    const formulario = evento.currentTarget;
    const fullName = String(new FormData(formulario).get("fullName"));
    setError("");

    try {
      await rpc.patients.crearTutor({ fullName });
      formulario.reset(); // vacía la casilla
      router.refresh(); // vuelve a pedir la lista
    } catch {
      setError("No se pudo guardar. Revisá el nombre.");
    }
  }

  return (
    <form onSubmit={guardar}>
      <label htmlFor="fullName">Nombre del tutor: </label>
      <input className="border" id="fullName" name="fullName" required minLength={2} maxLength={100} />
      <button type="submit" className="border px-2">Guardar</button>
      {error && <p role="alert">{error}</p>}
    </form>
  );
}
