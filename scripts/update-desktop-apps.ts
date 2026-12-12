// Keep release tags for cached Linux builds; macOS uses the Homebrew casks.
export async function updateReleases(
  source: string,
  latest: (repo: string) => Promise<string>,
): Promise<string> {
  const pins = [...source.matchAll(
    /\b(cattery|arto|adroit|kanaemi)\.url = "github:([^"/]+\/[^"/]+)\/(v[^"/]+)";/g,
  )];
  const replacements = await Promise.all(
    pins.map(async ([line, name, repo]) => {
      const tag = await latest(repo);
      if (!/^[A-Za-z0-9][A-Za-z0-9._+-]*$/.test(tag)) {
        throw new Error(
          `Invalid release tag for ${repo}: ${JSON.stringify(tag)}`,
        );
      }
      return [line, `${name}.url = "github:${repo}/${tag}";`] as const;
    }),
  );
  for (const [before, after] of replacements) {
    source = source.replace(before, after);
  }
  return source;
}

async function latestRelease(repo: string): Promise<string> {
  // GitHub's latest endpoint excludes drafts and prereleases.
  const result = await new Deno.Command("gh", {
    args: ["api", `repos/${repo}/releases/latest`, "--jq", ".tag_name"],
    stdout: "piped",
    stderr: "inherit",
  }).output();
  if (!result.success) {
    throw new Error(`Could not fetch the latest release of ${repo}`);
  }
  return new TextDecoder().decode(result.stdout).trim();
}

if (import.meta.main) {
  try {
    const path = new URL("../flake.nix", import.meta.url);
    const before = await Deno.readTextFile(path);
    const after = await updateReleases(before, latestRelease);
    // Fetch every release before writing so an API failure leaves the file intact.
    if (before !== after) await Deno.writeTextFile(path, after);
  } catch (error) {
    console.error(error instanceof Error ? error.message : String(error));
    Deno.exit(1);
  }
}
