import { RPCHandler } from "@orpc/server/fetch";
import { SimpleCsrfProtectionHandlerPlugin } from "@orpc/server/plugins";
import { onError } from "@orpc/server";
import { router } from "@/server/rpc/router";

// La única puerta de entrada: todo lo que va a /rpc/... pasa por acá.
const handler = new RPCHandler(router, {
  // Rechaza pedidos disparados desde otros sitios usando tu sesión.
  plugins: [new SimpleCsrfProtectionHandlerPlugin()],
  interceptors: [onError((error) => console.error(error))],
});

export async function POST(request: Request) {
  const { response } = await handler.handle(request, { prefix: "/rpc" });
  return response ?? new Response("Not found", { status: 404 });
}
