import { describe, expect, it } from "vitest";
import { filtrarPorClinica } from "./tenant-filter";

describe("filtrarPorClinica", () => {
  it("agrega la clínica a una lectura sin filtros", () => {
    expect(filtrarPorClinica("findMany", {}, "norte")).toEqual({
      where: { tenantId: "norte" },
    });
  });

  it("conserva los filtros que ya había", () => {
    const args = { where: { fullName: "Ana" } };
    expect(filtrarPorClinica("findMany", args, "norte").where).toEqual({
      fullName: "Ana",
      tenantId: "norte",
    });
  });

  it("pisa una clínica ajena que venga en el pedido", () => {
    const args = { where: { tenantId: "sur" } };
    expect(filtrarPorClinica("deleteMany", args, "norte").where).toEqual({
      tenantId: "norte",
    });
  });

  it("escribe la clínica de la sesión en un alta", () => {
    const args = { data: { tenantId: "sur", fullName: "Ana" } };
    expect(filtrarPorClinica("create", args, "norte").data).toEqual({
      tenantId: "norte",
      fullName: "Ana",
    });
  });

  it("bloquea una operación desconocida", () => {
    expect(() => filtrarPorClinica("otraCosa", {}, "norte")).toThrow();
  });
});
