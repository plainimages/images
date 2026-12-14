variable "UPSTREAM_TAG" {
  # renovate: datasource=github-tags depName=docling-project/docling-serve
  default = "v1.43.0"
}
variable "UPSTREAM_COMMIT" {
  default = "3f20a08e030e5ba8884988fcb5e0f6ff29f80818"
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
