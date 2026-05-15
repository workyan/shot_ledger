import { mkdir, writeFile } from "node:fs/promises";
import { dirname, join } from "node:path";

export const runtime = "nodejs";

type SavePayload = {
  filename?: string;
  dataUrl?: string;
};

export async function POST(request: Request) {
  const payload = (await request.json()) as SavePayload;
  const filename = payload.filename?.replaceAll("\\", "/") ?? "";
  const dataUrl = payload.dataUrl ?? "";

  if (
    !filename ||
    filename.startsWith("/") ||
    filename.includes("..") ||
    !dataUrl.startsWith("data:image/png;base64,")
  ) {
    return Response.json({ ok: false, error: "Invalid payload" }, { status: 400 });
  }

  const outputPath = join(process.cwd(), "..", "output", "app-store", filename);
  await mkdir(dirname(outputPath), { recursive: true });
  const base64 = dataUrl.replace("data:image/png;base64,", "");
  await writeFile(outputPath, Buffer.from(base64, "base64"));

  return Response.json({ ok: true, path: outputPath });
}
