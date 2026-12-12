import { updateReleases } from "./update-desktop-apps.ts";

const source = `{
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    cattery.url = "github:lambdalisue/cattery/v0.5.2";
    kanaemi.url = "github:kanaemi-app/kanaemi/v1.2.0";
}`;

Deno.test("updates release pins while preserving branch inputs", async () => {
  const requested: string[] = [];
  const result = await updateReleases(source, (repo) => {
    requested.push(repo);
    return Promise.resolve(
      repo.startsWith("lambdalisue/") ? "v0.6.1" : "v1.2.3",
    );
  });
  const expected = source.replace("v0.5.2", "v0.6.1").replace(
    "v1.2.0",
    "v1.2.3",
  );
  if (result !== expected) throw new Error(`Unexpected result: ${result}`);
  if (requested.join() !== "lambdalisue/cattery,kanaemi-app/kanaemi") {
    throw new Error(`Unexpected repositories: ${requested}`);
  }
});

Deno.test("rejects incomplete or unsafe release metadata", async () => {
  for (const tag of ["", 'v1.0.0"; bad = true; #', "v1.0.0\n"]) {
    let rejected = false;
    try {
      await updateReleases(source, () => Promise.resolve(tag));
    } catch {
      rejected = true;
    }
    if (!rejected) {
      throw new Error(`Accepted invalid tag: ${JSON.stringify(tag)}`);
    }
  }
});

Deno.test("fails the update when a release cannot be fetched", async () => {
  let rejected = false;
  try {
    await updateReleases(source, (repo) => {
      if (repo.startsWith("kanaemi-app/")) throw new Error("API unavailable");
      return Promise.resolve("v0.6.1");
    });
  } catch {
    rejected = true;
  }
  if (!rejected) throw new Error("Release lookup failure was ignored");
});
