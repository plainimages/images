variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=docling-project/docling-serve
  default = "v1.41.0"
}
variable "UPSTREAM_COMMIT" {
  default = "c70f4d5fa6971fe64be7988c767c386b198ba000"
}

target "default" {
  name    = "docling-serve${item.tag}"
  context = "."
  matrix  = {
    item = [
      {
        tag     = "-cpu"
        uv_args = "--no-group pypi --group cpu --no-extra flash-attn"
      },
      {
        tag     = "-cu128"
        uv_args = "--no-group pypi --group cu128"
      }
    ]
  }
  args = {
    UPSTREAM_REPO      = "https://github.com/docling-project/docling-serve"
    UPSTREAM_TAG       = UPSTREAM_TAG
    UPSTREAM_COMMIT    = UPSTREAM_COMMIT
    UV_SYNC_EXTRA_ARGS = item.uv_args
  }
  tags = ["ghcr.io/plainimages/docling-serve:${UPSTREAM_TAG}${item.tag}"]
}
