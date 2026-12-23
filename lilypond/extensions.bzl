load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive")

LILYPOND_VERSION = "2.26.0"

# Integrity of each prebuilt LilyPond archive.
_INTEGRITY = {
    "darwin-arm64": "sha256-GP/EVP7zdTwmoBXZWjwjL4myLwUriXwEbgGYdAoSIb4=",
    "darwin-x86_64": "sha256-bcvKNLE61tS6NgagtI7dAmiChPzVLpwAFBJC3xmWoUg=",
    "linux-x86_64": "sha256-zYoJep9SyyufTnkUd0eG8gP0/GH80pmvy7Y8I/pcayQ=",
}

def _host_platform(ctx):
  if ctx.os.name.startswith("mac"):
    return "darwin-arm64" if ctx.os.arch == "aarch64" else "darwin-x86_64"
  return "linux-x86_64"

def _lilypond_impl(ctx):
  platform = _host_platform(ctx)
  http_archive(
    name = "lilypond",
    urls = ["https://gitlab.com/lilypond/lilypond/-/releases/v{version}/downloads/lilypond-{version}-{platform}.tar.gz".format(version = LILYPOND_VERSION, platform = platform)],
    integrity = _INTEGRITY[platform],
    strip_prefix = "lilypond-{}".format(LILYPOND_VERSION),
    build_file = Label("//lilypond/private:lilypond.BUILD.bazel"),
  )
  # The archives are pinned, so nothing needs recording in the lockfile.
  return ctx.extension_metadata(reproducible = True)


lilypond = module_extension(
    implementation = _lilypond_impl,
    os_dependent = True,
    arch_dependent = True,
)
